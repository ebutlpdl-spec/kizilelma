import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/aralikli_tekrar.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../kaynaklar/kaynak_islemleri.dart';
import '../ortak/bilesenler.dart';
import 'defter_islemleri.dart';
import 'klasor_agaci.dart';
import 'klasor_bilesenleri.dart';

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
        onPressed: () {
          final klasor = ref
              .read(klasorAgaciProvider(defter.kod))
              .gecerli(ref.read(acikKlasorProvider(defter.kod)));
          context.push(
            '/defter-kaydi?defter=${defter.kod}'
            '${klasor == null ? '' : '&klasor=$klasor'}',
          );
        },
        icon: const Icon(Symbols.add),
        label: const Text('Kayıt ekle'),
      ),
      body: TabBarView(
        controller: _sekme,
        children: [
          for (final (i, d) in defterTurleri.indexed)
            _DefterListesi(
              defter: d,
              aranan: _aranan,
              aktif: i == _sekme.index,
            ),
        ],
      ),
    );
  }
}

class _DefterListesi extends ConsumerStatefulWidget {
  const _DefterListesi({
    required this.defter,
    required this.aranan,
    required this.aktif,
  });
  final DefterTuru defter;
  final String aranan;

  /// Görünen sekme mi? (Geri tuşunu sadece görünen sekme yakalar.)
  final bool aktif;

  @override
  ConsumerState<_DefterListesi> createState() => _DefterListesiState();
}

class _DefterListesiState extends ConsumerState<_DefterListesi>
    with AutomaticKeepAliveClientMixin {
  String? _kaynak; // yanlışlar: kaynak filtresi ('' = kaynaksız)
  String? _etiket; // iyi sorular: ogretici / zorlayici
  bool _zorlugaGore = false;
  final _secili = <String>{}; // taşımak için seçilen kayıtlar

  @override
  bool get wantKeepAlive => true;

  String get _kod => widget.defter.kod;

  void _klasorAc(String? id) {
    setState(_secili.clear);
    ref.read(acikKlasorProvider(_kod).notifier).ac(id);
  }

  void _sec(String id) => setState(() {
    if (!_secili.remove(id)) _secili.add(id);
  });

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final kod = _kod;
    final tum = ref.watch(defterKayitlariProvider(kod)).value;
    final agac = ref.watch(klasorAgaciProvider(kod));
    final acik = agac.gecerli(ref.watch(acikKlasorProvider(kod)));
    final kaynakAdlari = ref.watch(kaynakAdlariProvider);
    final tekrar = kod == 'yanlislar'
        ? ref.watch(tekrarListesiProvider).value?.length ?? 0
        : 0;
    if (tum == null) return const SizedBox.shrink();
    // Başka cihazda silinen kayıtlar seçimden düşer.
    _secili.retainWhere((id) => tum.any((k) => k.id == id));

    final aramaVar = widget.aranan.isNotEmpty;
    final filtreVar = _kaynak != null || _etiket != null;

    // Klasör başına kayıt sayıları: doğrudan ve alt klasörlerle birlikte.
    final dogrudan = <String?, int>{};
    final toplam = <String, int>{};
    for (final k in tum) {
      final kk = agac.gecerli(k.klasorId);
      dogrudan[kk] = (dogrudan[kk] ?? 0) + 1;
      for (final y in agac.yol(kk)) {
        toplam[y.id] = (toplam[y.id] ?? 0) + 1;
      }
    }

    // Arama bütün defterde; filtre açık klasörde ve alt klasörlerinde;
    // ikisi de yoksa sadece açık klasördeki kayıtlar.
    var liste = tum.where((k) {
      final kk = agac.gecerli(k.klasorId);
      if (!aramaVar) {
        if (filtreVar) {
          if (acik != null && !agac.icindeMi(kk, acik)) return false;
        } else if (kk != acik) {
          return false;
        }
      }
      if (_kaynak != null && (k.kaynakId ?? '') != _kaynak) return false;
      if (_etiket != null && k.etiket != _etiket) return false;
      if (!aramaVar) return true;
      final metin = aramaMetni(
        [
          k.ders,
          k.konu,
          k.notMetni,
          k.yer,
          k.hataTuru,
          kaynakAdlari[k.kaynakId],
          iyiSoruEtiketleri[k.etiket],
          agac.yolMetni(kk),
        ].whereType<String>().join(' '),
      );
      return metin.contains(widget.aranan);
    }).toList();
    if (_zorlugaGore) {
      liste = [...liste]
        ..sort((a, b) => (b.zorluk ?? 0).compareTo(a.zorluk ?? 0));
    }

    final klasorler = aramaVar
        ? [
            for (final y in agac.altAgacHepsi())
              if (aramaMetni(y.ad).contains(widget.aranan)) y,
          ]
        : filtreVar
        ? const <Klasor>[]
        : agac.altlar(acik);

    final ustKisim = <Widget>[
      if (_secili.isNotEmpty)
        _secimCubugu(agac, acik)
      else if (!aramaVar)
        _klasorCubugu(agac, acik),
      if (kod == 'yanlislar' && tekrar > 0 && acik == null && !aramaVar)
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
      for (final y in klasorler)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _KlasorKarti(
            klasor: y,
            altKlasor: agac.altlar(y.id).length,
            kayit: toplam[y.id] ?? 0,
            yol: aramaVar ? agac.yolMetni(agac.ustu(y.id)) : null,
            onTap: () {
              if (aramaVar) {
                FocusScope.of(context).unfocus();
              }
              _klasorAc(y.id);
            },
            onMenu: (islem) =>
                _klasorIslemi(islem, y, agac, dogrudan[y.id] ?? 0),
          ),
        ),
    ];

    final Widget? bos = switch (null) {
      _ when tum.isEmpty && agac.bos => Kutu(
        child: BosDurum(
          ikon: widget.defter.ikon,
          aciklama:
              '${widget.defter.aciklama} Eklemek için "Kayıt ekle"ye dokun. '
              'Düzenli tutmak için "Yeni klasör" ile klasör açabilirsin.',
        ),
      ),
      _ when liste.isNotEmpty || klasorler.isNotEmpty => null,
      _ when aramaVar || filtreVar => const Kutu(
        child: BosDurum(
          ikon: Symbols.search_off,
          baslik: 'Sonuç yok',
          aciklama: 'Aramayı ya da filtreyi değiştir.',
        ),
      ),
      _ when acik != null => const Kutu(
        child: BosDurum(
          ikon: Symbols.folder_open,
          baslik: 'Bu klasör boş',
          aciklama:
              'Buraya kayıt eklemek için "Kayıt ekle"ye, içine klasör açmak '
              'için "Yeni klasör"e dokun.',
        ),
      ),
      _ => const Kutu(
        child: BosDurum(
          ikon: Symbols.folder,
          baslik: 'Ana sayfada kayıt yok',
          aciklama: 'Kayıtların klasörlerde.',
        ),
      ),
    };

    final sayi = ustKisim.length + (bos != null ? 1 : liste.length);
    return PopScope(
      canPop: !widget.aktif || (_secili.isEmpty && acik == null),
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_secili.isNotEmpty) {
          setState(_secili.clear);
        } else if (acik != null) {
          _klasorAc(agac.ustu(acik));
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        itemCount: sayi,
        itemBuilder: (_, i) {
          if (i < ustKisim.length) return ustKisim[i];
          if (bos != null) return bos;
          final k = liste[i - ustKisim.length];
          final kk = agac.gecerli(k.klasorId);
          final seciliyor = _secili.isNotEmpty;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: DefterKarti(
              kayit: k,
              kaynakAdi: kaynakAdlari[k.kaynakId],
              klasorYolu: (aramaVar || filtreVar) && kk != acik
                  ? agac.yolMetni(kk)
                  : null,
              secili: seciliyor ? _secili.contains(k.id) : null,
              onTap: seciliyor ? () => _sec(k.id) : null,
              onLongPress: () => _sec(k.id),
            ),
          );
        },
      ),
    );
  }

  /// Klasör yolu ("Yanlışlar › Matematik › Türev") ve "Yeni klasör".
  Widget _klasorCubugu(KlasorAgaci agac, String? acik) {
    final yol = agac.yol(acik);
    final soluk = context.yazi.labelLarge?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          if (acik != null)
            IconButton(
              tooltip: 'Üst klasör',
              onPressed: () => _klasorAc(agac.ustu(acik)),
              icon: const Icon(Symbols.arrow_back),
            ),
          Expanded(
            // Kısa yol solda durur; uzun yolda son klasör görünür kalır.
            child: LayoutBuilder(
              builder: (_, sinir) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: sinir.maxWidth),
                  child: Row(
                    children: [
                      acik == null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Symbols.home,
                                    size: 20,
                                    color: context.renk.onSurfaceVariant,
                                  ),
                                  const SizedBox(width: 6),
                                  Text('Ana sayfa', style: soluk),
                                ],
                              ),
                            )
                          : IconButton(
                              tooltip: '${widget.defter.ad} ana sayfası',
                              onPressed: () => _klasorAc(null),
                              icon: const Icon(Symbols.home),
                            ),
                      for (final (i, y) in yol.indexed) ...[
                        Icon(
                          Symbols.chevron_right,
                          size: 18,
                          color: context.renk.onSurfaceVariant,
                        ),
                        TextButton(
                          onPressed: i == yol.length - 1
                              ? null
                              : () => _klasorAc(y.id),
                          child: Text(
                            y.ad,
                            style: i == yol.length - 1 ? soluk : null,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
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
    );
  }

  /// Kayıt seçilince: "N kayıt seçildi · Taşı".
  Widget _secimCubugu(KlasorAgaci agac, String? acik) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Kutu(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
      renk: context.renk.primary.withValues(alpha: 0.08),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Seçimi kaldır',
            onPressed: () => setState(_secili.clear),
            icon: const Icon(Symbols.close),
          ),
          Expanded(
            child: Text(
              '${_secili.length} kayıt seçildi',
              style: context.yazi.titleSmall,
            ),
          ),
          FilledButton.icon(
            onPressed: () => _seciliTasi(agac, acik),
            icon: const Icon(Symbols.drive_file_move),
            label: const Text('Taşı'),
          ),
        ],
      ),
    ),
  );

  Future<void> _yeniKlasor(String? ust) async {
    final ad = await klasorAdiSor(context);
    if (ad == null) return;
    await ref.read(veritabaniProvider).klasorEkle(_kod, ust, ad);
  }

  Future<void> _seciliTasi(KlasorAgaci agac, String? acik) async {
    final n = _secili.length;
    final hedef = await klasorSec(
      context,
      defter: _kod,
      baslik: '$n kaydı taşı',
      eylem: 'Buraya taşı',
      baslangic: acik,
    );
    if (hedef == null || !mounted) return;
    final id = hedef.isEmpty ? null : hedef;
    await ref.read(veritabaniProvider).kayitlariTasi(_secili, id);
    if (!mounted) return;
    setState(_secili.clear);
    final yer = id == null
        ? '${widget.defter.ad} ana sayfası'
        : ref.read(klasorAgaciProvider(_kod)).yolMetni(id);
    bilgiVer(context, '$n kayıt taşındı: $yer');
  }

  Future<void> _klasorIslemi(
    _KlasorIslemi islem,
    Klasor y,
    KlasorAgaci agac,
    int dogrudanKayit,
  ) async {
    final db = ref.read(veritabaniProvider);
    switch (islem) {
      case _KlasorIslemi.adlandir:
        final ad = await klasorAdiSor(context, eski: y.ad);
        if (ad != null) await db.klasorAdDegistir(y.id, ad);
      case _KlasorIslemi.tasi:
        final hedef = await klasorSec(
          context,
          defter: _kod,
          baslik: '"${y.ad}" klasörünü taşı',
          eylem: 'Buraya taşı',
          baslangic: agac.ustu(y.id),
          haric: y.id,
        );
        if (hedef == null) return;
        final tamam = await db.klasorTasi(
          ref.read(klasorAgaciProvider(_kod)),
          y.id,
          hedef.isEmpty ? null : hedef,
        );
        if (!tamam && mounted) {
          bilgiVer(context, 'Bir klasör kendi içine taşınamaz.');
        }
      case _KlasorIslemi.sil:
        final alt = agac.altlar(y.id).length;
        final icerik = [
          if (alt > 0) '$alt klasör',
          if (dogrudanKayit > 0) '$dogrudanKayit kayıt',
        ].join(' ve ');
        final onay = await onayIste(
          context,
          'Klasörü sil',
          icerik.isEmpty
              ? '"${y.ad}" klasörü silinsin mi? Klasör boş.'
              : '"${y.ad}" klasörü silinsin mi? İçindeki $icerik '
                    '${agac[agac.ustu(y.id)] == null ? '${widget.defter.ad} ana sayfasına' : '"${agac[agac.ustu(y.id)]!.ad}" klasörüne'} '
                    'taşınır; hiçbir kayıt silinmez.',
        );
        if (!onay) return;
        await db.klasorSil(ref.read(klasorAgaciProvider(_kod)), y.id);
    }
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

enum _KlasorIslemi { adlandir, tasi, sil }

/// Klasör kartı: ad, içindekiler ve "⋮" menüsü.
class _KlasorKarti extends StatelessWidget {
  const _KlasorKarti({
    required this.klasor,
    required this.altKlasor,
    required this.kayit,
    required this.onTap,
    required this.onMenu,
    this.yol,
  });
  final Klasor klasor;
  final int altKlasor;
  final int kayit;
  final String? yol; // aramada: klasörün bulunduğu yer
  final VoidCallback onTap;
  final void Function(_KlasorIslemi) onMenu;

  @override
  Widget build(BuildContext context) {
    final icerik = [
      if (altKlasor > 0) '$altKlasor klasör',
      if (kayit > 0) '$kayit kayıt',
    ].join(' · ');
    final alt = [
      if (yol != null && yol!.isNotEmpty) yol!,
      icerik.isEmpty ? 'Boş' : icerik,
    ].join(' · ');
    // Ekran okuyucu için klasör kartı bir düğmedir ("Matematik, 3 kayıt").
    return Semantics(
      button: true,
      child: Kutu(
        padding: const EdgeInsets.fromLTRB(12, 4, 0, 4),
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              Symbols.folder,
              fill: 1,
              size: 30,
              color: context.renk.primary,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    klasor.ad,
                    style: context.yazi.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    alt,
                    style: context.yazi.bodySmall?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<_KlasorIslemi>(
              tooltip: 'Klasör işlemleri',
              icon: const Icon(Symbols.more_vert),
              onSelected: onMenu,
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: _KlasorIslemi.adlandir,
                  child: ListTile(
                    leading: Icon(Symbols.edit),
                    title: Text('Yeniden adlandır'),
                  ),
                ),
                PopupMenuItem(
                  value: _KlasorIslemi.tasi,
                  child: ListTile(
                    leading: Icon(Symbols.drive_file_move),
                    title: Text('Taşı'),
                  ),
                ),
                PopupMenuItem(
                  value: _KlasorIslemi.sil,
                  child: ListTile(
                    leading: Icon(Symbols.delete),
                    title: Text('Sil'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Defter kaydı kartı (listelerde ve kaynak ekranında kullanılır).
class DefterKarti extends ConsumerWidget {
  const DefterKarti({
    super.key,
    required this.kayit,
    this.kaynakAdi,
    this.klasorYolu,
    this.secili,
    this.onTap,
    this.onLongPress,
  });
  final DefterKaydi kayit;
  final String? kaynakAdi;

  /// Aramada ve filtrede: kaydın durduğu klasör.
  final String? klasorYolu;

  /// Seçim modunda seçili mi (null: seçim modu kapalı).
  final bool? secili;

  /// Verilmezse kayıt açılır.
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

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
      renk: secili == true
          ? context.renk.primary.withValues(alpha: 0.12)
          : null,
      onTap:
          onTap ??
          () => context.push('/defter-kaydi?defter=${k.defter}&id=${k.id}'),
      onLongPress: onLongPress,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (secili != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Icon(
                secili! ? Symbols.check_circle : Symbols.radio_button_unchecked,
                fill: secili! ? 1 : 0,
                color: secili!
                    ? context.renk.primary
                    : context.renk.onSurfaceVariant,
              ),
            ),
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
                if (klasorYolu != null && klasorYolu!.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        Symbols.folder,
                        size: 14,
                        color: context.renk.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          klasorYolu!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: context.yazi.bodySmall?.copyWith(
                            color: context.renk.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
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
