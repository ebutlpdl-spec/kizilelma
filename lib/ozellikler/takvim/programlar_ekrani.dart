import 'dart:convert';

import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import '../soru_kaydi/soru_islemleri.dart';
import 'gorev_islemleri.dart';

final sablonlarProvider = StreamProvider<List<Sablon>>((ref) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(
    db.sablonlar,
  )..where((t) => t.silindi.equals(false))).watch();
});

final aylikHedefProvider = StreamProvider.family<AylikHedef?, String>((
  ref,
  ay,
) {
  final db = ref.watch(veritabaniProvider);
  return (db.select(db.aylikHedefler)
        ..where((t) => t.ay.equals(ay) & t.silindi.equals(false))
        ..limit(1))
      .watchSingleOrNull();
});

/// Programlarım: günlük şablon, haftalık program, aylık hedef.
class ProgramlarEkrani extends ConsumerWidget {
  const ProgramlarEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sablonlar = ref.watch(sablonlarProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text('Programlarım')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _sablonDuzenle(context, ref, null),
        icon: const Icon(Symbols.add),
        label: const Text('Program ekle'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
        children: [
          const _AylikHedefKarti(),
          const Baslik('Şablonlar'),
          if (sablonlar != null && sablonlar.isEmpty)
            const Kutu(
              child: BosDurum(
                ikon: Symbols.event_repeat,
                baslik: 'Henüz program yok',
                aciklama: 'Günlük şablon (ör. hafta içi her gün 5 görev) ya da haftalık program oluştur, sonra seçtiğin günlere uygula.',
              ),
            ),
          for (final s in sablonlar ?? const <Sablon>[])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Kutu(
                padding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.ad, style: context.yazi.titleMedium),
                          Text(
                            _ozet(s),
                            style: context.yazi.bodySmall?.copyWith(
                              color: context.renk.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Düzenle',
                      onPressed: () => _sablonDuzenle(context, ref, s),
                      icon: const Icon(Symbols.edit),
                    ),
                    FilledButton.tonal(
                      onPressed: () => _uygula(context, ref, s),
                      child: const Text('Uygula'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _ozet(Sablon s) {
    final n = (jsonDecode(s.gorevler) as List).length;
    if (s.tur == 'haftalik') return 'Haftalık program · $n görev';
    final gunler = s.gunler
        .split(',')
        .where((e) => e.isNotEmpty)
        .map((e) => kisaGunler[int.parse(e) - 1])
        .join(', ');
    return 'Günlük şablon · $n görev · $gunler';
  }

  Future<void> _uygula(BuildContext context, WidgetRef ref, Sablon s) async {
    final bugun = ref.read(bugunProvider);
    final t = gunTarihi(bugun);
    final aralik = await showDateRangePicker(
      context: context,
      firstDate: DateTime(t.year, t.month, t.day),
      lastDate: DateTime(t.year + 1, t.month, t.day),
      initialDateRange: DateTimeRange(
        start: DateTime(t.year, t.month, t.day),
        end: DateTime(
          t.year,
          t.month,
          t.day,
        ).add(Duration(days: 7 - t.weekday)),
      ),
      helpText: 'Hangi günlere uygulansın?',
    );
    if (aralik == null) return;
    String g(DateTime d) =>
        '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final n = await ref
        .read(veritabaniProvider)
        .sablonuUygula(s, g(aralik.start), g(aralik.end));
    if (context.mounted) bilgiVer(context, '$n görev takvime eklendi.');
  }

  Future<void> _sablonDuzenle(BuildContext context, WidgetRef ref, Sablon? s) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _SablonFormu(sablon: s),
      );
}

class _SablonFormu extends ConsumerStatefulWidget {
  const _SablonFormu({this.sablon});
  final Sablon? sablon;

  @override
  ConsumerState<_SablonFormu> createState() => _SablonFormuState();
}

class _SablonFormuState extends ConsumerState<_SablonFormu>
    with TekSefer<_SablonFormu> {
  late final _ad = TextEditingController(text: widget.sablon?.ad ?? '');
  late String _tur = widget.sablon?.tur ?? 'gunluk';
  late final Set<int> _gunler = widget.sablon == null
      ? {1, 2, 3, 4, 5}
      : widget.sablon!.gunler
            .split(',')
            .where((e) => e.isNotEmpty)
            .map(int.parse)
            .toSet();
  late List<Map<String, dynamic>> _gorevler = widget.sablon == null
      ? []
      : (jsonDecode(widget.sablon!.gorevler) as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

  @override
  void dispose() {
    _ad.dispose();
    super.dispose();
  }

  Future<void> _gorevEkle([int? index]) async {
    final eski = index == null ? null : _gorevler[index];
    final baslik = TextEditingController(
      text: eski?['baslik'] as String? ?? '',
    );
    String? ders = eski?['ders'] as String?;
    int? saat = eski?['saatDk'] as int?;
    int sure = (eski?['sureDk'] as int?) ?? 0;
    int gun = (eski?['gun'] as int?) ?? 1;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, ss) => AlertDialog(
          title: Text(index == null ? 'Göreve ekle' : 'Görevi düzenle'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: baslik,
                  decoration: const InputDecoration(labelText: 'Başlık'),
                ),
                SecimSatiri(
                  etiket: 'Ders',
                  deger: ders,
                  onTap: () async {
                    final d = await listedenSec(
                      c,
                      baslik: 'Ders',
                      secenekler: ['Ders yok', ...tumDersler()],
                      secili: ders,
                    );
                    if (d != null) ss(() => ders = d == 'Ders yok' ? null : d);
                  },
                ),
                if (_tur == 'haftalik')
                  DropdownButtonFormField<int>(
                    initialValue: gun,
                    decoration: const InputDecoration(labelText: 'Gün'),
                    items: [
                      for (var i = 1; i <= 7; i++)
                        DropdownMenuItem(value: i, child: Text(gunler[i - 1])),
                    ],
                    onChanged: (v) => ss(() => gun = v ?? 1),
                  ),
                SecimSatiri(
                  etiket: 'Saat (isteğe bağlı)',
                  deger: saat == null ? null : dakikaSaatYaz(saat!),
                  onTap: () async {
                    final s = await showTimePicker(
                      context: c,
                      initialTime: const TimeOfDay(hour: 17, minute: 0),
                    );
                    if (s != null) ss(() => saat = s.hour * 60 + s.minute);
                  },
                ),
                SayiGirici(
                  etiket: 'Süre',
                  birim: 'dk',
                  deger: sure,
                  adim: 5,
                  enCok: 600,
                  degisti: (v) => ss(() => sure = v),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Tamam'),
            ),
          ],
        ),
      ),
    );
    if (ok != true || baslik.text.trim().isEmpty) return;
    final yeni = {
      'baslik': baslik.text.trim(),
      'ders': ders,
      'saatDk': saat,
      'sureDk': sure == 0 ? null : sure,
      if (_tur == 'haftalik') 'gun': gun,
    };
    setState(() {
      if (index == null) {
        _gorevler = [..._gorevler, yeni];
      } else {
        _gorevler[index] = yeni;
      }
    });
  }

  Future<void> _kaydet() async {
    if (_ad.text.trim().isEmpty || _gorevler.isEmpty) {
      bilgiVer(context, 'Program adı yaz ve en az bir görev ekle.');
      return;
    }
    final db = ref.read(veritabaniProvider);
    await db
        .into(db.sablonlar)
        .insertOnConflictUpdate(
          SablonlarCompanion(
            id: Value(widget.sablon?.id ?? yeniId()),
            guncellendi: Value(simdi()),
            kirli: const Value(true),
            ad: Value(_ad.text.trim()),
            tur: Value(_tur),
            gunler: Value((_gunler.toList()..sort()).join(',')),
            gorevler: Value(jsonEncode(_gorevler)),
          ),
        );
    if (mounted) kapat(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.sablon == null ? 'Yeni program' : 'Programı düzenle',
              style: context.yazi.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _ad,
              decoration: const InputDecoration(
                labelText: 'Program adı',
                hintText: 'Örn. Hafta içi',
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'gunluk', label: Text('Günlük şablon')),
                ButtonSegment(
                  value: 'haftalik',
                  label: Text('Haftalık program'),
                ),
              ],
              selected: {_tur},
              onSelectionChanged: (s) => setState(() => _tur = s.first),
            ),
            if (_tur == 'gunluk') ...[
              const SizedBox(height: 12),
              Text('Hangi günler?', style: context.yazi.labelMedium),
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                children: [
                  for (var i = 1; i <= 7; i++)
                    FilterChip(
                      label: Text(kisaGunler[i - 1]),
                      selected: _gunler.contains(i),
                      onSelected: (v) => setState(
                        () => v ? _gunler.add(i) : _gunler.remove(i),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            Text('Görevler', style: context.yazi.labelMedium),
            for (final (i, g) in _gorevler.indexed)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(g['baslik'] as String),
                subtitle: Text(
                  [
                    if (g['gun'] != null) gunler[(g['gun'] as int) - 1],
                    if (g['saatDk'] != null) dakikaSaatYaz(g['saatDk'] as int),
                    if (g['ders'] != null) g['ders'] as String,
                    if (g['sureDk'] != null) sureYaz(g['sureDk'] as int),
                  ].join(' · '),
                ),
                onTap: () => _gorevEkle(i),
                trailing: IconButton(
                  tooltip: 'Kaldır',
                  icon: const Icon(Symbols.close),
                  onPressed: () =>
                      setState(() => _gorevler = [..._gorevler]..removeAt(i)),
                ),
              ),
            TextButton.icon(
              onPressed: _gorevEkle,
              icon: const Icon(Symbols.add),
              label: const Text('Görev ekle'),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => tekSefer(_kaydet),
              child: const Text('Kaydet'),
            ),
            if (widget.sablon != null)
              TextButton.icon(
                icon: const Icon(Symbols.delete),
                label: const Text('Programı sil'),
                onPressed: () async {
                  final db = ref.read(veritabaniProvider);
                  await (db.update(
                    db.sablonlar,
                  )..where((t) => t.id.equals(widget.sablon!.id))).write(
                    SablonlarCompanion(
                      silindi: const Value(true),
                      guncellendi: Value(simdi()),
                      kirli: const Value(true),
                    ),
                  );
                  if (context.mounted) kapat(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}

/// Aylık hedef: odak saati ve soru sayısı, bu ayki ilerlemeyle.
class _AylikHedefKarti extends ConsumerWidget {
  const _AylikHedefKarti();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bugun = ref.watch(bugunProvider);
    final ay = ayAnahtari(bugun);
    final hedef = ref.watch(aylikHedefProvider(ay)).value;
    final sureler = ref.watch(gunlukSurelerProvider).value ?? const {};
    final sorular = ref.watch(tumSorularProvider).value ?? const [];
    final odakDk = sureler.entries
        .where((e) => e.key.startsWith(ay))
        .fold<int>(0, (a, e) => a + e.value.toplamDk);
    final soru = sorular
        .where((s) => s.gun.startsWith(ay))
        .fold<int>(0, (a, s) => a + s.dogru + s.yanlis + s.bos);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Baslik(
          'Aylık hedef · ${ayYaz(ay)}',
          sag: TextButton(
            onPressed: () => _duzenle(context, ref, ay, hedef),
            child: Text(hedef == null ? 'Belirle' : 'Değiştir'),
          ),
        ),
        Kutu(
          child: hedef == null
              ? Text(
                  'Bu ay için hedef yok. Odak saati ve soru sayısı hedefi belirleyebilirsin.',
                  style: context.yazi.bodyMedium?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                )
              : Column(
                  children: [
                    _Ilerleme(
                      ad: 'Odak',
                      deger: '${sureYaz(odakDk)} / ${hedef.odakSaat}s',
                      oran: hedef.odakSaat == 0
                          ? 0
                          : odakDk / (hedef.odakSaat * 60),
                    ),
                    const SizedBox(height: 12),
                    _Ilerleme(
                      ad: 'Soru',
                      deger: '$soru / ${hedef.soruSayisi}',
                      oran: hedef.soruSayisi == 0 ? 0 : soru / hedef.soruSayisi,
                    ),
                  ],
                ),
        ),
      ],
    );
  }

  Future<void> _duzenle(
    BuildContext context,
    WidgetRef ref,
    String ay,
    AylikHedef? h,
  ) async {
    var saat = h?.odakSaat ?? 60;
    var soru = h?.soruSayisi ?? 1000;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, ss) => AlertDialog(
          title: Text('${ayYaz(ay)} hedefi'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SayiGirici(
                etiket: 'Odak',
                birim: 's',
                deger: saat,
                adim: 5,
                enCok: 500,
                degisti: (v) => ss(() => saat = v),
              ),
              SayiGirici(
                etiket: 'Soru',
                deger: soru,
                adim: 100,
                enCok: 20000,
                degisti: (v) => ss(() => soru = v),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Vazgeç'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final db = ref.read(veritabaniProvider);
    await db
        .into(db.aylikHedefler)
        .insertOnConflictUpdate(
          AylikHedeflerCompanion(
            id: Value(h?.id ?? 'hedef-$ay'),
            guncellendi: Value(simdi()),
            kirli: const Value(true),
            ay: Value(ay),
            odakSaat: Value(saat),
            soruSayisi: Value(soru),
          ),
        );
  }
}

class _Ilerleme extends StatelessWidget {
  const _Ilerleme({required this.ad, required this.deger, required this.oran});
  final String ad;
  final String deger;
  final double oran;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Text(ad, style: context.yazi.titleSmall),
          const Spacer(),
          Text(deger, style: context.yazi.bodyMedium),
        ],
      ),
      const SizedBox(height: 6),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: oran.clamp(0, 1).toDouble(),
          minHeight: 10,
        ),
      ),
    ],
  );
}
