import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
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
    ),
  );
}

class _ListeSecici extends StatefulWidget {
  const _ListeSecici({
    required this.baslik,
    required this.secenekler,
    this.secili,
    required this.serbestYazi,
  });
  final String baslik;
  final List<String> secenekler;
  final String? secili;
  final bool serbestYazi;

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
                  (widget.serbestYazi && _arama.trim().isNotEmpty ? 1 : 0),
              itemBuilder: (_, i) {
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

/// Konu seçici. Alt konusu olan ünitenin içine girilir; orada ünitenin tümü ya
/// da tek bir konu seçilir. Arama bütün ünitelerin içinde yapılır.
Future<String?> konuSec(
  BuildContext context, {
  required String alan,
  required String ders,
  required Mufredat mufredat,
  String? secili,
}) {
  final maarif = mufredat == Mufredat.maarif;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (c) => _KonuSecici(
      baslik: '$ders konuları',
      uniteler: uniteler(alan, ders, mufredat: mufredat),
      secili: secili,
      maarif: maarif && maarifListesiVar(alan, ders),
      olmayanlar: maarif ? maarifteOlmayanlar(alan, ders) : const [],
    ),
  );
}

class _KonuSecici extends StatefulWidget {
  const _KonuSecici({
    required this.baslik,
    required this.uniteler,
    required this.maarif,
    required this.olmayanlar,
    this.secili,
  });
  final String baslik;
  final List<Unite> uniteler;
  final String? secili;

  /// Liste Maarif müfredatına göre: başlığın yanında MAARİF işareti çıkar.
  final bool maarif;

  /// Maarif programında olmayan konular: listenin sonunda, seçilemez.
  final List<String> olmayanlar;

  @override
  State<_KonuSecici> createState() => _KonuSeciciState();
}

class _KonuSeciciState extends State<_KonuSecici> {
  final _arama = TextEditingController();

  /// İçine girilmiş ünite. Seçili konu bir ünitenin içindeyse oradan başlar.
  late Unite? _unite = widget.uniteler
      .where((u) => u.altlar.contains(widget.secili))
      .firstOrNull;

  @override
  void dispose() {
    _arama.dispose();
    super.dispose();
  }

  Widget _satir(String konu, {String? baslik, String? alt}) => ListTile(
    title: Text(baslik ?? konu),
    subtitle: alt == null ? null : Text(alt),
    trailing: konu == widget.secili ? const Icon(Symbols.check) : null,
    onTap: () => Navigator.pop(context, konu),
  );

  Widget _uniteSatiri(Unite u) => u.altlar.isEmpty
      ? _satir(u.ad)
      : ListTile(
          title: Text(u.ad),
          subtitle: Text('${u.altlar.length} konu'),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (u.ad == widget.secili) const Icon(Symbols.check),
              const Icon(Symbols.chevron_right),
            ],
          ),
          onTap: () => setState(() => _unite = u),
        );

  List<Widget> _satirlar() {
    final yazilan = _arama.text.trim();
    final a = aramaMetni(yazilan);
    if (a.isNotEmpty) {
      return [
        for (final u in widget.uniteler) ...[
          if (aramaMetni(u.ad).contains(a)) _uniteSatiri(u),
          for (final k in u.altlar)
            if (aramaMetni(k).contains(a)) _satir(k, alt: u.ad),
        ],
        ListTile(
          leading: const Icon(Symbols.add),
          title: Text('"$yazilan" olarak ekle'),
          onTap: () => Navigator.pop(context, yazilan),
        ),
      ];
    }
    final u = _unite;
    if (u != null) {
      return [
        _satir(u.ad, baslik: 'Tümü', alt: 'Ünitenin tamamı'),
        const Divider(height: 1),
        for (final k in u.altlar) _satir(k),
      ];
    }
    final soluk = context.renk.onSurfaceVariant;
    return [
      for (final u in widget.uniteler) _uniteSatiri(u),
      for (final k in widget.olmayanlar)
        ListTile(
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
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final u = _arama.text.trim().isEmpty ? _unite : null;
    final satirlar = _satirlar();
    return PopScope(
      canPop: u == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _unite = null);
      },
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(u == null ? 16 : 4, 0, 16, 8),
              child: Row(
                children: [
                  if (u != null)
                    IconButton(
                      tooltip: 'Ünitelere dön',
                      icon: const Icon(Symbols.arrow_back),
                      onPressed: () => setState(() => _unite = null),
                    ),
                  Expanded(
                    child: Text(
                      u?.ad ?? widget.baslik,
                      style: context.yazi.titleLarge,
                    ),
                  ),
                  if (widget.maarif) const MaarifRozeti(),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                controller: _arama,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Symbols.search),
                  hintText: 'Bütün konularda ara',
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Expanded(
              child: ListView.builder(
                key: ValueKey(u?.ad),
                itemCount: satirlar.length,
                itemBuilder: (_, i) => satirlar[i],
              ),
            ),
          ],
        ),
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
