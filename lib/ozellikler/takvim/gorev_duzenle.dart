import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import '../ortak/secici.dart';
import 'gorev_islemleri.dart';
import 'takvim_modeli.dart';

/// Formun başlangıç değerleri (hızlı ekleme panelinden "Diğer seçenekler").
class GorevTaslagi {
  const GorevTaslagi({
    this.baslik = '',
    this.saatDk,
    this.sureDk,
    this.ders,
    this.renk,
    this.hatirlatmaDk,
    this.etkinlik = false,
  });
  final String baslik;
  final int? saatDk;
  final int? sureDk;
  final String? ders;
  final int? renk;
  final int? hatirlatmaDk;

  /// İşaretlenmeyen etkinlik (uyku, okul gibi).
  final bool etkinlik;
}

/// Görev ekleme / düzenleme sayfası (alttan açılır).
/// [kopya] verilirse görevin bir kopyası yeni görev olarak açılır.
Future<void> gorevDuzenle(
  BuildContext context, {
  Gorev? gorev,
  required String gun,
  GorevTaslagi? taslak,
  bool kopya = false,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) =>
      _GorevFormu(gorev: gorev, gun: gun, taslak: taslak, kopya: kopya),
);

/// Tekrarlayan görevde değişikliğin hangi görevlere uygulanacağını sorar.
Future<Kapsam?> kapsamSor(
  BuildContext context, {
  required String baslik,
  bool sadeceBuVar = true,
}) => showDialog<Kapsam>(
  context: context,
  builder: (c) {
    Widget secenek(Kapsam k, String yazi) =>
        ListTile(title: Text(yazi), onTap: () => Navigator.pop(c, k));
    return AlertDialog(
      title: Text(baslik),
      contentPadding: const EdgeInsets.only(top: 12, bottom: 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (sadeceBuVar) secenek(Kapsam.sadeceBu, 'Sadece bu görev'),
          secenek(Kapsam.buVeSonrakiler, 'Bu ve sonraki görevler'),
          secenek(Kapsam.tumu, 'Tüm görevler'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Vazgeç'),
        ),
      ],
    );
  },
);

/// Yeni görevin varsayılan saati: bugünse bir sonraki tam saat, değilse 17:00.
int varsayilanSaat(String gun, String bugun) {
  if (gun != bugun) return 17 * 60;
  final dk = gununDakikasi(DateTime.now());
  return ((dk ~/ 60) + 1).clamp(0, 23) * 60;
}

class _GorevFormu extends ConsumerStatefulWidget {
  const _GorevFormu({
    this.gorev,
    required this.gun,
    this.taslak,
    this.kopya = false,
  });
  final Gorev? gorev;
  final String gun;
  final GorevTaslagi? taslak;
  final bool kopya;

  @override
  ConsumerState<_GorevFormu> createState() => _GorevFormuState();
}

class _GorevFormuState extends ConsumerState<_GorevFormu>
    with TekSefer<_GorevFormu> {
  Gorev? get _eski => widget.kopya ? null : widget.gorev;
  Gorev? get _kaynak => widget.gorev;

  late final _baslik = TextEditingController(
    text: _kaynak?.baslik ?? widget.taslak?.baslik ?? '',
  );
  late final _not = TextEditingController(text: _kaynak?.notMetni ?? '');
  late String _tarih = _kaynak?.tarih ?? widget.gun;
  late String? _ders = _kaynak?.ders ?? widget.taslak?.ders;
  late bool _tumGun = _kaynak != null && _kaynak!.saatDk == null;
  late int _saatDk =
      _kaynak?.saatDk ??
      widget.taslak?.saatDk ??
      varsayilanSaat(widget.gun, ref.read(bugunProvider));
  late int _sureDk =
      _kaynak?.sureDk ?? widget.taslak?.sureDk ?? (_tumGun ? 0 : 60);
  late bool _hatirlatici =
      _kaynak?.hatirlatici ?? (widget.taslak?.hatirlatmaDk != null);
  late int _hatirlatmaDk =
      _kaynak?.hatirlatmaDk ?? widget.taslak?.hatirlatmaDk ?? 10;
  late bool _alarm = _kaynak?.alarm ?? false;
  late bool _etkinlik = _kaynak?.etkinlik ?? widget.taslak?.etkinlik ?? false;
  late int? _renk = _kaynak?.renk ?? widget.taslak?.renk;
  late TekrarKurali? _kural = TekrarKurali.coz(_kaynak?.tekrar);
  late String? _bitis = _kaynak?.tekrarBitis;

  @override
  void dispose() {
    _baslik.dispose();
    _not.dispose();
    super.dispose();
  }

  /// Bitiş (dakika). 1440'tan büyükse ertesi gün.
  int get _bitisDk => _saatDk + (_sureDk <= 0 ? 60 : _sureDk).clamp(1, 1440);

  Future<int?> _saatSec(int dk) async {
    final s = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: (dk ~/ 60) % 24, minute: dk % 60),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: w!,
      ),
    );
    return s == null ? null : s.hour * 60 + s.minute;
  }

  Future<String?> _tarihSec(String gun, {String? enGec}) async {
    final t = gunTarihi(gun);
    final g = enGec == null ? null : gunTarihi(enGec);
    final s = await showDatePicker(
      context: context,
      initialDate: DateTime(t.year, t.month, t.day),
      firstDate: DateTime(2025),
      lastDate: g == null ? DateTime(2030) : DateTime(g.year, g.month, g.day),
    );
    if (s == null) return null;
    return '${s.year}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}';
  }

  Future<void> _kaydet() async {
    final baslik = _baslik.text.trim();
    if (baslik.isEmpty) {
      bilgiVer(context, 'Görev başlığı yaz.');
      return;
    }
    final eski = _eski;
    final kuralDegisti = eski?.seriId != null && _kural?.metin != eski!.tekrar;
    var kapsam = Kapsam.sadeceBu;
    if (eski?.seriId != null) {
      final k = await kapsamSor(
        context,
        baslik: 'Tekrarlanan görevi kaydet',
        sadeceBuVar: !kuralDegisti,
      );
      if (k == null) return;
      kapsam = k;
    }
    final saatli = !_tumGun;
    final yeni = GorevlerCompanion(
      id: Value(eski?.id ?? yeniId()),
      guncellendi: Value(simdi()),
      baslik: Value(baslik),
      ders: Value(_ders),
      tarih: Value(_tarih),
      saatDk: Value(saatli ? _saatDk : null),
      sureDk: Value(_sureDk <= 0 ? null : _sureDk),
      hatirlatici: Value(saatli && _hatirlatici),
      hatirlatmaDk: Value(saatli && _hatirlatici ? _hatirlatmaDk : null),
      alarm: Value(saatli && _alarm),
      yapildi: Value(!_etkinlik && (eski?.yapildi ?? false)),
      etkinlik: Value(_etkinlik),
      ilkTarih: Value(eski?.ilkTarih),
      sablonId: Value(eski?.sablonId),
      renk: Value(_renk),
      notMetni: Value(_not.text.trim().isEmpty ? null : _not.text.trim()),
    );
    final db = ref.read(veritabaniProvider);
    await db.gorevVeSeriKaydet(
      eski: eski,
      yeni: yeni,
      kural: _kural,
      bitis: _kural == null ? null : (_bitis ?? varsayilanBitis(_tarih)),
      kapsam: kapsam,
    );
    // Pencere izin sorusunu beklemeden kapanır.
    if (mounted) kapat(context);
    if (saatli && (_hatirlatici || _alarm)) {
      await BildirimServisi.ornek.izinIste(kesinAlarm: true);
    }
  }

  Future<void> _sil() async {
    final g = widget.gorev!;
    final db = ref.read(veritabaniProvider);
    if (g.seriId != null) {
      final k = await kapsamSor(context, baslik: 'Tekrarlanan görevi sil');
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
    if (mounted) kapat(context);
  }

  Future<void> _tekrarSec() async {
    final hg = haftaGunu(_tarih);
    final secenekler = <(String, TekrarKurali?)>[
      ('Tekrarlanmıyor', null),
      ('Her gün', const TekrarKurali.hergun()),
      ('Hafta içi her gün (Pzt–Cum)', const TekrarKurali.haftaici()),
      (TekrarKurali.haftalik({hg}).yazi(_tarih), TekrarKurali.haftalik({hg})),
      (const TekrarKurali.aylik().yazi(_tarih), const TekrarKurali.aylik()),
    ];
    final secim = await showModalBottomSheet<Object>(
      context: context,
      useSafeArea: true,
      builder: (c) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (yazi, k) in secenekler)
              ListTile(
                title: Text(yazi),
                trailing: k?.metin == _kural?.metin
                    ? const Icon(Symbols.check)
                    : null,
                onTap: () => Navigator.pop(c, k ?? 'yok'),
              ),
            ListTile(
              title: const Text('Özel…'),
              leading: const Icon(Symbols.tune),
              onTap: () => Navigator.pop(c, 'ozel'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (!mounted || secim == null) return;
    if (secim == 'yok') {
      setState(() => _kural = null);
    } else if (secim == 'ozel') {
      final k = await showDialog<TekrarKurali>(
        context: context,
        builder: (_) =>
            _OzelTekrar(baslangic: _kural ?? TekrarKurali.haftalik({hg})),
      );
      if (k != null) setState(() => _kural = k);
    } else if (secim is TekrarKurali) {
      setState(() => _kural = secim);
    }
  }

  Future<void> _hatirlatmaSec() async {
    final secim = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (c) => SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('Hatırlatma yok'),
              trailing: !_hatirlatici ? const Icon(Symbols.check) : null,
              onTap: () => Navigator.pop(c, -1),
            ),
            for (final dk in hatirlatmaSecenekleri)
              ListTile(
                title: Text(hatirlatmaYaz(dk)),
                trailing: _hatirlatici && dk == _hatirlatmaDk
                    ? const Icon(Symbols.check)
                    : null,
                onTap: () => Navigator.pop(c, dk),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (secim == null) return;
    setState(() {
      _hatirlatici = secim >= 0;
      if (secim >= 0) _hatirlatmaDk = secim;
    });
  }

  Future<void> _renkSec() async {
    final secim = await renkSecici(context, secili: _renk, ders: _ders);
    if (secim == null) return;
    setState(() => _renk = secim < 0 ? null : secim);
  }

  @override
  Widget build(BuildContext context) {
    final alt = MediaQuery.viewInsetsOf(context).bottom;
    final yeni = _eski == null;
    final renk = gorevRengi(renk: _renk, ders: _ders);
    return Padding(
      padding: EdgeInsets.only(bottom: alt),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              yeni ? 'Yeni görev' : 'Görevi düzenle',
              style: context.yazi.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baslik,
              autofocus: yeni && _baslik.text.isEmpty,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Başlık',
                hintText: 'Örn. 40 paragraf sorusu',
              ),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              secondary: const Icon(Symbols.schedule),
              title: const Text('Tüm gün (saatsiz)'),
              value: _tumGun,
              onChanged: (v) => setState(() {
                _tumGun = v;
                if (!v && _sureDk <= 0) _sureDk = 60;
              }),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              secondary: const Icon(Symbols.event_available),
              title: const Text('İşaretleme yok'),
              subtitle: const Text(
                'Uyku, okul gibi. Onay kutusu olmaz, üstü çizilmez, '
                'ertesi güne aktarılmaz.',
              ),
              value: _etkinlik,
              onChanged: (v) => setState(() => _etkinlik = v),
            ),
            SecimSatiri(
              etiket: 'Tarih',
              deger: tarihYaz(_tarih, gunAdi: true),
              ikon: Symbols.calendar_month,
              onTap: () async {
                final t = await _tarihSec(_tarih);
                if (t != null) setState(() => _tarih = t);
              },
            ),
            if (!_tumGun)
              Row(
                children: [
                  Expanded(
                    child: SecimSatiri(
                      etiket: 'Başlangıç',
                      deger: dakikaSaatYaz(_saatDk),
                      ikon: Symbols.line_start,
                      onTap: () async {
                        final s = await _saatSec(_saatDk);
                        // Süre korunur, bitiş de kayar.
                        if (s != null) setState(() => _saatDk = s);
                      },
                    ),
                  ),
                  Expanded(
                    child: SecimSatiri(
                      etiket: 'Bitiş',
                      deger: _bitisDk > 1440
                          ? '${dakikaSaatYaz(_bitisDk)} (ertesi gün)'
                          : dakikaSaatYaz(_bitisDk),
                      ikon: Symbols.line_end,
                      onTap: () async {
                        final s = await _saatSec(_bitisDk % 1440);
                        if (s == null || !context.mounted) return;
                        if (s == _saatDk) {
                          bilgiVer(context, 'Bitiş, başlangıçla aynı olamaz.');
                          return;
                        }
                        // Başlangıçtan önceki saat ertesi gün demektir
                        // (23:00 – 07:00 gibi; Google Takvim de böyle).
                        final son = s > _saatDk ? s : s + 1440;
                        setState(() => _sureDk = son - _saatDk);
                      },
                    ),
                  ),
                ],
              )
            else
              SayiGirici(
                etiket: 'Planlanan süre',
                birim: 'dk',
                deger: _sureDk,
                adim: 5,
                enCok: 600,
                degisti: (v) => setState(() => _sureDk = v),
              ),
            SecimSatiri(
              etiket: 'Tekrar',
              deger: _kural?.yazi(_tarih) ?? 'Tekrarlanmıyor',
              ikon: Symbols.repeat,
              onTap: _tekrarSec,
            ),
            if (_kural != null)
              SecimSatiri(
                etiket: 'Tekrar bitişi',
                deger: tarihYaz(_bitis ?? varsayilanBitis(_tarih)),
                ikon: Symbols.event_busy,
                onTap: () async {
                  final t = await _tarihSec(
                    _bitis ?? varsayilanBitis(_tarih),
                    enGec: enGecBitis(_tarih),
                  );
                  if (t == null || !context.mounted) return;
                  if (t.compareTo(_tarih) < 0) {
                    bilgiVer(context, 'Bitiş, görevin tarihinden önce olamaz.');
                    return;
                  }
                  setState(() => _bitis = t);
                },
              ),
            SecimSatiri(
              etiket: 'Hatırlatma',
              deger: _tumGun
                  ? 'Saat seçince açılır'
                  : (_hatirlatici ? hatirlatmaYaz(_hatirlatmaDk) : 'Yok'),
              ikon: Symbols.notifications,
              onTap: _tumGun ? () {} : _hatirlatmaSec,
            ),
            if (kIsWeb && _hatirlatici && !_tumGun)
              Padding(
                padding: const EdgeInsets.only(left: 56, bottom: 4),
                child: Text(
                  'Web\'de sadece sayfa açıkken çalışır.',
                  style: context.yazi.bodySmall,
                ),
              ),
            if (!kIsWeb && !_tumGun)
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                secondary: const Icon(Symbols.alarm),
                title: const Text('Alarm'),
                subtitle: const Text('Kapatılana kadar çalar.'),
                value: _alarm,
                onChanged: (v) => setState(() => _alarm = v),
              ),
            SecimSatiri(
              etiket: 'Ders',
              deger: _ders,
              ikon: Symbols.school,
              onTap: () async {
                final d = await listedenSec(
                  context,
                  baslik: 'Ders',
                  secenekler: ['Ders yok', ...tumDersler()],
                  secili: _ders,
                );
                if (d != null) {
                  setState(() => _ders = d == 'Ders yok' ? null : d);
                }
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              leading: RenkNoktasi(renk),
              title: Text(
                'Renk',
                style: context.yazi.labelMedium?.copyWith(
                  color: context.renk.onSurfaceVariant,
                ),
              ),
              subtitle: Text(
                _renk == null
                    ? (dersRengiVar(_ders) ? 'Ders rengi' : 'Varsayılan')
                    : gorevRenkleri[_renk!].$1,
              ),
              trailing: const Icon(Symbols.chevron_right),
              onTap: _renkSec,
            ),
            const SizedBox(height: 4),
            TextField(
              controller: _not,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Not (isteğe bağlı)',
                prefixIcon: Icon(Symbols.notes),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => tekSefer(_kaydet),
              child: const Text('Kaydet'),
            ),
            if (!yeni) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Symbols.delete),
                label: const Text('Görevi sil'),
                onPressed: () => tekSefer(_sil),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Renk seçimi: -1 ders rengi (varsayılan), 0.. gorevRenkleri sırası.
Future<int?> renkSecici(BuildContext context, {int? secili, String? ders}) {
  Widget renkler(BuildContext c, List<int> sira) => Wrap(
    spacing: 4,
    runSpacing: 4,
    children: [
      for (final i in sira)
        Tooltip(
          message: gorevRenkleri[i].$1,
          child: Semantics(
            button: true,
            label: gorevRenkleri[i].$1,
            selected: secili == i,
            child: InkResponse(
              radius: 26,
              onTap: () => Navigator.pop(c, i),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: RenkNoktasi(
                    gorevRenkleri[i].$2,
                    boyut: 32,
                    secili: secili == i,
                  ),
                ),
              ),
            ),
          ),
        ),
    ],
  );

  Widget dersRengi(BuildContext c, int i) => Semantics(
    button: true,
    selected: secili == i,
    child: InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () => Navigator.pop(c, i),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            RenkNoktasi(gorevRenkleri[i].$2, boyut: 28, secili: secili == i),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                gorevRenkleri[i].$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  return showModalBottomSheet<int>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    builder: (c) => SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Renk', style: c.yazi.titleLarge),
          const SizedBox(height: 8),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: RenkNoktasi(gorevRengi(ders: ders)),
            title: Text(
              dersRengiVar(ders) ? 'Ders rengi ($ders)' : 'Varsayılan',
            ),
            trailing: secili == null ? const Icon(Symbols.check) : null,
            onTap: () => Navigator.pop(c, -1),
          ),
          const SizedBox(height: 8),
          Text(
            'Ders renkleri',
            style: c.yazi.labelLarge?.copyWith(color: c.renk.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          LayoutBuilder(
            builder: (_, k) {
              final sutun = k.maxWidth >= 420 ? 3 : 2;
              final w = (k.maxWidth - (sutun - 1) * 8) / sutun;
              return Wrap(
                spacing: 8,
                children: [
                  for (final i in dersRenkleri)
                    SizedBox(width: w, child: dersRengi(c, i)),
                ],
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            'Diğer renkler',
            style: c.yazi.labelLarge?.copyWith(color: c.renk.onSurfaceVariant),
          ),
          const SizedBox(height: 4),
          renkler(c, digerRenkler),
        ],
      ),
    ),
  );
}

/// Özel tekrar: aralık ve haftanın günleri.
class _OzelTekrar extends StatefulWidget {
  const _OzelTekrar({required this.baslangic});
  final TekrarKurali baslangic;

  @override
  State<_OzelTekrar> createState() => _OzelTekrarState();
}

class _OzelTekrarState extends State<_OzelTekrar> {
  late bool _haftalik = widget.baslangic.tur != 'gun';
  late int _aralik = widget.baslangic.aralik;
  late Set<int> _gunler = widget.baslangic.tur == 'haftaici'
      ? {1, 2, 3, 4, 5}
      : widget.baslangic.gunler.isEmpty
      ? {1}
      : {...widget.baslangic.gunler};

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Özel tekrar'),
    content: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Gün')),
            ButtonSegment(value: true, label: Text('Hafta')),
          ],
          selected: {_haftalik},
          onSelectionChanged: (s) => setState(() {
            _haftalik = s.first;
            _aralik = _aralik.clamp(1, _haftalik ? 4 : 30);
          }),
        ),
        const SizedBox(height: 12),
        SayiGirici(
          etiket: _haftalik ? 'Kaç haftada bir' : 'Kaç günde bir',
          deger: _aralik,
          enAz: 1,
          enCok: _haftalik ? 4 : 30,
          degisti: (v) => setState(() => _aralik = v),
        ),
        if (_haftalik) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (var g = 1; g <= 7; g++)
                FilterChip(
                  label: Text(kisaGunler[g - 1]),
                  selected: _gunler.contains(g),
                  showCheckmark: false,
                  onSelected: (v) => setState(() {
                    final y = {..._gunler};
                    v ? y.add(g) : y.remove(g);
                    if (y.isNotEmpty) _gunler = y;
                  }),
                ),
            ],
          ),
        ],
      ],
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(
        onPressed: () => Navigator.pop(
          context,
          _haftalik
              ? TekrarKurali.haftalik(_gunler, aralik: _aralik)
              : TekrarKurali.hergun(aralik: _aralik),
        ),
        child: const Text('Tamam'),
      ),
    ],
  );
}

/// Yuvarlak renk noktası (seçiliyse içinde onay işareti).
class RenkNoktasi extends StatelessWidget {
  const RenkNoktasi(
    this.renk, {
    super.key,
    this.boyut = 24,
    this.secili = false,
  });
  final Color renk;
  final double boyut;
  final bool secili;

  @override
  Widget build(BuildContext context) => Container(
    width: boyut,
    height: boyut,
    decoration: BoxDecoration(color: renk, shape: BoxShape.circle),
    child: secili
        ? Icon(Symbols.check, color: Colors.white, size: boyut * 0.6)
        : null,
  );
}
