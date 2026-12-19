import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/kurallar/aralikli_tekrar.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import '../ortak/bilesenler.dart';
import 'defter_islemleri.dart';
import 'defter_kaydi_ekrani.dart';

/// Tekrar çöz: zamanı gelen yanlışlar tek tek gösterilir.
class TekrarEkrani extends ConsumerStatefulWidget {
  const TekrarEkrani({super.key});

  @override
  ConsumerState<TekrarEkrani> createState() => _TekrarEkraniState();
}

class _TekrarEkraniState extends ConsumerState<TekrarEkrani> {
  int _dogru = 0;
  int _yanlis = 0;
  bool _notAcik = false;

  @override
  Widget build(BuildContext context) {
    final liste = ref.watch(tekrarListesiProvider).value;
    final kaynakAdlari = ref.watch(kaynakAdlariProvider);
    final yapilan = _dogru + _yanlis;
    return Scaffold(
      appBar: AppBar(title: const Text('Tekrar çöz')),
      body: liste == null
          ? const SizedBox.shrink()
          : liste.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Kutu(
                  child: BosDurum(
                    ikon: Symbols.task_alt,
                    baslik: yapilan == 0
                        ? 'Bugün tekrar yok'
                        : 'Bugünkü tekrarlar bitti',
                    aciklama: yapilan == 0
                        ? 'Yanlışlar defterine eklediğin sorular 1, 7 ve 30 gün sonra burada görünür.'
                        : '$_dogru doğru, $_yanlis yanlış. Yanlış çözülenler yarın tekrar gelir.',
                  ),
                ),
              ],
            )
          : _kart(liste.first, liste.length, kaynakAdlari),
    );
  }

  Widget _kart(DefterKaydi k, int kalan, Map<String, String> kaynakAdlari) {
    final baslik = [k.ders, k.konu].whereType<String>().join(' · ');
    final yer = [
      kaynakAdlari[k.kaynakId],
      k.yer,
    ].whereType<String>().join(' · ');
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Row(
          children: [
            Text('Kalan $kalan', style: context.yazi.labelLarge),
            const Spacer(),
            Etiket(
              '${k.tekrarAsama + 1}. tekrar (${tekrarAraliklari[k.tekrarAsama.clamp(0, 2)]} gün)',
              renk: Renkler.mavi,
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (k.fotoVar)
          Consumer(
            builder: (c, ref, _) {
              final veri = ref.watch(fotoProvider(k.id)).value;
              return Kutu(
                padding: EdgeInsets.zero,
                onTap: veri == null ? null : () => fotoTamEkran(context, veri),
                child: veri == null
                    ? const SizedBox(
                        height: 200,
                        child: Center(child: Icon(Symbols.image)),
                      )
                    : Image.memory(
                        veri,
                        fit: BoxFit.contain,
                        height: 320,
                        width: double.infinity,
                      ),
              );
            },
          ),
        Kutu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                baslik.isEmpty ? 'Yanlış soru' : baslik,
                style: context.yazi.titleMedium,
              ),
              if (yer.isNotEmpty)
                Text(
                  yer,
                  style: context.yazi.bodyMedium?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
              if (k.hataTuru != null) ...[
                const SizedBox(height: 6),
                Etiket('İlk seferde: ${k.hataTuru}', renk: Renkler.kizil),
              ],
              if ((k.notMetni ?? '').isNotEmpty) ...[
                const SizedBox(height: 8),
                if (_notAcik)
                  Text(k.notMetni!, style: context.yazi.bodyMedium)
                else
                  TextButton.icon(
                    onPressed: () => setState(() => _notAcik = true),
                    icon: const Icon(Symbols.visibility),
                    label: const Text('Notumu göster'),
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Soruyu yeniden çöz, sonra sonucu işaretle.',
          textAlign: TextAlign.center,
          style: context.yazi.bodySmall?.copyWith(
            color: context.renk.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Renkler.kizilKoyu,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: () => _isaretle(k, false),
                icon: const Icon(Symbols.close),
                label: const Text('Yine yanlış'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Renkler.yesil,
                  minimumSize: const Size(0, 52),
                ),
                onPressed: () => _isaretle(k, true),
                icon: const Icon(Symbols.check),
                label: const Text('Doğru çözdüm'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () =>
              context.push('/defter-kaydi?defter=yanlislar&id=${k.id}'),
          child: const Text('Kaydı düzenle'),
        ),
      ],
    );
  }

  Future<void> _isaretle(DefterKaydi k, bool dogru) async {
    await ref
        .read(veritabaniProvider)
        .tekrarIsaretle(k, dogru, ref.read(bugunProvider));
    setState(() {
      dogru ? _dogru++ : _yanlis++;
      _notAcik = false;
    });
    if (!mounted) return;
    final s = tekrarSonucu(k.tekrarAsama, dogru, ref.read(bugunProvider));
    bilgiVer(
      context,
      s.tamamlandi
          ? 'Bu soru tamamlandı.'
          : dogru
          ? '${tekrarAraliklari[s.asama]} gün sonra tekrar gelecek.'
          : 'Yarın tekrar gelecek.',
    );
  }
}
