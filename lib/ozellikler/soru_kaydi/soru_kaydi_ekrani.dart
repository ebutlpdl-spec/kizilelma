import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/kurallar/net.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import 'soru_islemleri.dart';

/// Soru kaydı (ortadaki "+" butonu). Bir kayıt 10 saniyeden kısa sürmeli:
/// son kullanılan alan, ders, konu ve kaynak hatırlanır.
class SoruKaydiEkrani extends ConsumerStatefulWidget {
  const SoruKaydiEkrani({super.key});

  @override
  ConsumerState<SoruKaydiEkrani> createState() => _SoruKaydiEkraniState();
}

class _SoruKaydiEkraniState extends ConsumerState<SoruKaydiEkrani> {
  String _alan = 'TYT';
  String? _ders;
  String? _konu;
  String? _kaynakId;
  int _sure = 0;
  int _dogru = 0;
  int _yanlis = 0;
  int _bos = 0;
  final _sebep = <String, int>{for (final h in hataTurleri) h: 0};
  bool _yuklendi = false;

  @override
  void initState() {
    super.initState();
    _sonSecimleriYukle();
  }

  Future<void> _sonSecimleriYukle() async {
    final db = ref.read(veritabaniProvider);
    final alan = await db.ayarOku(AyarAnahtari.sonAlan);
    final ders = await db.ayarOku(AyarAnahtari.sonDers);
    final konu = await db.ayarOku(AyarAnahtari.sonKonu);
    final kaynak = await db.ayarOku(AyarAnahtari.sonKaynak);
    if (!mounted) return;
    setState(() {
      _alan = alan ?? 'TYT';
      _ders = (ders != null && dersler(_alan).contains(ders)) ? ders : null;
      _konu = _ders == null ? null : konu;
      _kaynakId = (kaynak == null || kaynak.isEmpty) ? null : kaynak;
      _yuklendi = true;
    });
  }

  double get _net => netHesapla(_dogru, _yanlis);
  bool get _gecerli => _ders != null && (_dogru + _yanlis + _bos) > 0;

  Future<SoruKaydi?> _kaydet() async {
    if (!_gecerli) {
      bilgiVer(context, _ders == null ? 'Ders seç.' : 'En az bir soru gir.');
      return null;
    }
    final db = ref.read(veritabaniProvider);
    final an = simdi();
    final kayit = SoruKayitlariCompanion.insert(
      id: yeniId(),
      guncellendi: an,
      tarih: an,
      gun: gunAnahtari(an),
      alan: _alan,
      ders: _ders!,
      konu: Value(_konu),
      kaynakId: Value(_kaynakId),
      sureDk: Value(_sure),
      dogru: Value(_dogru),
      yanlis: Value(_yanlis),
      bos: Value(_bos),
      mufredat: Value(ref.read(ayarProvider).mufredat.kod),
      bilgiEksigi: Value(_sebep['Bilgi eksiği']!),
      islemHatasi: Value(_sebep['İşlem hatası']!),
      dikkat: Value(_sebep['Dikkat']!),
      sureYetmedi: Value(_sebep['Süre yetmedi']!),
    );
    await db.into(db.soruKayitlari).insert(kayit);
    await db.ayarYaz(AyarAnahtari.sonAlan, _alan);
    await db.ayarYaz(AyarAnahtari.sonDers, _ders!);
    await db.ayarYaz(AyarAnahtari.sonKonu, _konu ?? '');
    await db.ayarYaz(AyarAnahtari.sonKaynak, _kaynakId ?? '');
    return (db.select(
      db.soruKayitlari,
    )..where((t) => t.id.equals(kayit.id.value))).getSingle();
  }

  void _sifirla() => setState(() {
    _dogru = 0;
    _yanlis = 0;
    _bos = 0;
    _sure = 0;
    for (final k in _sebep.keys) {
      _sebep[k] = 0;
    }
  });

  @override
  Widget build(BuildContext context) {
    final kaynakAdlari = ref.watch(kaynakAdlariProvider);
    final sebepToplam = _sebep.values.fold(0, (a, b) => a + b);
    final mufredat = ref.watch(ayarProvider.select((a) => a.mufredat));
    final maarif = mufredat == Mufredat.maarif;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Soru kaydı'),
        actions: [
          if (maarif)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(child: MaarifRozeti()),
            ),
        ],
        leading: IconButton(
          tooltip: 'Kapat',
          icon: const Icon(Symbols.close),
          onPressed: () => context.pop(),
        ),
      ),
      body: !_yuklendi
          ? const SizedBox()
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'TYT', label: Text('TYT')),
                    ButtonSegment(value: 'AYT', label: Text('AYT')),
                  ],
                  selected: {_alan},
                  onSelectionChanged: (s) => setState(() {
                    _alan = s.first;
                    if (_ders != null && !dersler(_alan).contains(_ders)) {
                      _ders = null;
                      _konu = null;
                    }
                  }),
                ),
                const SizedBox(height: 12),
                SecimCipleri<String>(
                  secenekler: dersler(_alan),
                  secili: _ders,
                  yazi: (d) => d,
                  secildi: (d) => setState(() {
                    if (_ders != d) _konu = null;
                    _ders = d;
                  }),
                ),
                const SizedBox(height: 4),
                SecimSatiri(
                  etiket: 'Konu',
                  deger: _konu,
                  ikon: Symbols.topic,
                  onTap: () async {
                    if (_ders == null) {
                      bilgiVer(context, 'Önce ders seç.');
                      return;
                    }
                    final k = await listedenSec(
                      context,
                      baslik: '$_ders konuları',
                      secenekler: konular(_alan, _ders!, mufredat: mufredat),
                      secili: _konu,
                      serbestYazi: true,
                      maarif: maarif && maarifListesiVar(_alan, _ders!),
                      olmayanlar: maarif
                          ? maarifteOlmayanlar(_alan, _ders!)
                          : const [],
                    );
                    if (k != null) setState(() => _konu = k);
                  },
                ),
                SecimSatiri(
                  etiket: 'Kaynak',
                  deger: _kaynakId == null ? null : kaynakAdlari[_kaynakId],
                  ikon: Symbols.book_2,
                  onTap: () async {
                    final k = await kaynakSec(context, ref, secili: _kaynakId);
                    if (k != null) {
                      setState(() => _kaynakId = k.isEmpty ? null : k);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Kutu(
                  child: Column(
                    children: [
                      SayiGirici(
                        etiket: 'Doğru',
                        deger: _dogru,
                        renk: Renkler.yesil,
                        buyuk: true,
                        degisti: (v) => setState(() => _dogru = v),
                      ),
                      const SizedBox(height: 8),
                      SayiGirici(
                        etiket: 'Yanlış',
                        deger: _yanlis,
                        renk: Renkler.kizilKoyu,
                        buyuk: true,
                        degisti: (v) => setState(() => _yanlis = v),
                      ),
                      const SizedBox(height: 8),
                      SayiGirici(
                        etiket: 'Boş',
                        deger: _bos,
                        buyuk: true,
                        degisti: (v) => setState(() => _bos = v),
                      ),
                      const Divider(height: 28),
                      Row(
                        children: [
                          Text('Net', style: context.yazi.titleMedium),
                          const Spacer(),
                          Text(
                            netYaz(_net),
                            style: context.yazi.headlineMedium,
                            semanticsLabel: netYaz(_net),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Kutu(
                  child: SayiGirici(
                    etiket: 'Süre (dakika)',
                    deger: _sure,
                    adim: 5,
                    enCok: 600,
                    degisti: (v) => setState(() => _sure = v),
                  ),
                ),
                if (_yanlis > 0) ...[
                  Baslik(
                    'Yanlışların sebebi',
                    sag: Text(
                      '$sebepToplam / $_yanlis',
                      style: context.yazi.labelMedium?.copyWith(
                        color: sebepToplam > _yanlis
                            ? Renkler.turuncu
                            : context.renk.onSurfaceVariant,
                      ),
                    ),
                  ),
                  Kutu(
                    child: Column(
                      children: [
                        for (final h in hataTurleri)
                          SayiGirici(
                            etiket: h,
                            deger: _sebep[h]!,
                            degisti: (v) => setState(() => _sebep[h] = v),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    icon: const Icon(Symbols.photo_camera),
                    label: const Text('Kaydet ve yanlışları deftere ekle'),
                    onPressed: () async {
                      final k = await _kaydet();
                      if (k == null || !context.mounted) return;
                      final q = Uri(
                        queryParameters: {
                          'defter': 'yanlislar',
                          'alan': k.alan,
                          'ders': k.ders,
                          if (k.konu != null) 'konu': k.konu!,
                          if (k.kaynakId != null) 'kaynak': k.kaynakId!,
                        },
                      ).query;
                      context.pushReplacement('/defter-kaydi?$q');
                    },
                  ),
                ],
                const SizedBox(height: 12),
                FilledButton.icon(
                  icon: const Icon(Symbols.check),
                  label: const Text('Kaydet'),
                  onPressed: () async {
                    final k = await _kaydet();
                    if (k == null || !context.mounted) return;
                    bilgiVer(
                      context,
                      '${k.ders}: ${netYaz(netHesapla(k.dogru, k.yanlis))} kaydedildi.',
                    );
                    _sifirla();
                  },
                ),
                _BugunkuKayitlar(),
              ],
            ),
    );
  }
}

/// Son 7 günün kayıtları (hatalı kaydı silmek için).
class _BugunkuKayitlar extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final liste = ref.watch(sonSorularProvider).value ?? const [];
    if (liste.isEmpty) return const SizedBox();
    final bugun = ref.watch(bugunProvider);
    final toplam = liste
        .where((k) => k.gun == bugun)
        .fold<int>(0, (a, k) => a + k.dogru + k.yanlis + k.bos);
    String gunYaz(String g) => g == bugun
        ? 'Bugün'
        : g == gunEkle(bugun, -1)
        ? 'Dün'
        : tarihYaz(g, yil: false);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Baslik(
          'Son kayıtlar',
          sag: Text('Bugün $toplam soru', style: context.yazi.labelMedium),
        ),
        Kutu(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (final k in liste)
                ListTile(
                  title: Text(
                    '${k.alan} ${k.ders}${k.konu == null || k.konu!.isEmpty ? '' : ' · ${k.konu}'}',
                  ),
                  subtitle: Text(
                    '${k.dogru}D ${k.yanlis}Y ${k.bos}B · ${netYaz(netHesapla(k.dogru, k.yanlis))} · ${gunYaz(k.gun)} ${saatYaz(k.tarih)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Sil',
                    icon: const Icon(Symbols.delete),
                    onPressed: () async {
                      if (await onayIste(
                        context,
                        'Kaydı sil',
                        'Bu soru kaydı silinsin mi?',
                      )) {
                        await ref.read(veritabaniProvider).soruSil(k.id);
                      }
                    },
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
