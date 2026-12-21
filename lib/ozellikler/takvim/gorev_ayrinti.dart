import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/aktarma.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import 'gorev_duzenle.dart';
import 'gorev_islemleri.dart';
import 'pano.dart';
import 'takvim_modeli.dart';

/// Göreve dokununca açılan ayrıntı (Google Takvim'deki etkinlik kartı gibi).
Future<void> gorevAyrintisi(BuildContext context, Gorev g) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => _Ayrinti(id: g.id, ilk: g),
    );

/// Görevi canlı izler: tamamlandı işaretlenince kart da güncellenir.
final _gorevProvider = StreamProvider.autoDispose.family<Gorev?, String>((
  ref,
  id,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.gorevler,
  )..where((t) => t.id.equals(id))).watchSingleOrNull();
});

class _Ayrinti extends ConsumerWidget {
  const _Ayrinti({required this.id, required this.ilk});
  final String id;
  final Gorev ilk;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(_gorevProvider(id)).value ?? ilk;
    final renk = gorevRengi(renk: g.renk, ders: g.ders);
    final kural = TekrarKurali.coz(g.tekrar);
    final aktarma = aktarmaEtiketi(g.tarih, g.ilkTarih);
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );

    Widget satir(IconData ikon, String yazi) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 40, child: Icon(ikon, size: 22)),
          Expanded(child: Text(yazi, style: context.yazi.bodyLarge)),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Spacer(),
              IconButton(
                tooltip: 'Düzenle',
                icon: const Icon(Symbols.edit),
                onPressed: () {
                  Navigator.pop(context);
                  gorevDuzenle(context, gorev: g, gun: g.tarih);
                },
              ),
              IconButton(
                tooltip: 'Kopyala',
                icon: const Icon(Symbols.content_copy),
                onPressed: () {
                  // Panoya alınır; takvimde dokunulan yere yapıştırılır.
                  ref.read(panoProvider.notifier).kopyala(g);
                  Navigator.pop(context);
                },
              ),
              IconButton(
                tooltip: 'Sil',
                icon: const Icon(Symbols.delete),
                onPressed: () async {
                  final db = ref.read(veritabaniProvider);
                  if (g.seriId != null) {
                    final k = await kapsamSor(
                      context,
                      baslik: 'Tekrarlanan görevi sil',
                    );
                    if (k == null) return;
                    await db.seridenSil(g, k);
                  } else {
                    final ok = await onayIste(
                      context,
                      g.konuTekrarId != null ? 'Tekrarı atla' : 'Görevi sil',
                      g.konuTekrarId != null
                          ? '"${g.baslik}" atlanır, sıradaki tekrar planlanır.'
                          : '"${g.baslik}" silinsin mi?',
                      evet: g.konuTekrarId != null ? 'Atla' : 'Sil',
                    );
                    if (!ok) return;
                    await db.gorevSil(g);
                  }
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 40,
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: renk,
                        borderRadius: BorderRadius.circular(5),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      g.baslik,
                      style: context.yazi.headlineSmall?.copyWith(
                        decoration: g.yapildi
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      [
                        tarihYaz(g.tarih, gunAdi: true),
                        g.saatDk == null
                            ? 'Tüm gün'
                            : saatAraligi(g.saatDk!, g.sureDk, uzun: true),
                      ].join(' · '),
                      style: ikincil,
                    ),
                    if (kural != null)
                      Text(
                        '${kural.yazi(g.tarih)}'
                        '${g.tekrarBitis == null ? '' : ' · ${tarihYaz(g.tekrarBitis!, yil: false)} tarihine kadar'}',
                        style: ikincil,
                      ),
                    if (aktarma != null) ...[
                      const SizedBox(height: 6),
                      Etiket(aktarma, renk: Renkler.turuncu),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (g.ders != null) satir(Symbols.school, g.ders!),
          if (g.saatDk == null && g.sureDk != null)
            satir(Symbols.timer, 'Planlanan süre: ${sureYaz(g.sureDk!)}'),
          if (g.hatirlatici)
            satir(Symbols.notifications, hatirlatmaYaz(g.hatirlatmaDk ?? 0)),
          if (g.alarm) satir(Symbols.alarm, 'Alarm'),
          if (g.notMetni != null) satir(Symbols.notes, g.notMetni!),
          if (g.etkinlik)
            satir(Symbols.event_available, 'Etkinlik · işaretlenmez'),
          if (g.konuTekrarId != null)
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                icon: const Icon(Symbols.event_repeat),
                label: const Text('Tekrar planını aç'),
                onPressed: () {
                  final yonlendirici = GoRouter.of(context);
                  Navigator.pop(context);
                  yonlendirici.push('/konu-tekrari/${g.konuTekrarId}');
                },
              ),
            ),
          const SizedBox(height: 16),
          if (!g.etkinlik)
            g.yapildi
                ? OutlinedButton.icon(
                    icon: const Icon(Symbols.undo),
                    label: const Text('Tamamlanmadı olarak işaretle'),
                    onPressed: () =>
                        ref.read(veritabaniProvider).gorevYapildi(g, false),
                  )
                : FilledButton.icon(
                    icon: const Icon(Symbols.check),
                    label: const Text('Tamamlandı olarak işaretle'),
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      ref.read(veritabaniProvider).gorevYapildi(g, true);
                      Navigator.pop(context);
                    },
                  ),
        ],
      ),
    );
  }
}
