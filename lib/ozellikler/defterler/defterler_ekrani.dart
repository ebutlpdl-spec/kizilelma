import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/aralikli_tekrar.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/veritabani.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import '../ortak/bilesenler.dart';
import 'defter_islemleri.dart';

/// Defterler: Yanlışlar, İyi sorular, Notlar, Önemli bilgiler.
class DefterlerEkrani extends ConsumerStatefulWidget {
  const DefterlerEkrani({super.key});

  @override
  ConsumerState<DefterlerEkrani> createState() => _DefterlerEkraniState();
}

class _DefterlerEkraniState extends ConsumerState<DefterlerEkrani>
    with SingleTickerProviderStateMixin {
  late final _sekme = TabController(length: defterTurleri.length, vsync: this);
  final _arama = TextEditingController();
  String _aranan = '';

  @override
  void initState() {
    super.initState();
    _sekme.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _sekme.dispose();
    _arama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tekrar = ref.watch(tekrarListesiProvider).value?.length ?? 0;
    final defter = defterTurleri[_sekme.index];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Defterler'),
        actions: [
          TextButton.icon(
            onPressed: () => context.push('/tekrar'),
            icon: Badge(
              isLabelVisible: tekrar > 0,
              label: Text('$tekrar'),
              child: const Icon(Symbols.replay),
            ),
            label: const Text('Tekrar'),
          ),
          const SizedBox(width: 4),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: SearchBar(
                  controller: _arama,
                  hintText: 'Defterlerde ara',
                  leading: const Icon(Symbols.search),
                  elevation: const WidgetStatePropertyAll(0),
                  constraints: const BoxConstraints(minHeight: 48),
                  trailing: [
                    if (_aranan.isNotEmpty)
                      IconButton(
                        tooltip: 'Aramayı temizle',
                        onPressed: () => setState(() {
                          _arama.clear();
                          _aranan = '';
                        }),
                        icon: const Icon(Symbols.close),
                      ),
                  ],
                  onChanged: (v) =>
                      setState(() => _aranan = aramaMetni(v.trim())),
                ),
              ),
              TabBar(
                controller: _sekme,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                tabs: [for (final d in defterTurleri) Tab(text: d.ad)],
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'defter_ekle',
        onPressed: () => context.push('/defter-kaydi?defter=${defter.kod}'),
        icon: const Icon(Symbols.add),
        label: const Text('Kayıt ekle'),
      ),
      body: TabBarView(
        controller: _sekme,
        children: [
          for (final d in defterTurleri)
            _DefterListesi(defter: d, aranan: _aranan),
        ],
      ),
    );
  }
}

class _DefterListesi extends ConsumerStatefulWidget {
  const _DefterListesi({required this.defter, required this.aranan});
  final DefterTuru defter;
  final String aranan;

  @override
  ConsumerState<_DefterListesi> createState() => _DefterListesiState();
}

class _DefterListesiState extends ConsumerState<_DefterListesi>
    with AutomaticKeepAliveClientMixin {
  String? _kaynak; // yanlışlar: kaynak filtresi ('' = kaynaksız)
  String? _etiket; // iyi sorular: ogretici / zorlayici
  bool _zorlugaGore = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final kod = widget.defter.kod;
    final tum = ref.watch(defterKayitlariProvider(kod)).value;
    final kaynakAdlari = ref.watch(kaynakAdlariProvider);
    final tekrar = kod == 'yanlislar'
        ? ref.watch(tekrarListesiProvider).value?.length ?? 0
        : 0;
    if (tum == null) return const SizedBox.shrink();

    var liste = tum.where((k) {
      if (_kaynak != null && (k.kaynakId ?? '') != _kaynak) return false;
      if (_etiket != null && k.etiket != _etiket) return false;
      if (widget.aranan.isEmpty) return true;
      final metin = aramaMetni(
        [
          k.ders,
          k.konu,
          k.notMetni,
          k.yer,
          k.hataTuru,
          kaynakAdlari[k.kaynakId],
          iyiSoruEtiketleri[k.etiket],
        ].whereType<String>().join(' '),
      );
      return metin.contains(widget.aranan);
    }).toList();
    if (_zorlugaGore) {
      liste = [...liste]
        ..sort((a, b) => (b.zorluk ?? 0).compareTo(a.zorluk ?? 0));
    }

    final ustKisim = <Widget>[
      if (kod == 'yanlislar' && tekrar > 0)
        Kutu(
          renk: context.renk.primary.withValues(alpha: 0.08),
          onTap: () => context.push('/tekrar'),
          child: Row(
            children: [
              Icon(Symbols.replay, color: context.renk.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$tekrar soru tekrar bekliyor',
                  style: context.yazi.titleSmall,
                ),
              ),
              Text(
                'Tekrar çöz',
                style: context.yazi.labelLarge?.copyWith(
                  color: context.renk.primary,
                ),
              ),
            ],
          ),
        ),
      if (kod == 'yanlislar' && tum.isNotEmpty)
        _filtreSatiri([
          FilterChip(
            avatar: const Icon(Symbols.book_2, size: 18),
            label: Text(
              _kaynak == null
                  ? 'Tüm kaynaklar'
                  : _kaynak!.isEmpty
                  ? 'Kaynaksız'
                  : (kaynakAdlari[_kaynak] ?? 'Kaynak'),
            ),
            selected: _kaynak != null,
            onSelected: (_) => _kaynakSec(tum, kaynakAdlari),
          ),
        ]),
      if (kod == 'iyi_sorular' && tum.isNotEmpty)
        _filtreSatiri([
          for (final e in iyiSoruEtiketleri.entries)
            FilterChip(
              label: Text(e.value),
              selected: _etiket == e.key,
              onSelected: (v) => setState(() => _etiket = v ? e.key : null),
            ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Tarih'),
            selected: !_zorlugaGore,
            onSelected: (_) => setState(() => _zorlugaGore = false),
          ),
          ChoiceChip(
            label: const Text('Zorluk'),
            selected: _zorlugaGore,
            onSelected: (_) => setState(() => _zorlugaGore = true),
          ),
        ]),
    ];

    if (tum.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Kutu(
            child: BosDurum(
              ikon: widget.defter.ikon,
              aciklama:
                  '${widget.defter.aciklama} Eklemek için "Kayıt ekle"ye dokun.',
            ),
          ),
        ],
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
      itemCount: ustKisim.length + (liste.isEmpty ? 1 : liste.length),
      itemBuilder: (_, i) {
        if (i < ustKisim.length) return ustKisim[i];
        if (liste.isEmpty) {
          return const Kutu(
            child: BosDurum(
              ikon: Symbols.search_off,
              baslik: 'Sonuç yok',
              aciklama: 'Aramayı ya da filtreyi değiştir.',
            ),
          );
        }
        final k = liste[i - ustKisim.length];
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: DefterKarti(kayit: k, kaynakAdi: kaynakAdlari[k.kaynakId]),
        );
      },
    );
  }

  Widget _filtreSatiri(List<Widget> cipler) => SizedBox(
    height: 52,
    child: ListView(
      scrollDirection: Axis.horizontal,
      children: [
        for (final c in cipler)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(child: c),
          ),
      ],
    ),
  );

  Future<void> _kaynakSec(
    List<DefterKaydi> tum,
    Map<String, String> adlar,
  ) async {
    final idler = tum.map((k) => k.kaynakId ?? '').toSet();
    final secim = await showModalBottomSheet<String>(
      context: context,
      useSafeArea: true,
      builder: (c) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text('Tüm kaynaklar'),
            onTap: () => Navigator.pop(c, '*'),
          ),
          for (final id in idler)
            ListTile(
              leading: const Icon(Symbols.book_2),
              title: Text(
                id.isEmpty ? 'Kaynaksız' : (adlar[id] ?? 'Silinmiş kaynak'),
              ),
              trailing: Text(
                '${tum.where((k) => (k.kaynakId ?? '') == id).length}',
              ),
              onTap: () => Navigator.pop(c, id),
            ),
        ],
      ),
    );
    if (secim == null) return;
    setState(() => _kaynak = secim == '*' ? null : secim);
  }
}

/// Defter kaydı kartı (listelerde ve kaynak ekranında kullanılır).
class DefterKarti extends ConsumerWidget {
  const DefterKarti({super.key, required this.kayit, this.kaynakAdi});
  final DefterKaydi kayit;
  final String? kaynakAdi;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final k = kayit;
    final baslik = [k.ders, k.konu].whereType<String>().join(' · ');
    final alt = [
      kaynakAdi,
      k.yer,
    ].whereType<String>().where((e) => e.isNotEmpty).join(' · ');
    return Kutu(
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/defter-kaydi?defter=${k.defter}&id=${k.id}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (k.fotoVar) ...[
            FotoKucuk(id: k.id, boyut: 64),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  baslik.isEmpty ? 'Dersi seçilmemiş kayıt' : baslik,
                  style: context.yazi.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (alt.isNotEmpty)
                  Text(
                    alt,
                    style: context.yazi.bodySmall?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                if ((k.notMetni ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      k.notMetni!,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.yazi.bodyMedium,
                    ),
                  ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (k.hataTuru != null)
                      Etiket(k.hataTuru!, renk: Renkler.kizil),
                    if (k.etiket != null)
                      Etiket(
                        iyiSoruEtiketleri[k.etiket] ?? k.etiket!,
                        renk: Renkler.mavi,
                      ),
                    if (k.zorluk != null)
                      Etiket('Zorluk ${k.zorluk}/5', renk: Renkler.turuncu),
                    if (k.defter == 'yanlislar') _tekrarEtiketi(k),
                    Etiket(
                      tarihYaz(gunAnahtari(k.olusturuldu), yil: false),
                      renk: Renkler.ikincilYazi,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tekrarEtiketi(DefterKaydi k) {
    if (k.tekrarAsama >= tekrarTamam) {
      return const Etiket('Tekrar tamam', renk: Renkler.yesil);
    }
    if (k.tekrarTarihi == null) return const SizedBox.shrink();
    return Etiket(
      'Tekrar ${k.tekrarAsama + 1}/3 · ${tarihYaz(k.tekrarTarihi!, yil: false)}',
      renk: Renkler.mavi,
    );
  }
}

/// Küçük fotoğraf.
class FotoKucuk extends ConsumerWidget {
  const FotoKucuk({super.key, required this.id, this.boyut = 64});
  final String id;
  final double boyut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final veri = ref.watch(fotoProvider(id)).value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: boyut,
        height: boyut,
        color: context.renk.surfaceContainerHighest,
        child: veri == null
            ? Icon(Symbols.image, color: context.renk.onSurfaceVariant)
            : Image.memory(
                veri,
                fit: BoxFit.cover,
                cacheWidth: (boyut * 3).round(),
                gaplessPlayback: true,
              ),
      ),
    );
  }
}
