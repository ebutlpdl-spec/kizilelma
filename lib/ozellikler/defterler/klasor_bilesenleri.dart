import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import 'defter_islemleri.dart';

/// Klasör adı sorar (yeni klasör ya da yeniden adlandırma).
/// Vazgeçilirse ya da ad boşsa null döner.
Future<String?> klasorAdiSor(BuildContext context, {String? eski}) async {
  final ad = await showDialog<String>(
    context: context,
    builder: (_) => _KlasorAdiPenceresi(eski: eski),
  );
  final t = ad?.trim();
  return t == null || t.isEmpty ? null : t;
}

class _KlasorAdiPenceresi extends StatefulWidget {
  const _KlasorAdiPenceresi({this.eski});
  final String? eski;

  @override
  State<_KlasorAdiPenceresi> createState() => _KlasorAdiPenceresiState();
}

class _KlasorAdiPenceresiState extends State<_KlasorAdiPenceresi> {
  late final _ad = TextEditingController(text: widget.eski);

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: Text(
      widget.eski == null ? 'Yeni klasör' : 'Klasörü yeniden adlandır',
    ),
    content: TextField(
      controller: _ad,
      autofocus: true,
      maxLength: 40,
      textCapitalization: TextCapitalization.sentences,
      decoration: const InputDecoration(
        labelText: 'Klasör adı',
        hintText: 'Örnek: Türev',
      ),
      onSubmitted: (v) => Navigator.pop(context, v),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(context, _ad.text),
        child: Text(widget.eski == null ? 'Oluştur' : 'Kaydet'),
      ),
    ],
  );
}

/// Klasör seçtirir (kayıt ya da klasör taşırken, kayıt eklerken).
/// Dönen değer: null = vazgeçildi, '' = defterin ana sayfası, aksi halde
/// seçilen klasörün kimliği. [haric] verilirse o klasör ve içindekiler
/// listelenmez (bir klasör kendi içine taşınamaz).
Future<String?> klasorSec(
  BuildContext context, {
  required String defter,
  required String baslik,
  required String eylem,
  String? baslangic,
  String? haric,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _KlasorSecici(
    defter: defter,
    baslik: baslik,
    eylem: eylem,
    baslangic: baslangic,
    haric: haric,
  ),
);

class _KlasorSecici extends ConsumerStatefulWidget {
  const _KlasorSecici({
    required this.defter,
    required this.baslik,
    required this.eylem,
    this.baslangic,
    this.haric,
  });
  final String defter;
  final String baslik;
  final String eylem;
  final String? baslangic;
  final String? haric;

  @override
  ConsumerState<_KlasorSecici> createState() => _KlasorSeciciState();
}

class _KlasorSeciciState extends ConsumerState<_KlasorSecici> {
  late String? _acik = widget.baslangic;

  Future<void> _yeniKlasor(String? ust) async {
    final ad = await klasorAdiSor(context);
    if (ad == null) return;
    final id = await ref
        .read(veritabaniProvider)
        .klasorEkle(widget.defter, ust, ad);
    if (mounted) setState(() => _acik = id);
  }

  @override
  Widget build(BuildContext context) {
    final agac = ref.watch(klasorAgaciProvider(widget.defter));
    var acik = agac.gecerli(_acik);
    // Taşınan klasörün içi hedef olamaz: onun üstünden başla.
    final haric = widget.haric;
    while (haric != null && acik != null && agac.icindeMi(acik, haric)) {
      acik = agac.ustu(acik);
    }
    final altlar = [
      for (final k in agac.altlar(acik))
        if (haric == null || k.id != haric) k,
    ];
    final defterAdi = defterTuru(widget.defter).ad;
    final yol = agac.yolMetni(acik);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.75,
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.baslik, style: context.yazi.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                if (acik != null)
                  IconButton(
                    tooltip: 'Üst klasör',
                    onPressed: () => setState(() => _acik = agac.ustu(acik!)),
                    icon: const Icon(Symbols.arrow_back),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(Symbols.home),
                  ),
                Expanded(
                  child: Text(
                    yol.isEmpty
                        ? '$defterAdi (ana sayfa)'
                        : '$defterAdi › $yol',
                    style: context.yazi.bodyMedium?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _yeniKlasor(acik),
                  icon: const Icon(Symbols.create_new_folder),
                  label: const Text('Yeni klasör'),
                ),
              ],
            ),
            const Divider(height: 8),
            Flexible(
              child: altlar.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Burada alt klasör yok.',
                        textAlign: TextAlign.center,
                        style: context.yazi.bodyMedium?.copyWith(
                          color: context.renk.onSurfaceVariant,
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: altlar.length,
                      itemBuilder: (_, i) {
                        final k = altlar[i];
                        final alt = agac.altlar(k.id).length;
                        return ListTile(
                          leading: const Icon(Symbols.folder, fill: 1),
                          title: Text(k.ad),
                          subtitle: alt == 0 ? null : Text('$alt alt klasör'),
                          trailing: const Icon(Symbols.chevron_right),
                          onTap: () => setState(() => _acik = k.id),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => Navigator.pop(context, acik ?? ''),
              icon: const Icon(Symbols.check),
              label: Text(widget.eylem),
            ),
          ],
        ),
      ),
    );
  }
}
