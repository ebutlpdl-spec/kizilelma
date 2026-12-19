import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/tema.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import 'bilesenler.dart';

/// Aramalı liste seçici (konu, ders seçimi). Seçilmezse null döner.
Future<String?> listedenSec(
  BuildContext context, {
  required String baslik,
  required List<String> secenekler,
  String? secili,
  bool serbestYazi = false,
  bool maarif = false,
  List<String> olmayanlar = const [],
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => _ListeSecici(
      baslik: baslik,
      secenekler: secenekler,
      secili: secili,
      serbestYazi: serbestYazi,
      maarif: maarif,
      olmayanlar: olmayanlar,
    ),
  );
}

class _ListeSecici extends StatefulWidget {
  const _ListeSecici({
    required this.baslik,
    required this.secenekler,
    this.secili,
    required this.serbestYazi,
    this.maarif = false,
    this.olmayanlar = const [],
  });
  final String baslik;
  final List<String> secenekler;
  final String? secili;
  final bool serbestYazi;

  /// Liste Maarif müfredatına göre: başlığın yanında MAARİF işareti çıkar.
  final bool maarif;

  /// Maarif programında olmayan konular: listenin sonunda, seçilemez.
  final List<String> olmayanlar;

  @override
  State<_ListeSecici> createState() => _ListeSeciciState();
}

class _ListeSeciciState extends State<_ListeSecici> {
  String _arama = '';

  @override
  Widget build(BuildContext context) {
    final a = aramaMetni(_arama);
    final liste = widget.secenekler
        .where((s) => a.isEmpty || aramaMetni(s).contains(a))
        .toList();
    return SizedBox(
      height: MediaQuery.sizeOf(context).height * 0.8,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: Text(widget.baslik, style: context.yazi.titleLarge),
                ),
                if (widget.maarif) const MaarifRozeti(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              autofocus: false,
              decoration: const InputDecoration(
                prefixIcon: Icon(Symbols.search),
                hintText: 'Ara',
              ),
              onChanged: (v) => setState(() => _arama = v),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount:
                  liste.length +
                  (widget.serbestYazi && _arama.trim().isNotEmpty ? 1 : 0) +
                  (a.isEmpty ? widget.olmayanlar.length : 0),
              itemBuilder: (_, i) {
                final ekle = widget.serbestYazi && _arama.trim().isNotEmpty;
                final olmayanBasi = liste.length + (ekle ? 1 : 0);
                if (i >= olmayanBasi) {
                  final k = widget.olmayanlar[i - olmayanBasi];
                  final soluk = context.renk.onSurfaceVariant;
                  return ListTile(
                    enabled: false,
                    title: Text(
                      k,
                      style: TextStyle(
                        color: soluk,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    trailing: Text(
                      "Maarif'te yok",
                      style: context.yazi.labelMedium?.copyWith(color: soluk),
                    ),
                  );
                }
                if (i == liste.length) {
                  return ListTile(
                    leading: const Icon(Symbols.add),
                    title: Text('"${_arama.trim()}" olarak ekle'),
                    onTap: () => Navigator.pop(context, _arama.trim()),
                  );
                }
                final s = liste[i];
                return ListTile(
                  title: Text(s),
                  trailing: s == widget.secili
                      ? const Icon(Symbols.check)
                      : null,
                  onTap: () => Navigator.pop(context, s),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Kaynak seçici: kitap listesinden seçim. "" = kaynak yok.
Future<String?> kaynakSec(
  BuildContext context,
  WidgetRef ref, {
  String? secili,
}) {
  final kaynaklar = ref.read(kaynaklarProvider).value ?? const [];
  return showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    builder: (c) => ListView(
      shrinkWrap: true,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text('Kaynak', style: c.yazi.titleLarge),
        ),
        ListTile(
          leading: const Icon(Symbols.block),
          title: const Text('Kaynak yok'),
          onTap: () => Navigator.pop(c, ''),
        ),
        for (final k in kaynaklar)
          ListTile(
            leading: const Icon(Symbols.book_2),
            title: Text(k.ad),
            subtitle: Text(k.ders),
            trailing: k.id == secili ? const Icon(Symbols.check) : null,
            onTap: () => Navigator.pop(c, k.id),
          ),
        if (kaynaklar.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'Henüz kaynak yok. Ana sayfadaki Kaynaklar kısayolundan kitap ekleyebilirsin.',
            ),
          ),
      ],
    ),
  );
}

/// Seçim satırı (dokununca seçici açılır).
class SecimSatiri extends StatelessWidget {
  const SecimSatiri({
    super.key,
    required this.etiket,
    required this.deger,
    required this.onTap,
    this.ikon,
  });
  final String etiket;
  final String? deger;
  final VoidCallback onTap;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: ikon == null ? null : Icon(ikon),
    title: Text(
      etiket,
      style: context.yazi.labelMedium?.copyWith(
        color: context.renk.onSurfaceVariant,
      ),
    ),
    subtitle: Text(
      deger ?? 'Seçilmedi',
      style: context.yazi.bodyLarge?.copyWith(
        color: deger == null
            ? context.renk.onSurfaceVariant
            : context.renk.onSurface,
      ),
    ),
    trailing: const Icon(Symbols.chevron_right),
    onTap: onTap,
  );
}
