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

  @override
  Widget build(BuildContext context) {
    final durumlar = ref.watch(konuDurumlariProvider).value ?? const {};
    final mufredat = ref.watch(ayarProvider.select((a) => a.mufredat));
    final maarif = mufredat == Mufredat.maarif;
    final ayriListe = maarifListesiVar(_alan, _ders);
    final liste = konular(_alan, _ders, mufredat: mufredat);
    final olmayanlar = maarif
        ? maarifteOlmayanlar(_alan, _ders)
        : const <String>[];
    final sayilar = List.filled(4, 0);
    for (final k in liste) {
      sayilar[durumlar[konuAnahtari(_alan, _ders, k)] ?? 0]++;
    }
    final gorunen = _filtre == null
        ? liste
        : liste
              .where(
                (k) =>
                    (durumlar[konuAnahtari(_alan, _ders, k)] ?? 0) == _filtre,
              )
              .toList();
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
                  onSelectionChanged: (s) => setState(() {
                    _alan = s.first;
                    _ders = dersler(_alan).first;
                    _filtre = null;
                  }),
                ),
                const SizedBox(height: 4),
                SecimCipleri<String>(
                  secenekler: dersler(_alan),
                  secili: _ders,
                  secildi: (d) => setState(() {
                    _ders = d;
                    _filtre = null;
                  }),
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
                            '$tamam / ${liste.length} konu tamam',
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
              itemCount: gorunen.length,
              itemBuilder: (_, i) {
                final konu = gorunen[i];
                final id = konuAnahtari(_alan, _ders, konu);
                final d = durumlar[id] ?? 0;
                return Card(
                  margin: const EdgeInsets.only(bottom: 6),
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
                    onTap: () => _durumSec(id, konu, d),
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

  Future<void> _durumSec(String id, String konu, int simdiki) async {
    final secim = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              konu,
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
    await db.konuDurumuYaz(id, secim);
    // Çalışılan ya da biten konu tekrarda değilse tekrara alınması önerilir.
    if ((secim == 1 || secim == 3) &&
        !ref.read(tekrarOzetleriProvider).containsKey(id) &&
        mounted) {
      final alan = _alan;
      final ders = _ders;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('$konu tekrara eklensin mi?'),
            duration: const Duration(seconds: 6),
            action: SnackBarAction(
              label: 'Ekle',
              onPressed: () => db.konuTekrarEkle(
                alan: alan,
                ders: ders,
                konu: konu,
                bugun: ref.read(bugunProvider),
              ),
            ),
          ),
        );
    }
  }
}

/// Konu durumlarının yığılmış ilerleme çubuğu (Tamam solda).
class _YiginCubuk extends StatelessWidget {
  const _YiginCubuk({required this.sayilar});
  final List<int> sayilar;

  @override
  Widget build(BuildContext context) {
    final toplam = sayilar.fold(0, (a, b) => a + b);
    final sira = [3, 1, 2, 0];
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox(
        height: 12,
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
