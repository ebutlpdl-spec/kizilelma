import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import 'gorev_islemleri.dart';
import 'takvim_modeli.dart';

enum _Karar { yapildi, sil }

/// Önceki günlerden bugüne kayan görevler, ilk günlerine göre. Yapılanlar eski
/// gününe yapıldı olarak konur, istenmeyenler silinir; seçilmeyenler bugünde
/// kalır.
class KayanGorevlerEkrani extends ConsumerStatefulWidget {
  const KayanGorevlerEkrani({super.key});

  @override
  ConsumerState<KayanGorevlerEkrani> createState() =>
      _KayanGorevlerEkraniState();
}

class _KayanGorevlerEkraniState extends ConsumerState<KayanGorevlerEkrani>
    with TekSefer<KayanGorevlerEkrani> {
  final _kararlar = <String, _Karar>{};

  /// Hepsi zaten bu karardaysa seçimi kaldırır, değilse hepsine uygular.
  void _sec(List<Gorev> l, _Karar k) => setState(() {
    final hepsi = l.every((g) => _kararlar[g.id] == k);
    for (final g in l) {
      hepsi ? _kararlar.remove(g.id) : _kararlar[g.id] = k;
    }
  });

  Future<void> _uygula(List<Gorev> liste) async {
    List<Gorev> secilen(_Karar k) => [
      for (final g in liste)
        if (_kararlar[g.id] == k) g,
    ];
    final yapilan = secilen(_Karar.yapildi), silinen = secilen(_Karar.sil);
    final db = ref.read(veritabaniProvider);
    final mesajlar = ScaffoldMessenger.of(context);
    await db.kayanlariDuzelt(yapilan: yapilan, silinen: silinen);
    if (mounted) setState(_kararlar.clear);
    mesajlar
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(_ozet(yapilan.length, silinen.length)),
          duration: const Duration(seconds: 8),
          persist: false,
          action: SnackBarAction(
            label: 'Geri al',
            onPressed: () => db.gorevleriGeriYaz([...yapilan, ...silinen]),
          ),
        ),
      );
  }

  static String _ozet(int yapilan, int silinen) => [
    if (yapilan > 0) '$yapilan görev eski gününe kondu',
    if (silinen > 0) '$silinen görev silindi',
  ].join(', ');

  Widget _dugmeler(List<Gorev> l, {String? hepsi}) {
    Widget dugme(_Karar k, IconData ikon, String ad, Color renk) {
      final secili = l.every((g) => _kararlar[g.id] == k);
      return IconButton(
        tooltip: hepsi == null ? ad : '$hepsi: hepsi $ad',
        isSelected: secili,
        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
        style: IconButton.styleFrom(
          foregroundColor: secili ? Colors.white : renk,
          backgroundColor: secili ? renk : null,
        ),
        icon: Icon(ikon),
        onPressed: () => _sec(l, k),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        dugme(
          _Karar.yapildi,
          hepsi == null ? Symbols.check : Symbols.done_all,
          'yapıldı',
          Renkler.yesil,
        ),
        const SizedBox(width: 4),
        dugme(
          _Karar.sil,
          hepsi == null ? Symbols.delete : Symbols.delete_sweep,
          'sil',
          Renkler.kizil,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final liste = ref.watch(kayanGorevlerProvider).value;
    final gunler = <String, List<Gorev>>{};
    for (final g in liste ?? const <Gorev>[]) {
      (gunler[g.ilkTarih!] ??= []).add(g);
    }
    final sirali = gunler.keys.toList()..sort((a, b) => b.compareTo(a));
    int say(_Karar k) =>
        (liste ?? const []).where((g) => _kararlar[g.id] == k).length;
    final yapilan = say(_Karar.yapildi), silinen = say(_Karar.sil);
    return Scaffold(
      appBar: AppBar(title: const Text('Kayan görevler')),
      body: liste == null
          ? const SizedBox()
          : liste.isEmpty
          ? const Center(
              child: BosDurum(
                ikon: Symbols.event_available,
                baslik: 'Kayan görev yok',
                aciklama:
                    'Önceki günlerden bugüne taşınan görevler burada '
                    'görünür.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              itemCount: sirali.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return Text(
                    'Yeşil: görev ilk gününe, yapıldı olarak konur. '
                    'Kırmızı: silinir. Seçmediklerin bugünde kalır.',
                    style: context.yazi.bodyMedium?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  );
                }
                final gun = sirali[i - 1];
                final l = gunler[gun]!;
                final ad = tarihYaz(gun, gunAdi: true, yil: false);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Baslik(ad, sag: _dugmeler(l, hepsi: ad)),
                    ),
                    Kutu(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Column(
                        children: [
                          for (final g in l)
                            ListTile(
                              contentPadding: const EdgeInsets.only(
                                left: 16,
                                right: 12,
                              ),
                              title: Text(g.baslik),
                              subtitle: Text(
                                [
                                  g.saatDk == null
                                      ? 'Saatsiz'
                                      : saatAraligi(g.saatDk!, g.sureDk),
                                  if (g.ders != null) g.ders!,
                                  if (g.yapildi) 'bugün işaretlendi',
                                ].join(' · '),
                              ),
                              trailing: _dugmeler([g]),
                            ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
      bottomNavigationBar: yapilan + silinen == 0
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton(
                  onPressed: () => tekSefer(() => _uygula(liste!)),
                  child: Text(
                    'Uygula: ${[if (yapilan > 0) '$yapilan yapıldı', if (silinen > 0) '$silinen silinecek'].join(', ')}',
                  ),
                ),
              ),
            ),
    );
  }
}
