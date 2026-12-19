import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/kurallar/deneme.dart';
import '../../core/kurallar/net.dart';
import '../../core/tema.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import 'deneme_islemleri.dart';

/// Deneme ekleme / düzenleme (genel ya da branş).
class DenemeEkleEkrani extends ConsumerStatefulWidget {
  const DenemeEkleEkrani({
    super.key,
    required this.tur,
    required this.alan,
    this.id,
    this.ders,
  });
  final String tur;
  final String alan;
  final String? id;
  final String? ders;

  @override
  ConsumerState<DenemeEkleEkrani> createState() => _DenemeEkleEkraniState();
}

class _DenemeEkleEkraniState extends ConsumerState<DenemeEkleEkrani> {
  late String _tur = widget.tur;
  late String _alan = widget.alan;
  late String? _ders = widget.ders;
  late String _gun = ref.read(bugunProvider);
  final _ad = TextEditingController();
  final _strateji = TextEditingController();

  /// ders → [D, Y, B] metin kutuları
  final Map<String, List<TextEditingController>> _kutular = {};
  List<String> _sira = [];
  Map<String, int> _sureler = {};
  bool _siraKaydet = true;
  int _toplamSure = 0;
  Deneme? _eski;

  @override
  void initState() {
    super.initState();
    _siraSifirla();
    if (widget.id != null) _yukle();
  }

  void _siraSifirla() {
    _sira = [for (final b in denemeBolumleri(_alan)) b.ad];
    _sureler = {for (final b in _sira) b: 0};
  }

  List<TextEditingController> _kutu(String ders) => _kutular.putIfAbsent(
    ders,
    () => List.generate(3, (_) => TextEditingController()),
  );

  int _deger(String ders, int i) => int.tryParse(_kutu(ders)[i].text) ?? 0;

  Future<void> _yukle() async {
    final db = ref.read(veritabaniProvider);
    final d = await (db.select(
      db.denemeler,
    )..where((t) => t.id.equals(widget.id!))).getSingleOrNull();
    if (d == null || !mounted) return;
    setState(() {
      _eski = d;
      _tur = d.tur;
      _alan = d.alan;
      _ders = d.ders;
      _gun = d.gun;
      _ad.text = d.ad ?? '';
      _strateji.text = d.strateji ?? '';
      _toplamSure = d.toplamSureDk ?? 0;
      _siraSifirla();
      for (final s in sonuclariCoz(d.sonuclar)) {
        final k = _kutu(s.ders);
        k[0].text = '${s.d}';
        k[1].text = '${s.y}';
        k[2].text = '${s.b}';
      }
      if (d.cozumSirasi != null) {
        final kayitli = (jsonDecode(d.cozumSirasi!) as List).cast<String>();
        _sira = [...kayitli, ..._sira.where((e) => !kayitli.contains(e))];
      } else if (d.tur == 'genel') {
        _siraKaydet = false;
      }
      if (d.sureler != null) {
        _sureler = {
          ..._sureler,
          ...Map<String, dynamic>.from(jsonDecode(d.sureler!) as Map)
              .map((k, v) => MapEntry(k, (v as num).toInt())),
        };
      }
    });
  }

  @override
  void dispose() {
    _ad.dispose();
    _strateji.dispose();
    for (final l in _kutular.values) {
      for (final c in l) {
        c.dispose();
      }
    }
    super.dispose();
  }

  List<DersSonucu> _sonuclar() {
    final dersler = _tur == 'brans'
        ? [?_ders]
        : [
            for (final b in denemeBolumleri(_alan))
              for (final d in b.dersler) d.ders,
          ];
    return [
      for (final d in dersler)
        DersSonucu(d, _deger(d, 0), _deger(d, 1), _deger(d, 2)),
    ];
  }

  Future<void> _kaydet() async {
    final sonuclar = _sonuclar().where((s) => !s.bos).toList();
    if (_tur == 'brans' && _ders == null) {
      bilgiVer(context, 'Ders seç.');
      return;
    }
    if (sonuclar.isEmpty) {
      bilgiVer(context, 'En az bir ders için doğru, yanlış ya da boş gir.');
      return;
    }
    for (final s in sonuclar) {
      final en = dersSoruSayisi(_alan, s.ders);
      if (en > 0 && s.d + s.y + s.b > en) {
        bilgiVer(context, '${s.ders}: toplam $en soruyu geçemez.');
        return;
      }
    }
    final genel = _tur == 'genel';
    final sureToplam = genel
        ? _sureler.values.fold<int>(0, (a, b) => a + b)
        : _toplamSure;
    await ref
        .read(veritabaniProvider)
        .denemeKaydet(
          DenemelerCompanion(
            id: _eski == null ? const Value.absent() : Value(_eski!.id),
            tur: Value(_tur),
            alan: Value(_alan),
            gun: Value(_gun),
            ad: Value(_ad.text.trim().isEmpty ? null : _ad.text.trim()),
            ders: Value(genel ? null : _ders),
            sonuclar: Value(sonuclariYaz(sonuclar)),
            cozumSirasi: Value(genel && _siraKaydet ? jsonEncode(_sira) : null),
            sureler: Value(genel && _siraKaydet ? jsonEncode(_sureler) : null),
            toplamSureDk: Value(sureToplam == 0 ? null : sureToplam),
            strateji: Value(
              !genel && _strateji.text.trim().isNotEmpty
                  ? _strateji.text.trim()
                  : null,
            ),
          ),
        );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final genel = _tur == 'genel';
    final net = toplamNet(_sonuclar());
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _eski == null
              ? (genel ? 'Genel deneme ekle' : 'Branş denemesi ekle')
              : 'Denemeyi düzenle',
        ),
        actions: [
          if (_eski != null)
            IconButton(
              tooltip: 'Sil',
              icon: const Icon(Symbols.delete),
              onPressed: () async {
                if (!await onayIste(
                  context,
                  'Deneme silinsin mi?',
                  'Bu denemenin sonuçları silinir.',
                )) {
                  return;
                }
                await ref.read(veritabaniProvider).denemeSil(_eski!.id);
                if (context.mounted) Navigator.pop(context);
              },
            ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  netYaz(net),
                  style: context.yazi.headlineSmall?.copyWith(
                    fontFamily: 'SpaceGrotesk',
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: _kaydet,
                icon: const Icon(Symbols.check),
                label: const Text('Kaydet'),
              ),
            ],
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          if (_eski == null) ...[
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'genel', label: Text('Genel')),
                ButtonSegment(value: 'brans', label: Text('Branş')),
              ],
              selected: {_tur},
              onSelectionChanged: (s) => setState(() => _tur = s.first),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'TYT', label: Text('TYT')),
                ButtonSegment(value: 'AYT', label: Text('AYT')),
              ],
              selected: {_alan},
              onSelectionChanged: (s) => setState(() {
                _alan = s.first;
                _siraSifirla();
                if (_ders != null && !bransDersleri(_alan).contains(_ders)) {
                  _ders = null;
                }
              }),
            ),
          ],
          const SizedBox(height: 8),
          Kutu(
            padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ad,
                    decoration: const InputDecoration(
                      labelText: 'Deneme adı',
                      hintText: 'Örn. 3D Yayınları 5',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                ),
                TextButton.icon(
                  icon: const Icon(Symbols.calendar_today),
                  label: Text(tarihYaz(_gun, yil: false)),
                  onPressed: () async {
                    final t = await showDatePicker(
                      context: context,
                      initialDate: DateTime.parse(_gun),
                      firstDate: DateTime(2024),
                      lastDate: DateTime.parse(ref.read(bugunProvider)),
                    );
                    if (t != null) {
                      setState(
                        () => _gun =
                            '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}',
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          if (genel) ..._genelAlani() else ..._bransAlani(),
        ],
      ),
    );
  }

  Widget _dersSatiri(String ders, int soru) {
    final k = _kutu(ders);
    final d = _deger(ders, 0), y = _deger(ders, 1), b = _deger(ders, 2);
    final asti = d + y + b > soru;
    Widget kutu(int i, String ipucu) => SizedBox(
      width: 52,
      child: TextField(
        controller: k[i],
        keyboardType: TextInputType.number,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(2),
        ],
        textAlign: TextAlign.center,
        decoration: InputDecoration(
          hintText: ipucu,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (_) => setState(() {}),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ders, style: context.yazi.bodyLarge),
                Text(
                  asti
                      ? 'En fazla $soru soru'
                      : '$soru soru · ${ondalikYaz(netHesapla(d, y))} net',
                  style: context.yazi.bodySmall?.copyWith(
                    color: asti
                        ? context.renk.error
                        : context.renk.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          kutu(0, 'D'),
          const SizedBox(width: 6),
          kutu(1, 'Y'),
          const SizedBox(width: 6),
          kutu(2, 'B'),
        ],
      ),
    );
  }

  List<Widget> _genelAlani() => [
    for (final b in denemeBolumleri(_alan)) ...[
      Baslik(b.ad, sag: Text('${b.soru} soru', style: context.yazi.bodySmall)),
      Kutu(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Column(
          children: [for (final d in b.dersler) _dersSatiri(d.ders, d.soru)],
        ),
      ),
    ],
    Baslik(
      'Çözüm sırası ve süreler',
      sag: Switch(
        value: _siraKaydet,
        onChanged: (v) => setState(() => _siraKaydet = v),
      ),
    ),
    if (!_siraKaydet)
      Text(
        'Kapalı: bu deneme kombinasyon karşılaştırmasına girmez.',
        style: context.yazi.bodySmall?.copyWith(
          color: context.renk.onSurfaceVariant,
        ),
      )
    else ...[
      Text(
        'Bölümleri çözdüğün sıraya göre sürükle. Her bölüme ayırdığın süreyi gir.',
        style: context.yazi.bodySmall?.copyWith(
          color: context.renk.onSurfaceVariant,
        ),
      ),
      const SizedBox(height: 8),
      Kutu(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: ReorderableListView(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          buildDefaultDragHandles: false,
          onReorderItem: (eski, yeni) => setState(() {
            final e = _sira.removeAt(eski);
            _sira.insert(yeni, e);
          }),
          children: [
            for (final (i, b) in _sira.indexed)
              ListTile(
                key: ValueKey(b),
                contentPadding: const EdgeInsets.only(left: 4, right: 8),
                leading: ReorderableDragStartListener(
                  index: i,
                  child: const SizedBox(
                    width: 44,
                    height: 44,
                    child: Icon(Symbols.drag_indicator),
                  ),
                ),
                title: Text('${i + 1}. $b'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: '$b süresini azalt',
                      onPressed: (_sureler[b] ?? 0) >= 5
                          ? () => setState(() => _sureler[b] = _sureler[b]! - 5)
                          : null,
                      icon: const Icon(Symbols.remove),
                    ),
                    SizedBox(
                      width: 56,
                      child: Text(
                        '${_sureler[b] ?? 0} dk',
                        textAlign: TextAlign.center,
                      ),
                    ),
                    IconButton(
                      tooltip: '$b süresini artır',
                      onPressed: () =>
                          setState(() => _sureler[b] = (_sureler[b] ?? 0) + 5),
                      icon: const Icon(Symbols.add),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ],
  ];

  List<Widget> _bransAlani() {
    final dersler = bransDersleri(_alan);
    final kayitli = (ref.watch(denemelerProvider).value ?? const <Deneme>[])
        .map((d) => d.strateji)
        .whereType<String>()
        .where((s) => !hazirStratejiler.contains(s))
        .toSet();
    return [
      const Baslik('Ders'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final d in dersler)
            ChoiceChip(
              label: Text(d),
              selected: _ders == d,
              onSelected: (_) => setState(() => _ders = d),
            ),
        ],
      ),
      if (_ders != null) ...[
        const SizedBox(height: 8),
        Kutu(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: _dersSatiri(_ders!, dersSoruSayisi(_alan, _ders!)),
        ),
      ],
      Kutu(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: SayiGirici(
          etiket: 'Süre',
          birim: 'dk',
          deger: _toplamSure,
          adim: 5,
          enCok: 300,
          degisti: (v) => setState(() => _toplamSure = v),
        ),
      ),
      const Baslik('Çözüş stratejisi'),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final s in [...hazirStratejiler, ...kayitli])
            ChoiceChip(
              label: Text(s),
              selected: _strateji.text == s,
              onSelected: (v) => setState(() => _strateji.text = v ? s : ''),
            ),
        ],
      ),
      const SizedBox(height: 8),
      TextField(
        controller: _strateji,
        decoration: const InputDecoration(
          labelText: 'Kendi stratejin',
          hintText: 'Örn. önce grafik soruları',
        ),
        onChanged: (_) => setState(() {}),
      ),
    ];
  }
}
