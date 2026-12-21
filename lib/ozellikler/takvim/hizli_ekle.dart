import 'package:drift/drift.dart' show Value;
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/tema.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import 'gorev_duzenle.dart';
import 'gorev_islemleri.dart';
import 'saat_izgarasi.dart';
import 'takvim_modeli.dart';

/// Boş saate dokununca alttan çıkan kısa form. Arkasındaki taslak blok
/// hâlâ sürüklenip uzatılabilir; panel saati canlı gösterir.
class HizliEkle extends ConsumerStatefulWidget {
  const HizliEkle({super.key, required this.secim});
  final ValueNotifier<Secim?> secim;

  @override
  ConsumerState<HizliEkle> createState() => _HizliEkleState();
}

class _HizliEkleState extends ConsumerState<HizliEkle> {
  final _baslik = TextEditingController();
  final _odak = FocusNode();
  bool _hatirlat = true;

  /// İşaretlenmeyen etkinlik (uyku, okul gibi).
  bool _etkinlik = false;
  static const _hatirlatmaDk = 10;

  @override
  void dispose() {
    _baslik.dispose();
    _odak.dispose();
    super.dispose();
  }

  void _guncelle(Secim Function(Secim) f) {
    final s = widget.secim.value;
    if (s != null) widget.secim.value = f(s);
  }

  Future<void> _kaydet() async {
    final s = widget.secim.value;
    if (s == null) return;
    final baslik = _baslik.text.trim();
    if (baslik.isEmpty) {
      bilgiVer(context, 'Başlık yaz.');
      _odak.requestFocus();
      return;
    }
    HapticFeedback.lightImpact();
    widget.secim.value = null;
    await ref
        .read(veritabaniProvider)
        .gorevKaydet(
          GorevlerCompanion.insert(
            id: yeniId(),
            guncellendi: simdi(),
            baslik: baslik,
            tarih: s.gun,
            ders: Value(s.ders),
            saatDk: Value(s.bas),
            sureDk: Value(s.sure),
            renk: Value(s.renk),
            hatirlatici: Value(_hatirlat),
            hatirlatmaDk: Value(_hatirlat ? _hatirlatmaDk : null),
            etkinlik: Value(_etkinlik),
          ),
        );
    if (_hatirlat) await BildirimServisi.ornek.izinIste(kesinAlarm: true);
  }

  void _digerSecenekler() {
    final s = widget.secim.value;
    if (s == null) return;
    widget.secim.value = null;
    gorevDuzenle(
      context,
      gun: s.gun,
      taslak: GorevTaslagi(
        baslik: _baslik.text.trim(),
        saatDk: s.bas,
        sureDk: s.sure,
        ders: s.ders,
        renk: s.renk,
        hatirlatmaDk: _hatirlat ? _hatirlatmaDk : null,
        etkinlik: _etkinlik,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dersler = tumDersler();
    return Material(
      elevation: 8,
      color: context.renk.surface,
      shadowColor: Colors.black,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 4, 12, 8),
          child: ValueListenableBuilder<Secim?>(
            valueListenable: widget.secim,
            builder: (context, s, _) {
              if (s == null) return const SizedBox.shrink();
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Vazgeç',
                        onPressed: () => widget.secim.value = null,
                        icon: const Icon(Symbols.close),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _baslik,
                          focusNode: _odak,
                          textCapitalization: TextCapitalization.sentences,
                          textInputAction: TextInputAction.done,
                          style: context.yazi.titleLarge,
                          decoration: const InputDecoration(
                            hintText: 'Başlık ekle',
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                          ),
                          onChanged: (t) =>
                              _guncelle((s) => s.kopya(baslik: t)),
                          onSubmitted: (_) => _kaydet(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton(
                        onPressed: _kaydet,
                        child: const Text('Kaydet'),
                      ),
                    ],
                  ),
                  ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: const Icon(Symbols.schedule),
                    title: Text(
                      '${tarihYaz(s.gun, gunAdi: true, yil: false)} · '
                      '${saatAraligi(s.bas, s.sure, uzun: true)}',
                      style: context.yazi.bodyLarge,
                    ),
                    subtitle: const Text(
                      'Bloğu sürükleyerek saatini, noktalardan süresini değiştir.',
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      itemCount: dersler.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (_, i) {
                        final d = dersler[i];
                        final secili = s.ders == d;
                        return ChoiceChip(
                          avatar: CircleAvatar(
                            backgroundColor: gorevRengi(ders: d),
                            radius: 6,
                          ),
                          label: Text(d),
                          selected: secili,
                          showCheckmark: false,
                          onSelected: (v) =>
                              _guncelle((s) => s.kopya(ders: v ? d : null)),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilterChip(
                        avatar: Icon(
                          _hatirlat
                              ? Symbols.notifications_active
                              : Symbols.notifications_off,
                          size: 18,
                        ),
                        label: Text(
                          _hatirlat
                              ? '${hatirlatmaYaz(_hatirlatmaDk)} hatırlat'
                              : 'Hatırlatma yok',
                        ),
                        selected: _hatirlat,
                        showCheckmark: false,
                        onSelected: (v) => setState(() => _hatirlat = v),
                      ),
                      FilterChip(
                        avatar: const Icon(Symbols.event_available, size: 18),
                        label: const Text('İşaretleme yok'),
                        tooltip: 'Uyku, okul gibi: onay kutusu olmaz',
                        selected: _etkinlik,
                        showCheckmark: false,
                        onSelected: (v) => setState(() => _etkinlik = v),
                      ),
                      TextButton.icon(
                        onPressed: _digerSecenekler,
                        icon: const Icon(Symbols.tune),
                        label: const Text('Diğer seçenekler'),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
