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

/// Görev ekleme / düzenleme sayfası (alttan açılır).
Future<void> gorevDuzenle(
  BuildContext context, {
  Gorev? gorev,
  required String gun,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _GorevFormu(gorev: gorev, gun: gun),
);

class _GorevFormu extends ConsumerStatefulWidget {
  const _GorevFormu({this.gorev, required this.gun});
  final Gorev? gorev;
  final String gun;

  @override
  ConsumerState<_GorevFormu> createState() => _GorevFormuState();
}

class _GorevFormuState extends ConsumerState<_GorevFormu> {
  late final _baslik = TextEditingController(text: widget.gorev?.baslik ?? '');
  late String _tarih = widget.gorev?.tarih ?? widget.gun;
  late String? _ders = widget.gorev?.ders;
  late int? _saatDk = widget.gorev?.saatDk;
  late int _sureDk = widget.gorev?.sureDk ?? 0;
  late bool _hatirlatici = widget.gorev?.hatirlatici ?? false;
  late bool _alarm = widget.gorev?.alarm ?? false;

  @override
  void dispose() {
    _baslik.dispose();
    super.dispose();
  }

  Future<void> _kaydet() async {
    final baslik = _baslik.text.trim();
    if (baslik.isEmpty) {
      bilgiVer(context, 'Görev başlığı yaz.');
      return;
    }
    if ((_hatirlatici || _alarm) && _saatDk == null) {
      bilgiVer(context, 'Hatırlatıcı ve alarm için saat seç.');
      return;
    }
    final db = ref.read(veritabaniProvider);
    final g = widget.gorev;
    await db.gorevKaydet(
      GorevlerCompanion(
        id: Value(g?.id ?? yeniId()),
        guncellendi: Value(simdi()),
        baslik: Value(baslik),
        ders: Value(_ders),
        tarih: Value(_tarih),
        saatDk: Value(_saatDk),
        sureDk: Value(_sureDk == 0 ? null : _sureDk),
        hatirlatici: Value(_hatirlatici),
        alarm: Value(_alarm),
        yapildi: Value(g?.yapildi ?? false),
        ilkTarih: Value(g?.ilkTarih),
        sablonId: Value(g?.sablonId),
      ),
    );
    if (_hatirlatici || _alarm) {
      await BildirimServisi.ornek.izinIste(kesinAlarm: true);
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final alt = MediaQuery.viewInsetsOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: alt),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.gorev == null ? 'Yeni görev' : 'Görevi düzenle',
              style: context.yazi.titleLarge,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _baslik,
              autofocus: widget.gorev == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Başlık',
                hintText: 'Örn. 40 paragraf sorusu',
              ),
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
            SecimSatiri(
              etiket: 'Tarih',
              deger: tarihYaz(_tarih, gunAdi: true),
              ikon: Symbols.calendar_month,
              onTap: () async {
                final t = gunTarihi(_tarih);
                final s = await showDatePicker(
                  context: context,
                  initialDate: DateTime(t.year, t.month, t.day),
                  firstDate: DateTime(2025),
                  lastDate: DateTime(2030),
                );
                if (s != null) {
                  setState(
                    () => _tarih =
                        '${s.year}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}',
                  );
                }
              },
            ),
            SecimSatiri(
              etiket: 'Saat',
              deger: _saatDk == null ? null : dakikaSaatYaz(_saatDk!),
              ikon: Symbols.schedule,
              onTap: () async {
                final s = await showTimePicker(
                  context: context,
                  initialTime: _saatDk == null
                      ? const TimeOfDay(hour: 17, minute: 0)
                      : TimeOfDay(hour: _saatDk! ~/ 60, minute: _saatDk! % 60),
                  builder: (c, w) => MediaQuery(
                    data: MediaQuery.of(c)
                        .copyWith(alwaysUse24HourFormat: true),
                    child: w!,
                  ),
                );
                if (s != null) setState(() => _saatDk = s.hour * 60 + s.minute);
              },
            ),
            if (_saatDk != null)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => setState(() {
                    _saatDk = null;
                    _hatirlatici = false;
                    _alarm = false;
                  }),
                  child: const Text('Saati kaldır'),
                ),
              ),
            SayiGirici(
              etiket: 'Süre',
              birim: 'dk',
              deger: _sureDk,
              adim: 5,
              enCok: 600,
              degisti: (v) => setState(() => _sureDk = v),
            ),
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 4),
              title: const Text('Hatırlatıcı (bildirim)'),
              subtitle: kIsWeb
                  ? const Text('Web\'de sadece sayfa açıkken çalışır.')
                  : null,
              value: _hatirlatici,
              onChanged: (v) => setState(() => _hatirlatici = v),
            ),
            if (!kIsWeb)
              SwitchListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                title: const Text('Alarm'),
                subtitle: const Text('Kapatılana kadar çalar.'),
                value: _alarm,
                onChanged: (v) => setState(() => _alarm = v),
              ),
            const SizedBox(height: 12),
            FilledButton(onPressed: _kaydet, child: const Text('Kaydet')),
            if (widget.gorev != null) ...[
              const SizedBox(height: 8),
              TextButton.icon(
                icon: const Icon(Symbols.delete),
                label: const Text('Görevi sil'),
                onPressed: () async {
                  final ok = await onayIste(
                    context,
                    'Görevi sil',
                    '"${widget.gorev!.baslik}" silinsin mi?',
                  );
                  if (!ok) return;
                  await ref.read(veritabaniProvider).gorevSil(widget.gorev!);
                  if (context.mounted) Navigator.pop(context);
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
