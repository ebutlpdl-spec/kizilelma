import 'dart:async';

import 'package:flutter/foundation.dart' show mapEquals;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../servisler/bildirim_servisi.dart';
import '../../servisler/odak_servisi.dart';
import '../../servisler/platform_servisi.dart';
import '../../servisler/widget_verisi.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../konu_tekrari/tekrar_islemleri.dart';
import '../takvim/gorev_bildirimleri.dart';
import '../takvim/gorev_islemleri.dart';
import '../uyku/uyku_islemleri.dart';
import 'senkron_tetikleyici.dart';

/// Uygulama genelinde kısa mesaj göstermek için.
final mesajAnahtari = GlobalKey<ScaffoldMessengerState>();

/// Uygulama açıkken arka planda çalışan işler:
/// - odak servisini canlı tutar (odaktan çıkış takibi),
/// - gün değişince ve uygulama açılınca görevleri aktarır,
/// - konu tekrarlarının görevlerini yazar (tekrar ya da görev değişince),
/// - bildirim eylemlerini (sabah alarmı "Kalktım") işler,
/// - web'de zamanı gelen uyarıları ekranda gösterir,
/// - Android'de ana ekran widget'ının verisini günceller.
class ArkaPlanIsleri extends ConsumerStatefulWidget {
  const ArkaPlanIsleri({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<ArkaPlanIsleri> createState() => _ArkaPlanIsleriState();
}

class _ArkaPlanIsleriState extends ConsumerState<ArkaPlanIsleri> {
  final _abonelikler = <StreamSubscription<Object?>>[];
  AppLifecycleListener? _dinleyici;
  Timer? _tekrarZamanlayici;
  Timer? _bildirimZamanlayici;
  Timer? _senkronBekleme;

  /// Hesap bağlıyken görevleri taşımadan önce senkron en çok bu kadar beklenir.
  static const _senkronSuresi = Duration(seconds: 8);

  @override
  void initState() {
    super.initState();
    // Android ana ekran widget'ı: veri değişince güncellenir.
    if (PlatformServisi.ornek.android) {
      ref.listenManual(widgetVerisiProvider, (once, simdi) {
        if (!mapEquals(once, simdi)) {
          PlatformServisi.ornek.widgetGuncelle(simdi);
        }
      }, fireImmediately: true);
    }
    final b = BildirimServisi.ornek;
    _abonelikler.add(
      b.eylemler.stream.listen((y) {
        if (y.actionId == 'kalktim' || y.payload == 'sabah_alarmi') {
          kalktimKaydet(ref.read(veritabaniProvider));
        }
      }),
    );
    _abonelikler.add(
      b.webUyari.stream.listen((u) {
        final c = mesajAnahtari.currentState;
        c?.showSnackBar(
          SnackBar(
            content: Text('${u.$1}: ${u.$2}'),
            duration: const Duration(seconds: 8),
          ),
        );
      }),
    );
    // Konu tekrarı: tekrar listesi ya da tekrar görevleri değişince (ör. bir
    // tekrar işaretlenince ya da başka telefondan senkron gelince) sıradaki
    // görev yazılır. Kısa bir beklemeyle art arda değişiklikler birleşir.
    void tekrarDegisti(Object? _, Object? _) {
      _tekrarZamanlayici?.cancel();
      _tekrarZamanlayici = Timer(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        ref
            .read(veritabaniProvider)
            .tekrarlariUzlastir(bugun: ref.read(bugunProvider));
      });
    }

    ref.listenManual(konuTekrarlariProvider, tekrarDegisti);
    ref.listenManual(tekrarGorevleriProvider, tekrarDegisti);
    // Takvim değişince (bu telefonda ya da senkronla) bildirimler de değişir.
    ref.listenManual(bildirimliGorevlerProvider, (_, _) {
      _bildirimZamanlayici?.cancel();
      _bildirimZamanlayici = Timer(const Duration(milliseconds: 200), () {
        if (!mounted) return;
        ref
            .read(veritabaniProvider)
            .bildirimleriYenile(ref.read(bugunProvider), hepsi: false);
      });
    });
    // Diğer cihazdaki değişiklikler alındıktan sonra görevler taşınır.
    // Senkron olmazsa (ör. internet yok) beklemeden taşınır.
    ref.listenManual(senkronDurumuProvider, (_, d) {
      if (d.calisiyor) return;
      _senkronBekleme?.cancel();
      _gorevleriIsle();
    });
    _dinleyici = AppLifecycleListener(onResume: _aktar);
    WidgetsBinding.instance.addPostFrameCallback((_) => _aktar());
  }

  /// Konu tekrarı görevlerini yazar, yapılmayanları bugüne taşır. Yapılacak bir
  /// şey yoksa hiçbir şey yazmaz.
  Future<void> _gorevleriIsle() async {
    if (!mounted) return;
    final db = ref.read(veritabaniProvider);
    final bugun = ref.read(bugunProvider);
    await db.tekrarlariUzlastir(bugun: bugun);
    if (!mounted || !ref.read(ayarProvider).aktarma) return;
    await db.gorevleriAktar(bugun);
  }

  Future<void> _aktar() async {
    try {
      await ref.read(oturumProvider.future);
    } catch (_) {
      // Oturum okunamadı: hesapsız devam edilir.
    }
    if (!mounted) return;
    if (ref.read(uzakDepoProvider) == null) {
      await _gorevleriIsle();
    } else {
      _senkronBekleme?.cancel();
      _senkronBekleme = Timer(_senkronSuresi, _gorevleriIsle);
    }
    if (!mounted) return;
    final db = ref.read(veritabaniProvider);
    final bugun = ref.read(bugunProvider);
    // Önümüzdeki günlerin görev bildirimleri (ufuk her açılışta ilerler).
    await db.bildirimleriYenile(bugun);
  }

  @override
  void dispose() {
    for (final a in _abonelikler) {
      a.cancel();
    }
    _dinleyici?.dispose();
    _tekrarZamanlayici?.cancel();
    _bildirimZamanlayici?.cancel();
    _senkronBekleme?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Odak servisi her zaman dinlenir (yaşam döngüsü takibi için).
    ref.watch(odakProvider);
    // Gün değişince aktarma.
    ref.listen(bugunProvider, (_, _) => _aktar());
    return SenkronTetikleyici(child: widget.child);
  }
}
