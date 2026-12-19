import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/uyku.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../veri/ortak.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../../veri/veritabani.dart';
import '../ortak/bilesenler.dart';
import 'uyku_islemleri.dart';

/// Uyku düzeni: Yatıyorum / Kalktım, hedefler, haftalık grafik.
class UykuEkrani extends ConsumerWidget {
  const UykuEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ayarProvider);
    final kayitlar =
        ref.watch(uykuKayitlariProvider).value ?? const <UykuKaydi>[];
    final seri = ref.watch(serilerProvider);
    final bugun = ref.watch(bugunProvider);
    ref.watch(saatProvider);
    final acik = kayitlar
        .where(
          (k) =>
              k.kalkis == null &&
              DateTime.now().difference(k.yatis).inHours <= 18,
        )
        .firstOrNull;
    final db = ref.read(veritabaniProvider);
    final tamamlanan = kayitlar.where((k) => k.kalkis != null).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Uyku')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          Kutu(
            renk: Renkler.lacivert,
            child: Row(
              children: [
                const Icon(Symbols.bedtime, color: Colors.white, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Uyku serisi',
                        style: context.yazi.bodyMedium?.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        '${seri.uyku} gün',
                        style: context.yazi.headlineSmall?.copyWith(
                          color: Colors.white,
                          fontFamily: 'SpaceGrotesk',
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Hedef',
                      style: context.yazi.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      '${dakikaSaatYaz(a.uykuYatisDk)} – ${dakikaSaatYaz(a.uykuKalkisDk)}',
                      style: context.yazi.titleSmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '±${a.uykuToleransDk} dk',
                      style: context.yazi.bodySmall?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (acik == null)
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                backgroundColor: Renkler.lacivert,
              ),
              onPressed: () async {
                await yatiyorum(db);
                if (context.mounted) {
                  bilgiVer(context, 'İyi geceler. Kalkınca "Kalktım"a dokun.');
                }
              },
              icon: const Icon(Symbols.bed),
              label: const Text('Yatıyorum'),
            )
          else ...[
            Text(
              'Yatış: ${dakikaSaatYaz(gununDakikasi(acik.yatis))} · ${sureYaz(DateTime.now().difference(acik.yatis).inMinutes)} önce',
              textAlign: TextAlign.center,
              style: context.yazi.bodyMedium,
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () async {
                await kalktimKaydet(db);
                if (context.mounted) {
                  bilgiVer(context, 'Kalkış saatin kaydedildi.');
                }
              },
              icon: const Icon(Symbols.wb_sunny),
              label: const Text('Kalktım'),
            ),
          ],
          const Baslik('Bu hafta'),
          Kutu(
            padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
            child: tamamlanan.isEmpty
                ? const BosDurum(
                    ikon: Symbols.bedtime,
                    aciklama: 'Yatarken "Yatıyorum", kalkınca "Kalktım"a dokun. Unutursan aşağıdan geceyi elle ekleyebilirsin.',
                  )
                : UykuGrafigi(kayitlar: tamamlanan, bugun: bugun, ayar: a),
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => _elleEkle(context, ref),
              icon: const Icon(Symbols.add),
              label: const Text('Geceyi elle ekle'),
            ),
          ),
          const Baslik('Hedefler'),
          Kutu(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.bed),
                  title: const Text('Hedef yatış'),
                  trailing: Text(
                    dakikaSaatYaz(a.uykuYatisDk),
                    style: context.yazi.titleMedium,
                  ),
                  onTap: () => _saatSec(
                    context,
                    db,
                    AyarAnahtari.uykuYatisDk,
                    a.uykuYatisDk,
                  ),
                ),
                ListTile(
                  leading: const Icon(Symbols.wb_sunny),
                  title: const Text('Hedef kalkış'),
                  trailing: Text(
                    dakikaSaatYaz(a.uykuKalkisDk),
                    style: context.yazi.titleMedium,
                  ),
                  onTap: () => _saatSec(
                    context,
                    db,
                    AyarAnahtari.uykuKalkisDk,
                    a.uykuKalkisDk,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SayiGirici(
                    etiket: 'Tolerans',
                    birim: 'dk',
                    deger: a.uykuToleransDk,
                    adim: 5,
                    enAz: 5,
                    enCok: 120,
                    degisti: (v) =>
                        db.ayarYaz(AyarAnahtari.uykuToleransDk, '$v'),
                  ),
                ),
                if (!kIsWeb)
                  SwitchListTile(
                    secondary: const Icon(Symbols.alarm),
                    title: const Text('Sabah alarmı'),
                    subtitle: const Text(
                      '"Yatıyorum" deyince hedef kalkış saatine alarm kurulur. Alarmdaki "Kalktım" kalkış saatini kaydeder.',
                    ),
                    value: a.sabahAlarmi,
                    onChanged: (v) async {
                      await db.ayarBayrak(AyarAnahtari.sabahAlarmi, v);
                      if (v) {
                        await BildirimServisi.ornek.izinIste(kesinAlarm: true);
                        if (acik != null) await sabahAlarmiKur(db);
                      } else {
                        await BildirimServisi.ornek.iptal(
                          BildirimNo.sabahAlarmi,
                        );
                      }
                    },
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Yatış ve kalkış ikisi de hedef ± tolerans içindeyse uyku serisi 1 artar. Uyku saatlerin odada görünmez.',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
          if (tamamlanan.isNotEmpty) ...[
            const Baslik('Son geceler'),
            for (final k in tamamlanan.take(14))
              Card(
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  title: Text(
                    tarihYaz(
                      k.gece ?? geceAnahtari(k.kalkis!),
                      gunAdi: true,
                      yil: false,
                    ),
                  ),
                  subtitle: Text(
                    '${dakikaSaatYaz(gununDakikasi(k.yatis))} – ${dakikaSaatYaz(gununDakikasi(k.kalkis!))} · ${sureYaz(k.kalkis!.difference(k.yatis).inMinutes)}',
                  ),
                  trailing: IconButton(
                    tooltip: 'Sil',
                    icon: const Icon(Symbols.delete),
                    onPressed: () async {
                      if (!await onayIste(
                        context,
                        'Bu gece silinsin mi?',
                        'Uyku kaydı silinir.',
                      )) {
                        return;
                      }
                      await (db.update(
                        db.uykuKayitlari,
                      )..where((t) => t.id.equals(k.id))).write(
                        UykuKayitlariCompanion(
                          silindi: const Value(true),
                          guncellendi: Value(simdi()),
                          kirli: const Value(true),
                        ),
                      );
                    },
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _saatSec(
    BuildContext context,
    Veritabani db,
    String anahtar,
    int dk,
  ) async {
    final s = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: dk ~/ 60, minute: dk % 60),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: w!,
      ),
    );
    if (s != null) await db.ayarYaz(anahtar, '${s.hour * 60 + s.minute}');
  }

  Future<void> _elleEkle(BuildContext context, WidgetRef ref) async {
    final a = ref.read(ayarProvider);
    final bugun = ref.read(bugunProvider);
    final t = await showDatePicker(
      context: context,
      helpText: 'Hangi sabah kalktın?',
      initialDate: gunTarihi(bugun),
      firstDate: gunTarihi(gunEkle(bugun, -60)),
      lastDate: gunTarihi(bugun),
    );
    if (t == null || !context.mounted) return;
    final sabah =
        '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}';
    final yat = await showTimePicker(
      context: context,
      helpText: 'Yatış saati',
      initialTime: TimeOfDay(
        hour: a.uykuYatisDk ~/ 60,
        minute: a.uykuYatisDk % 60,
      ),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: w!,
      ),
    );
    if (yat == null || !context.mounted) return;
    final kalk = await showTimePicker(
      context: context,
      helpText: 'Kalkış saati',
      initialTime: TimeOfDay(
        hour: a.uykuKalkisDk ~/ 60,
        minute: a.uykuKalkisDk % 60,
      ),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: w!,
      ),
    );
    if (kalk == null) return;
    final kalkisDk = kalk.hour * 60 + kalk.minute;
    final yatisDk = yat.hour * 60 + yat.minute;
    final kalkis = gunVeDakika(sabah, kalkisDk);
    // Yatış kalkıştan sonraysa önceki güne aittir.
    final yatis = yatisDk < kalkisDk
        ? gunVeDakika(sabah, yatisDk)
        : gunVeDakika(gunEkle(sabah, -1), yatisDk);
    final db = ref.read(veritabaniProvider);
    await db
        .into(db.uykuKayitlari)
        .insert(
          UykuKayitlariCompanion.insert(
            id: yeniId(),
            guncellendi: simdi(),
            yatis: yatis,
            kalkis: Value(kalkis),
            gece: Value(sabah),
          ),
        );
  }
}

/// Haftalık uyku grafiği: her gece yatıştan kalkışa yatay çubuk.
/// Hedef aralıkları açık yeşil bant; hedefteki gece yeşil, dışındaki turuncu.
class UykuGrafigi extends StatelessWidget {
  const UykuGrafigi({
    super.key,
    required this.kayitlar,
    required this.bugun,
    required this.ayar,
  });
  final List<UykuKaydi> kayitlar;
  final String bugun;
  final AyarDegerleri ayar;

  @override
  Widget build(BuildContext context) {
    final geceler = [for (var i = 6; i >= 0; i--) gunEkle(bugun, -i)];
    final kayit = <String, UykuKaydi>{};
    for (final k in kayitlar) {
      final g = k.gece ?? geceAnahtari(k.kalkis!);
      kayit.putIfAbsent(g, () => k);
    }
    return Column(
      children: [
        SizedBox(
          height: geceler.length * 34.0 + 24,
          child: CustomPaint(
            size: Size.infinite,
            painter: _UykuBoyaci(
              geceler: geceler,
              kayit: kayit,
              ayar: ayar,
              yazi: context.yazi.labelSmall!.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
              izgara: context.renk.outline,
              iz: context.renk.surfaceContainerHighest,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 6,
          children: [
            _lejant(context, Renkler.yesil, Symbols.check, 'Hedefte'),
            _lejant(context, Renkler.turuncu, Symbols.close, 'Hedef dışı'),
            _lejant(
              context,
              Renkler.yesil.withValues(alpha: 0.18),
              null,
              'Hedef aralığı',
            ),
          ],
        ),
      ],
    );
  }

  Widget _lejant(BuildContext context, Color renk, IconData? ikon, String ad) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 14,
            height: 14,
            decoration: BoxDecoration(
              color: renk,
              borderRadius: BorderRadius.circular(3),
            ),
            child: ikon == null
                ? null
                : Icon(ikon, size: 11, color: Colors.white),
          ),
          const SizedBox(width: 4),
          Text(ad, style: context.yazi.labelSmall),
        ],
      );
}

class _UykuBoyaci extends CustomPainter {
  _UykuBoyaci({
    required this.geceler,
    required this.kayit,
    required this.ayar,
    required this.yazi,
    required this.izgara,
    required this.iz,
  });
  final List<String> geceler;
  final Map<String, UykuKaydi> kayit;
  final AyarDegerleri ayar;
  final TextStyle yazi;
  final Color izgara;
  final Color iz;

  // Saat ekseni: 20:00'dan ertesi 12:00'ye (960 dk).
  static const _bas = 20 * 60;
  static const _uzunluk = 16 * 60;
  double _x(int gununDk, double sol, double gen) {
    final m = ((gununDk - _bas) % 1440 + 1440) % 1440;
    return sol + gen * (m.clamp(0, _uzunluk) / _uzunluk);
  }

  void _metin(Canvas c, String s, Offset o, {bool orta = false}) {
    final tp = TextPainter(
      text: TextSpan(text: s, style: yazi),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(c, orta ? o - Offset(tp.width / 2, 0) : o);
  }

  @override
  void paint(Canvas c, Size s) {
    const sol = 52.0, satir = 34.0;
    final gen = s.width - sol;
    final alt = geceler.length * satir;
    // Hedef bantları
    final bant = Paint()..color = Renkler.yesil.withValues(alpha: 0.18);
    for (final h in [ayar.uykuYatisDk, ayar.uykuKalkisDk]) {
      final x1 = _x(h - ayar.uykuToleransDk, sol, gen),
          x2 = _x(h + ayar.uykuToleransDk, sol, gen);
      c.drawRect(Rect.fromLTRB(x1, 0, x2 < x1 ? sol + gen : x2, alt), bant);
    }
    // Izgara ve saat etiketleri
    final cizgi = Paint()
      ..color = izgara
      ..strokeWidth = 1;
    for (var h = 0; h <= 16; h += 4) {
      final x = sol + gen * h / 16;
      c.drawLine(Offset(x, 0), Offset(x, alt), cizgi);
      _metin(
        c,
        '${((20 + h) % 24).toString().padLeft(2, '0')}:00',
        Offset(x, alt + 6),
        orta: true,
      );
    }
    for (final (i, g) in geceler.indexed) {
      final y = i * satir;
      final t = gunTarihi(g);
      _metin(c, '${kisaGunler[t.weekday - 1]} ${t.day}', Offset(0, y + 10));
      final k = kayit[g];
      final r = Rect.fromLTWH(sol, y + 9, gen, 16);
      if (k == null) {
        c.drawRRect(
          RRect.fromRectAndRadius(r, const Radius.circular(4)),
          Paint()..color = iz.withValues(alpha: 0.5),
        );
        continue;
      }
      final hedefte = uykuHedefte(
        yatis: k.yatis,
        kalkis: k.kalkis!,
        hedefYatisDk: ayar.uykuYatisDk,
        hedefKalkisDk: ayar.uykuKalkisDk,
        toleransDk: ayar.uykuToleransDk,
      );
      final x1 = _x(gununDakikasi(k.yatis), sol, gen);
      final x2 = _x(gununDakikasi(k.kalkis!), sol, gen);
      c.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(x1, y + 9, x2 < x1 ? x1 + 4 : x2, y + 25),
          const Radius.circular(4),
        ),
        Paint()..color = hedefte ? Renkler.yesil : Renkler.turuncu,
      );
    }
  }

  @override
  bool shouldRepaint(_UykuBoyaci e) =>
      e.kayit != kayit || e.ayar != ayar || e.yazi != yazi;
}
