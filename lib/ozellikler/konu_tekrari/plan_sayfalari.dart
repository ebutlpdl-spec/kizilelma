import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/konu_tekrari.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../ortak/bilesenler.dart';
import 'tekrar_islemleri.dart';

/// Gün sayısı girişi: eksi, yazılabilir sayı, artı.
class GunGirici extends StatefulWidget {
  const GunGirici({
    super.key,
    required this.deger,
    required this.degisti,
    this.enAz = 1,
    this.kucuk = false,
  });
  final int deger;
  final ValueChanged<int> degisti;
  final int enAz;

  /// Listede satır sonunda duran küçük hâli.
  final bool kucuk;

  @override
  State<GunGirici> createState() => _GunGiriciState();
}

class _GunGiriciState extends State<GunGirici> {
  late final _metin = TextEditingController(text: '${widget.deger}');
  final _odak = FocusNode();

  @override
  void initState() {
    super.initState();
    _odak.addListener(() {
      if (!_odak.hasFocus) _yaziyiDuzelt();
    });
  }

  @override
  void didUpdateWidget(GunGirici eski) {
    super.didUpdateWidget(eski);
    if (!_odak.hasFocus && _metin.text != '${widget.deger}') {
      _metin.text = '${widget.deger}';
    }
  }

  @override
  void dispose() {
    _metin.dispose();
    _odak.dispose();
    super.dispose();
  }

  void _yaziyiDuzelt() {
    final s = (int.tryParse(_metin.text) ?? widget.deger).clamp(
      widget.enAz,
      tekrarEnCokGun,
    );
    _metin.text = '$s';
    if (s != widget.deger) widget.degisti(s);
  }

  void _ekle(int fark) {
    final s = (widget.deger + fark).clamp(widget.enAz, tekrarEnCokGun);
    _metin.text = '$s';
    widget.degisti(s);
  }

  @override
  Widget build(BuildContext context) {
    final k = widget.kucuk;
    final buton = k
        ? const BoxConstraints.tightFor(width: 40, height: 44)
        : const BoxConstraints.tightFor(width: 48, height: 48);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton.outlined(
          tooltip: 'Gün azalt',
          constraints: buton,
          padding: EdgeInsets.zero,
          onPressed: widget.deger > widget.enAz ? () => _ekle(-1) : null,
          icon: Icon(Symbols.remove, size: k ? 18 : 24),
        ),
        SizedBox(
          width: k ? 48 : 64,
          child: TextField(
            controller: _metin,
            focusNode: _odak,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            style: (k ? context.yazi.titleSmall : context.yazi.titleLarge)
                ?.copyWith(fontFamily: 'SpaceGrotesk'),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              filled: false,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
            ),
            onSubmitted: (_) => _yaziyiDuzelt(),
          ),
        ),
        IconButton.outlined(
          tooltip: 'Gün artır',
          constraints: buton,
          padding: EdgeInsets.zero,
          onPressed: widget.deger < tekrarEnCokGun ? () => _ekle(1) : null,
          icon: Icon(Symbols.add, size: k ? 18 : 24),
        ),
      ],
    );
  }
}

/// Tekrar adımı düzenleme sonucu: yeni adım ya da silme.
typedef AdimSonucu = ({TekrarAdimi? adim, bool sil});

/// Bir tekrarı düzenleme sayfası (gün ve ne yapılacağı).
/// [enAz]: en küçük gün (yapılmış tekrarlardan önceye konamaz).
/// [doluGunler]: başka tekrarların günleri (aynı güne ikinci tekrar olmaz).
/// [calismaGunu] verilirse günün tarihi de yazılır.
Future<AdimSonucu?> adimDuzenle(
  BuildContext context, {
  required String baslik,
  required TekrarAdimi adim,
  required Set<int> doluGunler,
  int enAz = 1,
  bool silinebilir = false,
  String? calismaGunu,
}) => showModalBottomSheet<AdimSonucu>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  showDragHandle: true,
  builder: (_) => _AdimSayfasi(
    baslik: baslik,
    adim: adim,
    doluGunler: doluGunler,
    enAz: enAz,
    silinebilir: silinebilir,
    calismaGunu: calismaGunu,
  ),
);

class _AdimSayfasi extends StatefulWidget {
  const _AdimSayfasi({
    required this.baslik,
    required this.adim,
    required this.doluGunler,
    required this.enAz,
    required this.silinebilir,
    this.calismaGunu,
  });
  final String baslik;
  final TekrarAdimi adim;
  final Set<int> doluGunler;
  final int enAz;
  final bool silinebilir;
  final String? calismaGunu;

  @override
  State<_AdimSayfasi> createState() => _AdimSayfasiState();
}

class _AdimSayfasiState extends State<_AdimSayfasi> {
  late int _gun = widget.adim.gun.clamp(widget.enAz, tekrarEnCokGun);
  late final _is = TextEditingController(text: widget.adim.is_);

  @override
  void dispose() {
    _is.dispose();
    super.dispose();
  }

  void _oneriEkle(String o) {
    final m = _is.text.trim();
    _is.text = m.isEmpty ? o : '$m, ${o[0].toLowerCase()}${o.substring(1)}';
    _is.selection = TextSelection.collapsed(offset: _is.text.length);
  }

  void _kaydet() {
    if (widget.doluGunler.contains(_gun)) {
      bilgiVer(context, '$_gun. günde zaten bir tekrar var.');
      return;
    }
    Navigator.pop(context, (
      adim: TekrarAdimi(_gun, _is.text.trim()),
      sil: false,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.titleSmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.baslik, style: context.yazi.titleLarge),
            const SizedBox(height: 16),
            Text('Konuyu çalıştıktan kaç gün sonra?', style: ikincil),
            const SizedBox(height: 8),
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 4,
              children: [
                GunGirici(
                  deger: _gun,
                  enAz: widget.enAz,
                  degisti: (v) => setState(() => _gun = v),
                ),
                if (widget.calismaGunu != null)
                  Text(
                    tarihYaz(
                      gunEkle(widget.calismaGunu!, _gun),
                      gunAdi: true,
                      yil: false,
                    ),
                    style: context.yazi.bodyMedium?.copyWith(
                      color: context.renk.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            Text('Bu tekrarda ne yapacaksın?', style: ikincil),
            const SizedBox(height: 8),
            TextField(
              controller: _is,
              maxLength: 120,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                hintText: 'Örnek: Özeti oku, 15 soru çöz',
                counterText: '',
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final o in tekrarIsOnerileri)
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                    ),
                    onPressed: () => _oneriEkle(o),
                    icon: const Icon(Symbols.add, size: 18),
                    label: Text(o),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (widget.silinebilir)
                  Expanded(
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: context.renk.error,
                        minimumSize: const Size(0, 52),
                      ),
                      onPressed: () =>
                          Navigator.pop(context, (adim: null, sil: true)),
                      child: const Text('Tekrarı sil'),
                    ),
                  ),
                if (widget.silinebilir) const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    onPressed: _kaydet,
                    child: const Text('Kaydet'),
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

/// Genel tekrar planı (yeni eklenen konuların başlayacağı plan).
Future<void> varsayilanPlanDuzenle(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => const _VarsayilanPlanSayfasi(),
    );

class _VarsayilanPlanSayfasi extends ConsumerStatefulWidget {
  const _VarsayilanPlanSayfasi();

  @override
  ConsumerState<_VarsayilanPlanSayfasi> createState() =>
      _VarsayilanPlanSayfasiState();
}

class _VarsayilanPlanSayfasiState extends ConsumerState<_VarsayilanPlanSayfasi>
    with TekSefer<_VarsayilanPlanSayfasi> {
  late var _plan = [...ref.read(varsayilanPlanProvider)];
  var _hepsine = false;

  Future<void> _duzenle(int? i) async {
    final yeni = i == null;
    final adim = yeni
        ? TekrarAdimi(
            (_plan.isEmpty ? 1 : _plan.last.gun + 7).clamp(1, tekrarEnCokGun),
            '',
          )
        : _plan[i];
    final s = await adimDuzenle(
      context,
      baslik: yeni ? 'Yeni tekrar' : '${i + 1}. tekrar',
      adim: adim,
      doluGunler: {
        for (var j = 0; j < _plan.length; j++)
          if (j != i) _plan[j].gun,
      },
      silinebilir: !yeni && _plan.length > 1,
    );
    if (s == null) return;
    setState(() {
      final l = [..._plan];
      if (s.sil) {
        l.removeAt(i!);
      } else if (yeni) {
        l.add(s.adim!);
      } else {
        l[i] = s.adim!;
      }
      _plan = planDuzenle(l);
    });
  }

  void _gunDegisti(int i, int gun) {
    if (_plan.indexed.any((e) => e.$1 != i && e.$2.gun == gun)) {
      bilgiVer(context, '$gun. günde zaten bir tekrar var.');
      return;
    }
    setState(() {
      final l = [..._plan];
      l[i] = l[i].kopya(gun: gun);
      _plan = planDuzenle(l);
    });
  }

  Future<void> _kaydet() async {
    final db = ref.read(veritabaniProvider);
    await db.varsayilanPlanKaydet(
      _plan,
      hepsine: _hepsine,
      bugun: ref.read(bugunProvider),
    );
    if (mounted) kapat(context);
  }

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Tekrar aralıkları', style: context.yazi.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Tekrara eklediğin her konu bu planla başlar. Konunun '
              'planını ayrıca değiştirebilirsin.',
              style: ikincil,
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _plan.length; i++) ...[
              if (i > 0) const Divider(height: 1),
              InkWell(
                onTap: () => _duzenle(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      _SiraNo(i + 1, renk: Renkler.mavi),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_plan[i].gun} gün sonra',
                              style: context.yazi.titleSmall,
                            ),
                            Text(
                              _plan[i].is_.isEmpty
                                  ? 'Ne yapacağını yazmak için dokun'
                                  : _plan[i].is_,
                              style: ikincil,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      GunGirici(
                        key: ValueKey('gun$i-${_plan.length}'),
                        deger: _plan[i].gun,
                        kucuk: true,
                        degisti: (v) => _gunDegisti(i, v),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            if (_plan.length < tekrarEnCokAdim)
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => _duzenle(null),
                  icon: const Icon(Symbols.add),
                  label: const Text('Tekrar ekle'),
                ),
              ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _hepsine,
              onChanged: (v) => setState(() => _hepsine = v ?? false),
              title: const Text('Tekrardaki konulara da uygula'),
              subtitle: const Text(
                'Yapılan tekrarlar kalır, sıradakiler yeni plana göre kayar.',
              ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
              onPressed: () => tekSefer(_kaydet),
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Numaralı yuvarlak.
class _SiraNo extends StatelessWidget {
  const _SiraNo(this.no, {required this.renk});
  final int no;
  final Color renk;

  @override
  Widget build(BuildContext context) => Container(
    width: 32,
    height: 32,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: renk.withValues(alpha: 0.12),
    ),
    child: Text(
      '$no',
      style: context.yazi.labelLarge?.copyWith(
        color: context.koyuMu
            ? Color.lerp(renk, Colors.white, 0.35)
            : Color.lerp(renk, Colors.black, 0.2),
      ),
    ),
  );
}
