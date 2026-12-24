import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../veri/durum_yayini.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/senkron.dart';
import '../takvim/gorev_bildirimleri.dart';
import 'push_baglayici.dart';

/// Giriş yapılmışsa senkronizasyonu arka planda çalıştırır:
/// - uygulama açılınca ve öne gelince,
/// - yerel veritabanında değişiklik olunca (8 saniye bekleyip, toplu),
/// - açıkken her 3 dakikada bir (diğer cihazdaki değişiklikler için).
/// Ayrıca odada görünen anlık durumu (şu an çalışıyor, seriler) sunucuya yazar.
/// Hesap yoksa hiçbir şey yapmaz; uygulama tamamen yerel çalışır.
class SenkronTetikleyici extends ConsumerStatefulWidget {
  const SenkronTetikleyici({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SenkronTetikleyici> createState() => _SenkronTetikleyiciState();
}

class _SenkronTetikleyiciState extends ConsumerState<SenkronTetikleyici> {
  static const _degisiklikBeklemesi = Duration(seconds: 8);
  static const _aralik = Duration(minutes: 3);
  static const _durumBeklemesi = Duration(seconds: 3);

  Timer? _bekleme;
  Timer? _periyodik;
  Timer? _durumBekleme;
  StreamSubscription<Object?>? _degisiklik;
  AppLifecycleListener? _dinleyici;
  bool _calisiyor = false;
  bool _tekrarGerekli = false;
  String? _sonDurum;

  // Sunucudaki görev bildirimleri: ilk başarılı turdan sonra eşitlenir.
  var _uzakBildirimler = UzakGorevBildirimleri();
  bool _ilkTurBitti = false;
  Timer? _bildirimBekleme;
  Future<void> _bildirimSira = Future.value();

  @override
  void initState() {
    super.initState();
    _dinleyici = AppLifecycleListener(onResume: () => calistir());
    // Yerel değişiklikleri dinle. Senkronun kendi yazdıkları da tetikler,
    // ama gönderilecek kirli kayıt kalmadığı için ikinci tur boş geçer.
    final db = ref.read(veritabaniProvider);
    _degisiklik = db.tableUpdates().listen((_) {
      _bekleme?.cancel();
      _bekleme = Timer(_degisiklikBeklemesi, calistir);
    });
    _periyodik = Timer.periodic(_aralik, (_) => calistir());
  }

  @override
  void dispose() {
    _bekleme?.cancel();
    _periyodik?.cancel();
    _durumBekleme?.cancel();
    _bildirimBekleme?.cancel();
    _degisiklik?.cancel();
    _dinleyici?.dispose();
    super.dispose();
  }

  /// Bir senkron turu. Aynı anda iki tur çalışmaz; çalışırken istek gelirse
  /// tur bitince bir kez daha çalışır.
  Future<void> calistir() async {
    if (!mounted) return;
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) return;
    if (_calisiyor) {
      _tekrarGerekli = true;
      return;
    }
    _calisiyor = true;
    final durum = ref.read(senkronDurumuProvider.notifier);
    try {
      do {
        _tekrarGerekli = false;
        final db = ref.read(veritabaniProvider);
        // Bu cihazdaki veriler başka bir hesaba aitse senkron yapılmaz;
        // seçim Hesap ekranında yapılır.
        final kayitli = await db.ayarOku(AyarAnahtari.kullaniciId);
        if (kayitli == null) {
          await Senkron(db, depo).ilkBaglanti();
          await db.ayarYaz(AyarAnahtari.kullaniciId, depo.kullaniciId);
        } else if (kayitli != depo.kullaniciId) {
          durum.hataVerdi(
            'Bu cihazdaki veriler başka bir hesaba ait. Hesap ekranından seçim yap.',
          );
          return;
        }
        durum.basladi();
        await Senkron(db, depo).calistir();
        durum.bitti();
        _ilkTurBitti = true;
        await _bildirimleriGonder();
      } while (_tekrarGerekli && mounted);
    } catch (e) {
      durum.hataVerdi(hataMetni(e));
    } finally {
      _calisiyor = false;
    }
  }

  /// Sunucudaki bekleyen görev bildirimlerini güncel takvimle eşitler.
  Future<void> _bildirimleriGonder() =>
      _bildirimSira = _bildirimSira.then((_) async {
        if (!mounted || !_ilkTurBitti) return;
        final depo = ref.read(uzakDepoProvider);
        if (depo == null) return;
        try {
          await _uzakBildirimler.gonder(
            ref.read(veritabaniProvider),
            depo,
            pushAcik: ref.read(ayarProvider).pushAcik,
          );
        } catch (e) {
          // İnternet yoksa bir sonraki turda tekrar denenir.
          debugPrint('Bildirimler eşitlenemedi: $e');
        }
      });

  void _durumGonder(Map<String, Object?> d) {
    _durumBekleme?.cancel();
    _durumBekleme = Timer(_durumBeklemesi, () async {
      final depo = ref.read(uzakDepoProvider);
      if (depo == null) return;
      final metin = jsonEncode(d);
      if (metin == _sonDurum) return;
      try {
        await depo.durumYaz({
          ...d,
          'guncellendi': DateTime.now().toUtc().toIso8601String(),
        });
        _sonDurum = metin;
      } catch (_) {
        // İnternet yoksa bir sonraki değişiklikte tekrar denenir.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Web bildirimi: izin ve hesap varken zamanlanan bildirimler sunucuya da yazılır.
    pushBaglantisiniAyarla(
      ref.watch(uzakDepoProvider),
      ref.watch(ayarlarProvider).value?.pushAcik ?? false,
    );
    // Giriş yapılınca hemen bir tur; çıkışta durum sıfırlanır.
    ref.listen(uzakDepoProvider, (once, simdi) {
      _sonDurum = null;
      _uzakBildirimler = UzakGorevBildirimleri();
      _ilkTurBitti = false;
      if (simdi != null) {
        calistir();
        _durumGonder(ref.read(odaDurumuProvider));
      }
    });
    // Görev silinince uygulama hemen kapatılabilir; senkronu beklemeden gönder.
    ref.listen(bildirimliGorevlerProvider, (_, _) {
      _bildirimBekleme?.cancel();
      _bildirimBekleme = Timer(
        const Duration(milliseconds: 500),
        _bildirimleriGonder,
      );
    });
    ref.listen(ayarProvider.select((a) => a.pushAcik), (_, _) {
      _bildirimleriGonder();
    });
    ref.listen(senkronIstegiProvider, (_, _) => calistir());
    ref.listen(odaDurumuProvider, (_, d) {
      if (ref.read(uzakDepoProvider) != null) _durumGonder(d);
    });
    return widget.child;
  }
}
