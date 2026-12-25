import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dersler.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../konu_tekrari/tekrar_islemleri.dart';
import '../ortak/bilesenler.dart';

/// Konu durumu: 0 Başlanmadı, 1 Çalışıldı, 2 Tekrar gerekli, 3 Tamam.
const konuDurumAdlari = ['Başlanmadı', 'Çalışıldı', 'Tekrar gerekli', 'Tamam'];
const konuDurumRenkleri = [
  Renkler.ikincilYazi,
  Renkler.mavi,
  Renkler.turuncu,
  Renkler.yesil,
];
const konuDurumIkonlari = [
  Symbols.radio_button_unchecked,
  Symbols.menu_book,
  Symbols.replay,
  Symbols.check_circle,
];

String konuAnahtari(String alan, String ders, String konu) =>
    '$alan|$ders|$konu';

/// id → durum
final konuDurumlariProvider = StreamProvider<Map<String, int>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.konuDurumlari)..where((t) => t.silindi.equals(false)))
      .watch()
      .map((l) => {for (final k in l) k.id: k.durum});
});

/// Konunun durumu. Alt konunun kendi durumu yoksa ünitesininki geçerlidir
/// (üniteler alt konulara ayrılmadan önce işaretlenmiş olabilir).
int konuDurumu(
  Map<String, int> durumlar,
  String alan,
  String ders,
  Unite u,
  String konu,
) {
  for (final ad in [konu, u.ad, ...u.eskiAdlar]) {
    final d = durumlar[konuAnahtari(alan, ders, ad)];
    if (d != null) return d;
  }
  return 0;
}

extension KonuIslemleri on Veritabani {
  Future<void> konuDurumuYaz(String id, int durum) => into(konuDurumlari)
      .insertOnConflictUpdate(
        KonuDurumlariCompanion.insert(
          id: id,
          guncellendi: simdi(),
          durum: Value(durum),
        ),
      );
}

class KonularEkrani extends ConsumerStatefulWidget {
  const KonularEkrani({super.key});

  @override
  ConsumerState<KonularEkrani> createState() => _KonularEkraniState();
}

class _KonularEkraniState extends ConsumerState<KonularEkrani> {
  String _alan = 'TYT';
  late String _ders = dersler('TYT').first;
  int? _filtre;

  /// İçi açık üniteler.
  final _acik = <String>{};

  void _dersDegisti(String ders) => setState(() {
    _ders = ders;
    _filtre = null;
    _acik.clear();
  });

  @override
  Widget build(BuildContext context) {
    final durumlar = ref.watch(konuDurumlariProvider).value ?? const {};
    final mufredat = ref.watch(ayarProvider.select((a) => a.mufredat));
    final maarif = mufredat == Mufredat.maarif;
    final ayriListe = maarifListesiVar(_alan, _ders);
    final liste = uniteler(_alan, _ders, mufredat: mufredat);
    final olmayanlar = maarif
        ? maarifteOlmayanlar(_alan, _ders)
        : const <String>[];
    final sayilar = List.filled(4, 0);
    int durum(Unite u, String k) => konuDurumu(durumlar, _alan, _ders, u, k);
    var toplam = 0;
    // Ekrandaki satırlar: ünite başlığı (konu boş), "tümü" ya da tek konu.
    final satirlar = <({Unite unite, String? konu, bool tumu})>[];
    for (final u in liste) {
      final uygun = <String>[];
      for (final k in u.yapraklar) {
        final d = durum(u, k);
        toplam++;
        sayilar[d]++;
        if (_filtre == null || d == _filtre) uygun.add(k);
      }
      if (uygun.isEmpty) continue;
      if (u.altlar.isEmpty) {
        satirlar.add((unite: u, konu: u.ad, tumu: false));
        continue;
      }
      satirlar.add((unite: u, konu: null, tumu: false));
      if (_filtre == null && !_acik.contains(u.ad)) continue;
      if (_filtre == null) satirlar.add((unite: u, konu: null, tumu: true));
      for (final k in uygun) {
        satirlar.add((unite: u, konu: k, tumu: false));
      }
    }
    final tamam = sayilar[3];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Konular'),
        actions: [
          if (maarif)
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Center(child: MaarifRozeti()),
            ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
            sliver: SliverList.list(
              children: [
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'TYT', label: Text('TYT')),
                    ButtonSegment(value: 'AYT', label: Text('AYT')),
                  ],
                  selected: {_alan},
                  onSelectionChanged: (s) {
                    _alan = s.first;
                    _dersDegisti(dersler(_alan).first);
                  },
                ),
                const SizedBox(height: 4),
                SecimCipleri<String>(
                  secenekler: dersler(_alan),
                  secili: _ders,
                  secildi: _dersDegisti,
                  yazi: (d) => d,
                ),
                const SizedBox(height: 8),
                Kutu(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(_ders, style: context.yazi.titleMedium),
                          ),
                          Text(
                            '$tamam / $toplam konu tamam',
                            style: context.yazi.titleSmall,
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _YiginCubuk(sayilar: sayilar),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (var i = 0; i < 4; i++)
                            FilterChip(
                              avatar: Icon(
                                konuDurumIkonlari[i],
                                size: 18,
                                color: konuDurumRenkleri[i],
                              ),
                              label: Text(
                                '${konuDurumAdlari[i]} ${sayilar[i]}',
                              ),
                              selected: _filtre == i,
                              onSelected: (v) =>
                                  setState(() => _filtre = v ? i : null),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (maarif && !ayriListe) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Bu ders için Maarif listesi henüz ayrı hazırlanmadı; '
                    'klasik liste gösteriliyor.',
                    style: context.yazi.bodySmall,
                  ),
                ],
                const SizedBox(height: 8),
              ],
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              olmayanlar.isEmpty ? 32 : 8,
            ),
            sliver: SliverList.builder(
              itemCount: satirlar.length,
              itemBuilder: (_, i) {
                final (:unite, :konu, :tumu) = satirlar[i];
                if (konu == null && !tumu) {
                  final acik = _filtre != null || _acik.contains(unite.ad);
                  return _UniteKarti(
                    key: ValueKey('u${unite.ad}'),
                    unite: unite,
                    durumlar: [for (final k in unite.altlar) durum(unite, k)],
                    acik: acik,
                    onTap: _filtre != null
                        ? null
                        : () => setState(() {
                            if (!_acik.remove(unite.ad)) _acik.add(unite.ad);
                          }),
                  );
                }
                final icerde = unite.altlar.isNotEmpty;
                if (tumu) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 16),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        icon: const Icon(Symbols.done_all),
                        label: const Text('Tümünü işaretle'),
                        onPressed: () => _durumSec(unite),
                      ),
                    ),
                  );
                }
                final d = durum(unite, konu!);
                return Card(
                  key: ValueKey('k${unite.ad}|$konu'),
                  margin: EdgeInsets.only(left: icerde ? 16 : 0, bottom: 6),
                  child: ListTile(
                    leading: Icon(
                      konuDurumIkonlari[d],
                      color: konuDurumRenkleri[d],
                    ),
                    title: Text(konu),
                    trailing: Etiket(
                      konuDurumAdlari[d],
                      renk: konuDurumRenkleri[d],
                    ),
                    onTap: () => _durumSec(unite, konu: konu, simdiki: d),
                  ),
                );
              },
            ),
          ),
          if (olmayanlar.isNotEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              sliver: SliverToBoxAdapter(
                child: Text(
                  'Maarif programında yok: ${olmayanlar.join(', ')}. '
                  'Bu konulardaki eski kayıtların silinmez.',
                  style: context.yazi.bodySmall,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// [konu] boşsa ünitenin bütün konuları birlikte işaretlenir.
  Future<void> _durumSec(Unite unite, {String? konu, int? simdiki}) async {
    final alan = _alan;
    final ders = _ders;
    final ad = konu ?? unite.ad;
    final secim = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              konu ?? '$ad · tümü',
              style: c.yazi.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          for (var i = 0; i < 4; i++)
            ListTile(
              leading: Icon(konuDurumIkonlari[i], color: konuDurumRenkleri[i]),
              title: Text(konuDurumAdlari[i]),
              trailing: i == simdiki ? const Icon(Symbols.check) : null,
              onTap: () => Navigator.pop(c, i),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (secim == null) return;
    final db = ref.read(veritabaniProvider);
    await db.transaction(() async {
      for (final k in konu == null ? unite.yapraklar : [konu]) {
        await db.konuDurumuYaz(konuAnahtari(alan, ders, k), secim);
      }
    });
    // Çalışılan ya da biten konu tekrarda değilse tekrara alınması önerilir.
    if ((secim == 1 || secim == 3) &&
        !ref
            .read(tekrarOzetleriProvider)
            .containsKey(konuAnahtari(alan, ders, ad)) &&
        mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$ad tekrara eklensin mi?'),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Ekle',
              onPressed: () => db.konuTekrarEkle(
                alan: alan,
                ders: ders,
                konu: ad,
                bugun: ref.read(bugunProvider),
              ),
            ),
          ),
        );
    }
  }
}

/// İçine girilebilen ünite: kaç konusu tamam, dokununca açılır.
class _UniteKarti extends StatelessWidget {
  const _UniteKarti({
    super.key,
    required this.unite,
    required this.durumlar,
    required this.acik,
    this.onTap,
  });
  final Unite unite;
  final List<int> durumlar;
  final bool acik;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sayilar = List.filled(4, 0);
    for (final d in durumlar) {
      sayilar[d]++;
    }
    return Card(
      margin: const EdgeInsets.only(bottom: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        title: Text(unite.ad, style: context.yazi.titleMedium),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${sayilar[3]} / ${durumlar.length} konu tamam'),
              const SizedBox(height: 6),
              _YiginCubuk(sayilar: sayilar, yukseklik: 6),
            ],
          ),
        ),
        trailing: Icon(acik ? Symbols.expand_less : Symbols.expand_more),
        onTap: onTap,
      ),
    );
  }
}

/// Konu durumlarının yığılmış ilerleme çubuğu (Tamam solda).
class _YiginCubuk extends StatelessWidget {
  const _YiginCubuk({required this.sayilar, this.yukseklik = 12});
  final List<int> sayilar;
  final double yukseklik;

  @override
  Widget build(BuildContext context) {
    final toplam = sayilar.fold(0, (a, b) => a + b);
    final sira = [3, 1, 2, 0];
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: yukseklik,
        child: Row(
          children: [
            for (final i in sira)
              if (sayilar[i] > 0)
                Expanded(
                  flex: sayilar[i],
                  child: Container(
                    margin: const EdgeInsets.only(right: 2),
                    color: i == 0
                        ? context.renk.surfaceContainerHighest
                        : konuDurumRenkleri[i],
                  ),
                ),
            if (toplam == 0)
              Expanded(
                child: Container(color: context.renk.surfaceContainerHighest),
              ),
          ],
        ),
      ),
    );
  }
}
