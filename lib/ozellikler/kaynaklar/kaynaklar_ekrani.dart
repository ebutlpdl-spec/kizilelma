import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/dersler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../defterler/defter_islemleri.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import '../soru_kaydi/soru_islemleri.dart';
import 'kaynak_dokumu.dart';
import 'kaynak_islemleri.dart';

/// Kaynaklar (kitap listesi).
class KaynaklarEkrani extends ConsumerWidget {
  const KaynaklarEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kaynaklar = ref.watch(kaynaklarProvider).value;
    final sorular = ref.watch(tumSorularProvider).value ?? const [];
    final yanlislar = ref.watch(tumYanlislarProvider).value ?? const [];
    return Scaffold(
      appBar: AppBar(title: const Text('Kaynaklar')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => kaynakDuzenle(context, ref),
        icon: const Icon(Symbols.add),
        label: const Text('Kaynak ekle'),
      ),
      body: kaynaklar == null
          ? const SizedBox.shrink()
          : kaynaklar.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                Kutu(
                  child: BosDurum(
                    ikon: Symbols.book_2,
                    aciklama: 'Çözdüğün kitapları ekle: adı, dersi, sayfa/test/ünite sayısı. Soru kaydında kaynağı seçince yanlışların kitaba göre toplanır.',
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
              itemCount: kaynaklar.length,
              itemBuilder: (_, i) {
                final k = kaynaklar[i];
                final d = kaynakDokumu(k.id, sorular, yanlislar);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: KaynakKarti(
                    kaynak: k,
                    yanlis: d.yanlis,
                    onTap: () => context.push('/kaynaklar/${k.id}'),
                  ),
                );
              },
            ),
    );
  }
}

class KaynakKarti extends StatelessWidget {
  const KaynakKarti({
    super.key,
    required this.kaynak,
    required this.yanlis,
    this.onTap,
  });
  final Kaynak kaynak;
  final int yanlis;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final k = kaynak;
    final oran = k.toplam == 0 ? 0.0 : (k.biten / k.toplam).clamp(0.0, 1.0);
    final birim = (birimler[k.birim] ?? k.birim).toLowerCase();
    return Kutu(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(k.ad, style: context.yazi.titleMedium),
                    Text(
                      k.ders,
                      style: context.yazi.bodySmall?.copyWith(
                        color: context.renk.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '$yanlis',
                    style: context.yazi.titleLarge?.copyWith(
                      fontFamily: 'SpaceGrotesk',
                    ),
                  ),
                  Text(
                    'yanlış',
                    style: context.yazi.bodySmall?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(value: oran, minHeight: 8),
          ),
          const SizedBox(height: 6),
          Text(
            k.toplam == 0
                ? 'Toplam $birim sayısı girilmedi'
                : '${k.biten} / ${k.toplam} $birim · %${(oran * 100).round()}',
            style: context.yazi.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Kaynak ekleme / düzenleme formu.
Future<void> kaynakDuzenle(BuildContext context, WidgetRef ref, [Kaynak? k]) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _KaynakFormu(kaynak: k),
    );

class _KaynakFormu extends ConsumerStatefulWidget {
  const _KaynakFormu({this.kaynak});
  final Kaynak? kaynak;

  @override
  ConsumerState<_KaynakFormu> createState() => _KaynakFormuState();
}

class _KaynakFormuState extends ConsumerState<_KaynakFormu>
    with TekSefer<_KaynakFormu> {
  late final _ad = TextEditingController(text: widget.kaynak?.ad ?? '');
  late String? _ders = widget.kaynak?.ders;
  late String _birim = widget.kaynak?.birim ?? 'sayfa';
  late int _toplam = widget.kaynak?.toplam ?? 0;
  late int _biten = widget.kaynak?.biten ?? 0;

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final adim = _birim == 'sayfa' ? 10 : 1;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.kaynak == null ? 'Yeni kaynak' : 'Kaynağı düzenle',
              style: context.yazi.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ad,
              decoration: const InputDecoration(labelText: 'Kitap adı'),
            ),
            SecimSatiri(
              etiket: 'Ders',
              deger: _ders,
              ikon: Symbols.school,
              onTap: () async {
                final d = await listedenSec(
                  context,
                  baslik: 'Ders',
                  secenekler: ['Karma', ...tumDersler()],
                  secili: _ders,
                );
                if (d != null) setState(() => _ders = d);
              },
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: [
                for (final e in birimler.entries)
                  ButtonSegment(value: e.key, label: Text(e.value)),
              ],
              selected: {_birim},
              onSelectionChanged: (s) => setState(() => _birim = s.first),
            ),
            const SizedBox(height: 8),
            SayiGirici(
              etiket: 'Toplam',
              deger: _toplam,
              adim: adim,
              enCok: 5000,
              degisti: (v) => setState(() {
                _toplam = v;
                if (_biten > v) _biten = v;
              }),
            ),
            SayiGirici(
              etiket: 'Biten',
              deger: _biten,
              adim: adim,
              enCok: _toplam,
              degisti: (v) => setState(() => _biten = v),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => tekSefer(() async {
                if (_ad.text.trim().isEmpty || _ders == null) {
                  bilgiVer(context, 'Kitap adını yaz ve dersi seç.');
                  return;
                }
                await ref
                    .read(veritabaniProvider)
                    .kaynakKaydet(
                      KaynaklarCompanion(
                        id: widget.kaynak == null
                            ? const Value.absent()
                            : Value(widget.kaynak!.id),
                        ad: Value(_ad.text.trim()),
                        ders: Value(_ders!),
                        birim: Value(_birim),
                        toplam: Value(_toplam),
                        biten: Value(_biten),
                      ),
                    );
                if (context.mounted) kapat(context);
              }),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}
