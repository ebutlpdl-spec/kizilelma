import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/kurallar/konu_tekrari.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../core/zaman.dart';
import '../../veri/saglayicilar.dart';
import '../ortak/bilesenler.dart';
import 'plan_sayfalari.dart';
import 'tekrar_islemleri.dart';

/// Bir konunun tekrar planı: çalışma günü, tekrarlar ve görev ayarları.
class TekrarPlaniEkrani extends ConsumerWidget {
  const TekrarPlaniEkrani({super.key, required this.tekrarId});
  final String tekrarId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ozetler = ref.watch(tekrarOzetleriProvider);
    final o = ozetler.values.where((x) => x.tekrar.id == tekrarId).firstOrNull;
    if (o == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Konu tekrarı')),
        body: ref.watch(konuTekrarlariProvider).isLoading
            ? const SizedBox.shrink()
            : const BosDurum(
                ikon: Symbols.event_repeat,
                baslik: 'Bu konu tekrarda değil',
                aciklama:
                    'Konu tekrardan çıkarılmış. Konu tekrarı ekranından '
                    'yeniden ekleyebilirsin.',
              ),
      );
    }
    final t = o.tekrar;
    final bugun = ref.watch(bugunProvider);
    final db = ref.read(veritabaniProvider);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(t.konu, maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(
              '${t.alan} · ${t.ders}',
              style: context.yazi.bodySmall?.copyWith(
                color: context.renk.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'Diğer',
            icon: const Icon(Symbols.more_vert),
            onSelected: (_) async {
              final ok = await onayIste(
                context,
                'Tekrardan çıkar',
                '"${t.konu}" tekrardan çıkarılsın mı? Bekleyen tekrar görevi '
                    'silinir, yapılanlar kalır.',
                evet: 'Çıkar',
              );
              if (!ok) return;
              await db.konuTekrarSil(t.id, bugun: bugun);
              if (context.mounted) context.pop();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('Tekrardan çıkar')),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Kutu(
            onTap: () => _calismaGunuSec(context, ref, o),
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
            child: Row(
              children: [
                Icon(Symbols.menu_book, color: context.renk.onSurfaceVariant),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Konuyu çalıştığın gün',
                        style: context.yazi.bodyLarge,
                      ),
                      Text(
                        'Tekrar günleri buradan sayılır',
                        style: context.yazi.bodySmall?.copyWith(
                          color: context.renk.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  tarihYaz(t.calismaGunu, yil: false),
                  style: context.yazi.titleSmall,
                ),
                const SizedBox(width: 4),
                const SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(Symbols.edit, size: 20),
                ),
              ],
            ),
          ),
          const Baslik('Tekrarlar'),
          Kutu(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (var i = 0; i < o.plan.length; i++) ...[
                  if (i > 0) const Divider(height: 1),
                  _AdimSatiri(
                    ozet: o,
                    adim: i,
                    bugun: bugun,
                    onTap: () => _adimDuzenle(context, ref, o, i),
                  ),
                ],
              ],
            ),
          ),
          if (o.plan.length < tekrarEnCokAdim) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => _adimDuzenle(context, ref, o, null),
                icon: const Icon(Symbols.add),
                label: const Text('Tekrar ekle'),
              ),
            ),
          ],
          const Baslik('Görev ayarları'),
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: Row(
                    children: [
                      Icon(Symbols.timer, color: context.renk.onSurfaceVariant),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SayiGirici(
                          etiket: 'Süre',
                          deger: t.sureDk,
                          adim: 5,
                          enAz: 5,
                          enCok: 240,
                          birim: 'dk',
                          degisti: (v) => db.konuTekrarGuncelle(
                            t.id,
                            sureDk: v,
                            bugun: bugun,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Symbols.schedule),
                  title: const Text('Saat'),
                  trailing: Text(
                    t.saatDk == null
                        ? 'Gün içinde (saatsiz)'
                        : dakikaSaatYaz(t.saatDk!),
                    style: context.yazi.bodyMedium,
                  ),
                  onTap: () => _saatSec(context, ref, o),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.notifications),
                  title: const Text('Hatırlatıcı'),
                  subtitle: t.saatDk == null
                      ? const Text('Önce saat seç')
                      : null,
                  value: t.hatirlatici && t.saatDk != null,
                  onChanged: t.saatDk == null
                      ? null
                      : (v) => db.konuTekrarGuncelle(
                          t.id,
                          hatirlatici: v,
                          bugun: bugun,
                        ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Tekrar günü gelince görev o günün görevlerine kendiliğinden '
            'yazılır. İşaretleyince sıradaki tekrarın günü hesaplanır; bir '
            'tekrar geç yapılırsa sonrakiler o kadar ileri kayar.',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _calismaGunuSec(
    BuildContext context,
    WidgetRef ref,
    TekrarOzeti o,
  ) async {
    final bugun = ref.read(bugunProvider);
    final t = gunTarihi(o.tekrar.calismaGunu);
    final b = gunTarihi(bugun);
    final s = await showDatePicker(
      context: context,
      initialDate: t.isAfter(b) ? b : t,
      firstDate: DateTime(2024),
      lastDate: b,
      helpText: 'Konuyu çalıştığın gün',
    );
    if (s == null) return;
    await ref
        .read(veritabaniProvider)
        .konuTekrarGuncelle(
          o.tekrar.id,
          calismaGunu:
              '${s.year}-${s.month.toString().padLeft(2, '0')}-${s.day.toString().padLeft(2, '0')}',
          bugun: bugun,
        );
  }

  Future<void> _saatSec(
    BuildContext context,
    WidgetRef ref,
    TekrarOzeti o,
  ) async {
    final db = ref.read(veritabaniProvider);
    final bugun = ref.read(bugunProvider);
    final secim = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (c) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Symbols.schedule),
            title: const Text('Saat seç'),
            onTap: () => Navigator.pop(c, 1),
          ),
          ListTile(
            leading: const Icon(Symbols.event_available),
            title: const Text('Gün içinde (saatsiz)'),
            trailing: o.tekrar.saatDk == null
                ? const Icon(Symbols.check)
                : null,
            onTap: () => Navigator.pop(c, 0),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    if (secim == null || !context.mounted) return;
    if (secim == 0) {
      await db.konuTekrarGuncelle(
        o.tekrar.id,
        saatDk: const Value(null),
        hatirlatici: false,
        bugun: bugun,
      );
      return;
    }
    final dk = o.tekrar.saatDk ?? 17 * 60;
    final s = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: dk ~/ 60, minute: dk % 60),
      builder: (c, w) => MediaQuery(
        data: MediaQuery.of(c).copyWith(alwaysUse24HourFormat: true),
        child: w!,
      ),
    );
    if (s == null) return;
    await db.konuTekrarGuncelle(
      o.tekrar.id,
      saatDk: Value(s.hour * 60 + s.minute),
      bugun: bugun,
    );
  }

  Future<void> _adimDuzenle(
    BuildContext context,
    WidgetRef ref,
    TekrarOzeti o,
    int? i,
  ) async {
    if (i != null && i < o.durum.yapilan) {
      bilgiVer(context, 'Yapılan tekrar değiştirilemez.');
      return;
    }
    final yeni = i == null;
    // Yapılan tekrarlardan önceye tekrar konamaz.
    final enAz = o.durum.yapilan == 0 ? 1 : o.plan[o.durum.yapilan - 1].gun + 1;
    if (enAz > tekrarEnCokGun) return;
    final adim = yeni
        ? TekrarAdimi((o.plan.last.gun + 7).clamp(enAz, tekrarEnCokGun), '')
        : o.plan[i];
    final s = await adimDuzenle(
      context,
      baslik: yeni ? 'Yeni tekrar' : '${i + 1}. tekrar',
      adim: adim,
      enAz: enAz,
      doluGunler: {
        for (var j = 0; j < o.plan.length; j++)
          if (j != i) o.plan[j].gun,
      },
      silinebilir: !yeni && o.plan.length > 1,
      calismaGunu: o.tekrar.calismaGunu,
    );
    if (s == null) return;
    final l = [...o.plan];
    if (s.sil) {
      l.removeAt(i!);
    } else if (yeni) {
      l.add(s.adim!);
    } else {
      l[i] = s.adim!;
    }
    await ref
        .read(veritabaniProvider)
        .konuTekrarGuncelle(
          o.tekrar.id,
          plan: planDuzenle(l),
          bugun: ref.read(bugunProvider),
        );
  }
}

/// Planın bir satırı: numara (ya da yapıldı işareti), gün, iş, tarih.
class _AdimSatiri extends StatelessWidget {
  const _AdimSatiri({
    required this.ozet,
    required this.adim,
    required this.bugun,
    required this.onTap,
  });
  final TekrarOzeti ozet;
  final int adim;
  final String bugun;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final a = ozet.plan[adim];
    final d = ozet.durum;
    final yapildi = adim < d.yapilan;
    final atlandi = yapildi && adimAtlandi(ozet.gorevler[adim]);
    final siradaki = adim == d.siradaki;
    final gun = ozet.adimGunuTahmini(adim);
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final Widget sag;
    if (atlandi) {
      sag = Text(
        '${tarihYaz(gun, yil: false)} · atlandı',
        style: ikincil,
        textAlign: TextAlign.right,
      );
    } else if (yapildi) {
      sag = Text(
        '${tarihYaz(gun, yil: false)} · yapıldı',
        style: ikincil,
        textAlign: TextAlign.right,
      );
    } else if (siradaki && gun.compareTo(bugun) <= 0) {
      sag = Etiket(gun == bugun ? 'Bugün' : 'Gecikti', renk: Renkler.turuncu);
    } else {
      sag = Text(tarihYaz(gun, yil: false), style: ikincil);
    }
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Row(
          children: [
            _Isaret(
              no: adim + 1,
              yapildi: yapildi && !atlandi,
              atlandi: atlandi,
              siradaki: siradaki,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${a.gun} gün sonra',
                        style: context.yazi.titleSmall,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Align(alignment: Alignment.topRight, child: sag),
                      ),
                    ],
                  ),
                  if (a.is_.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Symbols.task_alt,
                            size: 16,
                            color: context.renk.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(child: Text(a.is_, style: ikincil)),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Isaret extends StatelessWidget {
  const _Isaret({
    required this.no,
    required this.yapildi,
    required this.atlandi,
    required this.siradaki,
  });
  final int no;
  final bool yapildi;
  final bool atlandi;
  final bool siradaki;

  @override
  Widget build(BuildContext context) {
    if (yapildi) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Renkler.yesil,
          shape: BoxShape.circle,
        ),
        child: const Icon(Symbols.check, size: 20, color: Colors.white),
      );
    }
    if (atlandi) {
      return SizedBox(
        width: 32,
        height: 32,
        child: Icon(Symbols.redo, color: context.renk.onSurfaceVariant),
      );
    }
    final renk = siradaki ? Renkler.turuncu : context.renk.outline;
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: renk, width: siradaki ? 2 : 1.5),
      ),
      child: Text(
        '$no',
        style: context.yazi.labelLarge?.copyWith(
          color: siradaki
              ? (context.koyuMu
                    ? Color.lerp(renk, Colors.white, 0.3)
                    : Color.lerp(renk, Colors.black, 0.15))
              : context.renk.onSurfaceVariant,
        ),
      ),
    );
  }
}
