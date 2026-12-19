import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../defterler/defter_islemleri.dart';
import '../defterler/defterler_ekrani.dart';
import '../ortak/bilesenler.dart';
import '../soru_kaydi/soru_islemleri.dart';
import 'kaynak_dokumu.dart';
import 'kaynak_islemleri.dart';
import 'kaynaklar_ekrani.dart';

/// Kitap ayrıntısı: ilerleme, yanlışların hata türü ve konu dağılımı.
class KaynakDetayEkrani extends ConsumerWidget {
  const KaynakDetayEkrani({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final kaynaklar = ref.watch(kaynaklarProvider).value;
    final k = kaynaklar?.where((e) => e.id == id).firstOrNull;
    final sorular = ref.watch(tumSorularProvider).value ?? const [];
    final yanlislar = ref.watch(tumYanlislarProvider).value ?? const [];
    if (k == null) {
      return Scaffold(
        appBar: AppBar(),
        body: kaynaklar == null
            ? null
            : const BosDurum(
                ikon: Symbols.book_2,
                baslik: 'Kaynak bulunamadı',
                aciklama: 'Silinmiş olabilir.',
              ),
      );
    }
    final d = kaynakDokumu(id, sorular, yanlislar);
    final defterdeki = yanlislar.where((e) => e.kaynakId == id).toList()
      ..sort((a, b) => b.olusturuldu.compareTo(a.olusturuldu));
    final adim = k.birim == 'sayfa' ? 10 : 1;
    final birim = (birimler[k.birim] ?? k.birim).toLowerCase();
    return Scaffold(
      appBar: AppBar(
        title: Text(k.ad),
        actions: [
          IconButton(
            tooltip: 'Düzenle',
            onPressed: () => kaynakDuzenle(context, ref, k),
            icon: const Icon(Symbols.edit),
          ),
          IconButton(
            tooltip: 'Sil',
            icon: const Icon(Symbols.delete),
            onPressed: () async {
              if (!await onayIste(
                context,
                'Kaynak silinsin mi?',
                'Kitap listeden kalkar. Soru kayıtların ve defterdeki yanlışların silinmez.',
              )) {
                return;
              }
              await ref.read(veritabaniProvider).kaynakSil(id);
              if (context.mounted) context.pop();
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          KaynakKarti(kaynak: k, yanlis: d.yanlis),
          if (k.toplam > 0)
            Kutu(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              child: SayiGirici(
                etiket: 'Biten $birim',
                deger: k.biten,
                adim: adim,
                enCok: k.toplam,
                degisti: (v) => ref
                    .read(veritabaniProvider)
                    .kaynakKaydet(
                      KaynaklarCompanion(
                        id: Value(k.id),
                        ad: Value(k.ad),
                        ders: Value(k.ders),
                        birim: Value(k.birim),
                        toplam: Value(k.toplam),
                        biten: Value(v),
                      ),
                    ),
              ),
            ),
          const Baslik('Yanlışların dağılımı'),
          if (d.yanlis == 0)
            const Kutu(
              child: BosDurum(
                ikon: Symbols.bar_chart,
                aciklama: 'Bu kitaptan yanlış kaydı yok. Soru kaydında bu kaynağı seçip yanlış sebeplerini girince burada görünür.',
              ),
            )
          else ...[
            Kutu(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    '${d.yanlis} yanlış${d.cozulen > 0 ? ' · ${d.cozulen} soru çözüldü' : ''}',
                    style: context.yazi.bodyMedium?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text('Hata türüne göre', style: context.yazi.titleSmall),
                  const SizedBox(height: 8),
                  if (d.hataTurleri.isEmpty)
                    Text(
                      'Hata sebebi girilmemiş.',
                      style: context.yazi.bodySmall,
                    )
                  else
                    for (final e in d.hataTurleri)
                      DagilimCubugu(
                        ad: e.key,
                        sayi: e.value,
                        enBuyuk: d.hataTurleri.first.value,
                        renk: Renkler.kizil,
                      ),
                  const SizedBox(height: 16),
                  Text('Konuya göre', style: context.yazi.titleSmall),
                  const SizedBox(height: 8),
                  for (final e in d.konular.take(10))
                    DagilimCubugu(
                      ad: e.key,
                      sayi: e.value,
                      enBuyuk: d.konular.first.value,
                      renk: Renkler.mavi,
                    ),
                ],
              ),
            ),
          ],
          Baslik('Yanlışlar defterinde (${defterdeki.length})'),
          if (defterdeki.isEmpty)
            Text(
              'Bu kitaptan deftere eklenmiş soru yok.',
              style: context.yazi.bodyMedium?.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
            )
          else
            for (final y in defterdeki)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: DefterKarti(kayit: y, kaynakAdi: k.ad),
              ),
        ],
      ),
    );
  }
}

/// Yatay dağılım çubuğu: ad, çubuk, sayı.
class DagilimCubugu extends StatelessWidget {
  const DagilimCubugu({
    super.key,
    required this.ad,
    required this.sayi,
    required this.enBuyuk,
    required this.renk,
  });
  final String ad;
  final int sayi;
  final int enBuyuk;
  final Color renk;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      children: [
        SizedBox(
          width: 120,
          child: Text(
            ad,
            style: context.yazi.bodySmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          child: LayoutBuilder(
            builder: (_, c) => Align(
              alignment: Alignment.centerLeft,
              child: Container(
                height: 12,
                width: enBuyuk == 0 ? 0 : c.maxWidth * sayi / enBuyuk,
                decoration: BoxDecoration(
                  color: renk,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$sayi',
            textAlign: TextAlign.right,
            style: context.yazi.labelLarge,
          ),
        ),
      ],
    ),
  );
}
