import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/gunluk_hedef.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../../veri/veritabani.dart';

/// Bir günün hedefini yazar. id = gün: aynı güne ikinci yazış öncekinin
/// yerine geçer (iki cihazda da tek kayıt).
Future<void> hedefYaz(Veritabani db, String gun, int dk) => db
    .into(db.gunlukHedefler)
    .insertOnConflictUpdate(
      GunlukHedeflerCompanion.insert(
        id: gun,
        guncellendi: DateTime.now(),
        gun: gun,
        hedefDk: dk,
        silindi: const Value(false),
        kirli: const Value(true),
      ),
    );

/// Ayarlar'daki en az hedefi değiştirir. Yeni değer bugünden itibaren geçerli;
/// geçmiş günler eski değerle sayılır, seri geriye dönük bozulmaz.
Future<void> enAzHedefYaz(Veritabani db, String bugun, int dk) async {
  await db.transaction(() async {
    final a = AyarDegerleri({
      for (final s in await db.select(db.ayarlar).get()) s.anahtar: s.deger,
    });
    if (a.gunlukMinimumDk == dk) return;
    final eski = a.enAzHedefGecmisi;
    final yeni = enAzGecmisineEkle(eski, bugun, a.gunlukMinimumDk);
    if (!identical(eski, yeni)) {
      await db.ayarYaz(AyarAnahtari.enAzHedefGecmisi, jsonEncode(yeni));
    }
    await db.ayarYaz(AyarAnahtari.gunlukMinimumDk, '$dk');
  });
  await enAzHedefDegisti(db, bugun, dk);
}

/// Bugünden önceki bütün günlerin en az hedefini düzeltir. Eski değer
/// saklanmadan önce yapılmış değişiklikler için gerekir.
Future<void> gecmisEnAzHedefYaz(Veritabani db, String bugun, int dk) =>
    db.ayarYaz(
      AyarAnahtari.enAzHedefGecmisi,
      jsonEncode({gunEkle(bugun, -1): dk}),
    );

/// En az hedef değişince bugünün hedefi ondan küçük kalmasın.
Future<void> enAzHedefDegisti(Veritabani db, String bugun, int enAzDk) async {
  final h =
      await (db.select(db.gunlukHedefler)
            ..where((t) => t.id.equals(bugun) & t.silindi.equals(false)))
          .getSingleOrNull();
  if (h != null && h.hedefDk < enAzDk) await hedefYaz(db, bugun, enAzDk);
}

/// Bugünün hedefini seçtiren alt pencere. [ilkAcilis]: günün ilk açılışında
/// kendiliğinden açıldıysa başlık ona göre yazılır.
Future<void> hedefSor(
  BuildContext context,
  WidgetRef ref, {
  bool ilkAcilis = false,
}) async {
  final db = ref.read(veritabaniProvider);
  final bugun = ref.read(bugunProvider);
  final enAz = ref.read(ayarProvider).gunlukMinimumDk;
  final hedefler = await ref.read(gunlukHedeflerProvider.future);
  if (!context.mounted) return;
  final secilen = await showModalBottomSheet<int>(
    context: context,
    useRootNavigator: true,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => _HedefPenceresi(
      ilkDeger: onerilenHedef(bugun, hedefler, enAz),
      enAz: enAz,
      bugun: bugun,
      ilkAcilis: ilkAcilis,
    ),
  );
  if (secilen != null) await hedefYaz(db, bugun, secilen);
}

class _HedefPenceresi extends StatefulWidget {
  const _HedefPenceresi({
    required this.ilkDeger,
    required this.enAz,
    required this.bugun,
    required this.ilkAcilis,
  });
  final int ilkDeger;
  final int enAz;
  final String bugun;
  final bool ilkAcilis;

  @override
  State<_HedefPenceresi> createState() => _HedefPenceresiState();
}

class _HedefPenceresiState extends State<_HedefPenceresi> {
  late int _dk = widget.ilkDeger;

  void _ayarla(int v) {
    final y = hedefSinirla(v, widget.enAz);
    if (y == _dk) return;
    HapticFeedback.selectionClick();
    setState(() => _dk = y);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.renk;
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: r.onSurfaceVariant,
    );
    // Hızlı seçimler: en az hedef ve onun üstünde birer saat.
    final hizli = <int>{
      for (final ek in [0, 60, 120, 180])
        if (widget.enAz + ek <= hedefEnCokDk) widget.enAz + ek,
    };
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.ilkAcilis ? 'Bugünkü hedefin ne?' : 'Bugünkü hedef',
              style: context.yazi.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '${tarihYaz(widget.bugun, gunAdi: true)} · en az ${sureYaz(widget.enAz)}',
              style: ikincil,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                IconButton.outlined(
                  tooltip: '15 dakika azalt',
                  iconSize: 28,
                  onPressed: _dk - hedefAdimDk >= widget.enAz
                      ? () => _ayarla(_dk - hedefAdimDk)
                      : null,
                  icon: const Icon(Symbols.remove),
                ),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    label: 'Hedef ${sureYaz(_dk)}',
                    excludeSemantics: true,
                    child: Text(
                      sureYaz(_dk),
                      textAlign: TextAlign.center,
                      style: context.yazi.displaySmall?.copyWith(
                        fontFamily: 'SpaceGrotesk',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                IconButton.outlined(
                  tooltip: '15 dakika artır',
                  iconSize: 28,
                  onPressed: _dk + hedefAdimDk <= hedefEnCokDk
                      ? () => _ayarla(_dk + hedefAdimDk)
                      : null,
                  icon: const Icon(Symbols.add),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final v in hizli)
                  ChoiceChip(
                    label: Text(sureYaz(v)),
                    selected: v == _dk,
                    onSelected: (_) => _ayarla(v),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              'Bugünkü çalışma süren (odak + elle eklenen) bu hedefe ulaşınca '
              'çalışma serin artar. Hedef en az ${sureYaz(widget.enAz)} olabilir; '
              'bu sınırı Ayarlar\'dan değiştirebilirsin. Gün içinde ana sayfadaki '
              'halkaya dokunarak hedefi değiştirebilirsin.',
              style: ikincil,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_dk),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('Hedefi kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Günün ilk açılışında (ve gün değişince) bugünün hedefini sorar.
/// Kapatılırsa o gün bu cihazda tekrar sormaz; hedef en az hedef kalır.
class GunlukHedefSorucu extends ConsumerStatefulWidget {
  const GunlukHedefSorucu({super.key, required this.child});
  final Widget child;

  /// Testlerde kapatılır.
  static bool etkin = true;

  @override
  ConsumerState<GunlukHedefSorucu> createState() => _GunlukHedefSorucuState();
}

class _GunlukHedefSorucuState extends ConsumerState<GunlukHedefSorucu> {
  AppLifecycleListener? _dinleyici;
  Timer? _bekleme;
  bool _bakiliyor = false;

  @override
  void initState() {
    super.initState();
    if (!GunlukHedefSorucu.etkin) return;
    _dinleyici = AppLifecycleListener(onResume: _planla);
    _planla();
  }

  @override
  void dispose() {
    _bekleme?.cancel();
    _dinleyici?.dispose();
    super.dispose();
  }

  /// Açılış ekranı ve ilk senkron bitsin diye kısa bir bekleme.
  void _planla() {
    _bekleme?.cancel();
    _bekleme = Timer(const Duration(milliseconds: 900), _bak);
  }

  Future<void> _bak() async {
    if (!mounted || _bakiliyor) return;
    _bakiliyor = true;
    try {
      // Hesap bağlıysa diğer cihazda yazılmış hedef gelsin diye ilk senkronu
      // en çok 6 saniye bekle.
      if (ref.read(uzakDepoProvider) != null) {
        for (var i = 0; i < 20 && mounted; i++) {
          final s = ref.read(senkronDurumuProvider);
          if (!s.calisiyor && (s.sonBasari != null || s.hata != null)) break;
          await Future<void>.delayed(const Duration(milliseconds: 300));
        }
      }
      if (!mounted) return;
      final db = ref.read(veritabaniProvider);
      final bugun = ref.read(bugunProvider);
      final hedefler = await ref.read(gunlukHedeflerProvider.future);
      if (hedefler.containsKey(bugun)) return;
      if (await db.ayarOku(AyarAnahtari.hedefSoruldu) == bugun) return;
      if (!mounted) return;
      await db.ayarYaz(AyarAnahtari.hedefSoruldu, bugun);
      if (!mounted) return;
      await hedefSor(context, ref, ilkAcilis: true);
    } finally {
      _bakiliyor = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (GunlukHedefSorucu.etkin) {
      ref.listen(bugunProvider, (once, simdi) {
        if (once != null && once != simdi) _planla();
      });
    }
    return widget.child;
  }
}
