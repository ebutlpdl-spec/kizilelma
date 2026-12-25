import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../servisler/odak_servisi.dart';
import '../../core/zaman.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import '../../core/slogan.dart';

class OdakEkrani extends ConsumerStatefulWidget {
  const OdakEkrani({super.key});

  @override
  ConsumerState<OdakEkrani> createState() => _OdakEkraniState();
}

class _OdakEkraniState extends ConsumerState<OdakEkrani> {
  Timer? _saniye;
  int? _odakDk;
  int? _molaDk;
  String? _ders;
  bool? _serbest;

  @override
  void initState() {
    super.initState();
    // Sadece bu ekran açıkken her saniye yeniden çiz.
    _saniye = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _saniye?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final durum = ref.watch(odakProvider);
    final simdi = DateTime.now();
    final asama = durum.asama(simdi);
    return Scaffold(
      appBar: AppBar(title: const Text('Odak modu')),
      body: SafeArea(
        child: switch (asama) {
          OdakAsamasi.hazir => _hazirlik(context),
          OdakAsamasi.odak => _odak(context, durum, simdi),
          OdakAsamasi.mola => _mola(context, durum, simdi),
        },
      ),
    );
  }

  Widget _hazirlik(BuildContext context) {
    final ayar = ref.watch(ayarProvider);
    final odakDk = _odakDk ?? ayar.odakDk;
    final molaDk = _molaDk ?? ayar.molaDk;
    final serbest = _serbest ?? ayar.bayrak(AyarAnahtari.odakSerbest, false);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Kutu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: false,
                    icon: Icon(Symbols.timer),
                    label: Text('Süreli'),
                  ),
                  ButtonSegment(
                    value: true,
                    icon: Icon(Symbols.all_inclusive),
                    label: Text('Serbest'),
                  ),
                ],
                selected: {serbest},
                onSelectionChanged: (s) {
                  setState(() => _serbest = s.first);
                  ref
                      .read(veritabaniProvider)
                      .ayarYaz(AyarAnahtari.odakSerbest, s.first ? '1' : '0');
                },
              ),
              const SizedBox(height: 12),
              if (serbest)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: Text(
                    'Süre belirlemezsin: sayaç ileriye sayar ve sen bitirene '
                    'kadar sürer. Ölçülen süre günlük hedefe, seriye ve odaya '
                    'sayılır. Unutursan 12 saatte kendiliğinden kaydedilir.',
                    style: context.yazi.bodyMedium?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                )
              else ...[
                SayiGirici(
                  etiket: 'Odak süresi',
                  birim: 'dk',
                  deger: odakDk,
                  adim: 5,
                  enAz: 5,
                  enCok: 180,
                  buyuk: true,
                  degisti: (v) => setState(() => _odakDk = v),
                ),
                const SizedBox(height: 8),
                SayiGirici(
                  etiket: 'Mola süresi',
                  birim: 'dk',
                  deger: molaDk,
                  adim: 5,
                  enAz: 0,
                  enCok: 60,
                  buyuk: true,
                  degisti: (v) => setState(() => _molaDk = v),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Kutu(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: SecimSatiri(
            etiket: 'Şu an çalıştığın ders (odada görünür)',
            deger: _ders,
            ikon: Symbols.school,
            onTap: () async {
              final d = await listedenSec(
                context,
                baslik: 'Ders',
                secenekler: tumDersler(),
                secili: _ders,
              );
              if (d != null) setState(() => _ders = d);
            },
          ),
        ),
        const SizedBox(height: 12),
        if (kIsWeb) ...[
          Kutu(
            renk: Renkler.turuncu.withValues(alpha: 0.08),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Web sürümünde', style: context.yazi.titleSmall),
                const SizedBox(height: 4),
                Text(
                  'Uygulamayı kapatsan da süre işlemeye devam eder. Bitiş bildirimi '
                  'gelmez; bitişte uygulama açıksa ses çalar.',
                  style: context.yazi.bodySmall,
                ),
                TextButton(
                  onPressed: () async {
                    final ok = await BildirimServisi.ornek.izinIste();
                    if (context.mounted) {
                      bilgiVer(
                        context,
                        ok
                            ? 'Bildirim izni verildi.'
                            : 'Bildirim izni verilmedi.',
                      );
                    }
                  },
                  child: const Text('Bildirimlere izin ver'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
        SizedBox(
          height: 60,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: Renkler.mavi,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Symbols.play_arrow, fill: 1),
            label: Text(
              serbest ? 'Serbest seans başlat' : 'Odak seansı başlat',
            ),
            onPressed: () => ref
                .read(odakProvider.notifier)
                .baslat(
                  odakDk: odakDk,
                  molaDk: molaDk,
                  ders: _ders,
                  serbest: serbest,
                ),
          ),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          icon: const Icon(Symbols.more_time),
          label: const Text('Elle süre ekle'),
          onPressed: () => _elleEkle(context),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            kIsWeb
                ? 'Uygulamayı kapatsan ya da ekranı kilitlesen de süre işlemeye devam '
                      'eder. Bitiş bildirimi gelmez; uygulamayı açınca görürsün. Elle '
                      'eklenen süre de günlük hedefe ve oda süresine sayılır.'
                : 'Ekranı kilitleyip telefonu bırakabilirsin; bu çıkış sayılmaz. Başka uygulamaya '
                      'geçmek çıkış sayılır ve dışarıda geçen süre eklenmez. Elle eklenen süre '
                      'de günlük hedefe ve oda süresine sayılır.',
            textAlign: TextAlign.center,
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        const _SonSeanslar(),
      ],
    );
  }

  Future<void> _elleEkle(BuildContext context) async {
    final bugun = ref.read(bugunProvider);
    final y = await _seansPenceresi(context, bugun: bugun, ders: _ders);
    if (y == null) return;
    await elleSureEkle(
      ref.read(veritabaniProvider),
      gun: y.gun,
      dakika: y.dakika,
      ders: y.ders,
    );
    ref.read(senkronIstegiProvider.notifier).iste();
    if (context.mounted) {
      bilgiVer(
        context,
        y.gun == bugun
            ? '${sureYaz(y.dakika)} eklendi.'
            : '${_gunAdi(y.gun, bugun)}: ${sureYaz(y.dakika)} eklendi.',
      );
    }
  }

  Widget _halka(
    BuildContext context, {
    required double oran,
    required String ust,
    required String sayi,
    required Color renk,
  }) {
    final boyut = (MediaQuery.sizeOf(context).width - 64).clamp(200.0, 320.0);
    return Halka(
      oran: oran,
      boyut: boyut,
      kalinlik: 16,
      renk: renk,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            ust,
            style: context.yazi.titleSmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
          Text(
            sayi,
            style: context.yazi.displayLarge?.copyWith(
              fontSize: boyut / (sayi.length > 5 ? 5.8 : 4.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _odak(BuildContext context, OdakDurumu d, DateTime simdi) {
    final h = d.hesap!;
    final kalan = h.kalanSn(simdi);
    final gecen = h.olculenSn(simdi);
    final cikis = h.cikisSayisi > 0 ? ' · ${h.cikisSayisi} çıkış' : '';
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Center(
          // Serbest seansta halka her saatte bir dolar.
          child: _halka(
            context,
            oran: h.serbest ? (gecen % 3600) / 3600 : gecen / h.planSn,
            ust: h.duraklatilmis
                ? 'Duraklatıldı'
                : (d.ders ?? (h.serbest ? 'Serbest odak' : 'Odak')),
            sayi: h.serbest ? kronometreYaz(gecen) : geriSayimYaz(kalan),
            renk: context.renk.secondary,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            h.serbest
                ? 'Başlangıç ${saatYaz(h.baslangic)}$cikis'
                : 'Bitiş ${saatYaz(h.bitis())}$cikis',
            style: context.yazi.bodyMedium?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 56,
                child: OutlinedButton.icon(
                  icon: Icon(
                    h.duraklatilmis ? Symbols.play_arrow : Symbols.pause,
                  ),
                  label: Text(h.duraklatilmis ? 'Devam et' : 'Duraklat'),
                  onPressed: () => h.duraklatilmis
                      ? ref.read(odakProvider.notifier).devamEt()
                      : ref.read(odakProvider.notifier).duraklat(),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton.icon(
                  icon: const Icon(Symbols.stop),
                  label: const Text('Bitir'),
                  onPressed: () async {
                    final dk = h.olculenSn(DateTime.now()) ~/ 60;
                    final ok = await onayIste(
                      context,
                      'Seansı bitir',
                      dk >= 1
                          ? 'Şu ana kadar ölçülen ${sureYaz(dk)} kaydedilecek.'
                          : '1 dakikadan kısa seanslar kaydedilmez.',
                      evet: 'Bitir',
                    );
                    if (ok) await ref.read(odakProvider.notifier).bitir();
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 32),
        const Center(child: Slogan(kucuk: true)),
      ],
    );
  }

  Widget _mola(BuildContext context, OdakDurumu d, DateTime simdi) {
    final bitis = d.molaBitis!;
    final kalan = bitis.difference(simdi).inSeconds;
    final toplam = d.molaDk * 60;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 8),
        Center(
          child: _halka(
            context,
            oran: toplam == 0 ? 1 : 1 - kalan / toplam,
            ust: 'Mola',
            sayi: geriSayimYaz(kalan),
            renk: Renkler.yesil,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            'Odak seansı kaydedildi.',
            style: context.yazi.bodyMedium?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(height: 24),
        SizedBox(
          height: 56,
          child: FilledButton.icon(
            icon: const Icon(Symbols.skip_next),
            label: const Text('Molayı bitir'),
            onPressed: () => ref.read(odakProvider.notifier).bitir(),
          ),
        ),
      ],
    );
  }
}

/// "Bugün", "Dün" ya da "18 Aralık".
String _gunAdi(String gun, String bugun) => gun == bugun
    ? 'Bugün'
    : gun == gunEkle(bugun, -1)
    ? 'Dün'
    : tarihYaz(gun, yil: false);

typedef _SeansBilgisi = ({String gun, int dakika, String? ders});

/// Elle süre ekleme ve kayıtlı seansı düzenleme penceresi. Ölçülen seansta
/// ([eski], elle değil) sadece ders değişir; süre ve gün sabittir.
Future<_SeansBilgisi?> _seansPenceresi(
  BuildContext context, {
  required String bugun,
  String? ders,
  OdakSeansi? eski,
}) {
  var secilenDers = eski == null ? ders : eski.ders;
  var gun = eski?.gun ?? bugun;
  var dk = eski == null ? 30 : eski.olculenSn ~/ 60;
  final serbest = eski == null || eski.elle;
  return showDialog<_SeansBilgisi>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, ss) => AlertDialog(
        title: Text(eski == null ? 'Elle süre ekle' : 'Seansı düzenle'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (serbest) ...[
                SayiGirici(
                  etiket: 'Süre',
                  birim: 'dk',
                  deger: dk,
                  adim: 5,
                  enAz: 5,
                  enCok: 600,
                  degisti: (v) => ss(() => dk = v),
                ),
                SecimSatiri(
                  etiket: 'Gün',
                  deger: _gunAdi(gun, bugun),
                  onTap: () async {
                    // Son seanslar listesi 7 gün gösterir; eklenen seans
                    // hep oradan düzenlenip silinebilsin.
                    final ilk = gunTarihi(gunEkle(bugun, -6));
                    final son = gunTarihi(bugun);
                    final su = gunTarihi(gun);
                    final t = await showDatePicker(
                      context: c,
                      initialDate: DateTime(su.year, su.month, su.day),
                      firstDate: DateTime(ilk.year, ilk.month, ilk.day),
                      lastDate: DateTime(son.year, son.month, son.day),
                    );
                    if (t == null || !c.mounted) return;
                    ss(
                      () => gun =
                          '${t.year}-${t.month.toString().padLeft(2, '0')}-'
                          '${t.day.toString().padLeft(2, '0')}',
                    );
                  },
                ),
              ],
              SecimSatiri(
                etiket: 'Ders',
                deger: secilenDers,
                onTap: () async {
                  final d = await listedenSec(
                    c,
                    baslik: 'Ders',
                    secenekler: tumDersler(),
                    secili: secilenDers,
                  );
                  if (d != null && c.mounted) ss(() => secilenDers = d);
                },
              ),
              Text(
                serbest
                    ? 'Seçilen günün hedefine ve oda süresine sayılır.'
                    : 'Odak modunda ölçülen süre değiştirilemez, sadece ders '
                          'değişir.',
                style: c.yazi.bodySmall,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(c, (gun: gun, dakika: dk, ders: secilenDers)),
            child: Text(eski == null ? 'Ekle' : 'Kaydet'),
          ),
        ],
      ),
    ),
  );
}

/// Son 7 günün seansları: dokununca düzenlenir, istenmeyen silinir.
class _SonSeanslar extends ConsumerWidget {
  const _SonSeanslar();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(sonSeanslarProvider).value ?? const [];
    if (liste.isEmpty) return const SizedBox();
    final bugun = ref.watch(bugunProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Baslik('Son seanslar'),
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            'Dersini değiştirmek için seansa dokun.',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
        Kutu(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final s in liste)
                ListTile(
                  contentPadding: const EdgeInsets.only(left: 16, right: 4),
                  title: Text(s.ders ?? 'Ders seçilmedi'),
                  subtitle: Text(_altYazi(s, bugun)),
                  onTap: () => _duzenle(context, ref, s),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        sureYaz(s.olculenSn ~/ 60),
                        style: context.yazi.titleSmall?.copyWith(
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                      IconButton(
                        tooltip: 'Sil',
                        icon: const Icon(Symbols.delete),
                        onPressed: () => _sil(context, ref, s),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  String _altYazi(OdakSeansi s, String bugun) {
    final gun = _gunAdi(s.gun, bugun);
    if (s.elle) return '$gun · elle eklendi';
    return '$gun · ${saatYaz(s.baslangic)}–${saatYaz(s.bitis)}';
  }

  Future<void> _duzenle(
    BuildContext context,
    WidgetRef ref,
    OdakSeansi s,
  ) async {
    final y = await _seansPenceresi(
      context,
      bugun: ref.read(bugunProvider),
      eski: s,
    );
    if (y == null) return;
    await seansDuzenle(
      ref.read(veritabaniProvider),
      s,
      ders: y.ders,
      gun: y.gun,
      dakika: y.dakika,
    );
    ref.read(senkronIstegiProvider.notifier).iste();
    if (context.mounted) bilgiVer(context, 'Seans güncellendi.');
  }

  Future<void> _sil(BuildContext context, WidgetRef ref, OdakSeansi s) async {
    final ok = await onayIste(
      context,
      'Seansı sil',
      '${sureYaz(s.olculenSn ~/ 60)} silinsin mi? Günlük hedeften, seriden '
          've oda süresinden de düşer.',
    );
    if (!ok) return;
    await seansSil(ref.read(veritabaniProvider), s.id);
    ref.read(senkronIstegiProvider.notifier).iste();
    if (context.mounted) bilgiVer(context, 'Seans silindi.');
  }
}
