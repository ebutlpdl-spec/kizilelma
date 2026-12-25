import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart' show Mufredat;
import '../../core/ortam.dart';
import '../../core/tema.dart';
import '../../servisler/bildirim_servisi.dart';
import '../../servisler/platform_servisi.dart';
import '../../veri/disa_aktar.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/sorgular.dart';
import '../ana_sayfa/gunluk_hedef.dart';
import '../ortak/bilesenler.dart';
import 'push_karti.dart';
import 'widget_kodu_karti.dart';
import '../../core/kurallar/gunluk_hedef.dart';
import '../../core/slogan.dart';
import '../../core/zaman.dart';

/// Ayarlar.
class AyarlarEkrani extends ConsumerWidget {
  const AyarlarEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final a = ref.watch(ayarProvider);
    final seri = ref.watch(serilerProvider);
    final bugun = ref.watch(bugunProvider);
    final gecmisEnAz = gununEnAzi(
      gunEkle(bugun, -1),
      a.enAzHedefGecmisi,
      a.gunlukMinimumDk,
    );
    final gecmisVar =
        ref
            .watch(gunlukSurelerProvider)
            .value
            ?.keys
            .any((g) => g.compareTo(bugun) < 0) ??
        false;
    final db = ref.read(veritabaniProvider);
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    Widget kilitli(String ad) => ListTile(
      leading: const Icon(Symbols.lock),
      title: Text(ad),
      trailing: Text('Her zaman açık', style: ikincil),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        children: [
          const Baslik('Çalışma'),
          Kutu(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                SayiGirici(
                  etiket: 'En az günlük hedef',
                  birim: 'dk',
                  deger: a.gunlukMinimumDk,
                  adim: 15,
                  enAz: 15,
                  enCok: 720,
                  degisti: (v) => enAzHedefYaz(db, ref.read(bugunProvider), v),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${sureYaz(a.gunlukMinimumDk)} · Her gün ilk açılışta bugünkü hedefin sorulur; hedef bundan az olamaz. O günkü çalışma süren (odak + elle eklenen) hedefe ulaşınca çalışma serisi artar. Değiştirirsen bugünden itibaren geçerli olur.',
                    style: ikincil,
                  ),
                ),
                if (gecmisVar) ...[
                  const SizedBox(height: 8),
                  SayiGirici(
                    etiket: 'Geçmiş günlerin en az hedefi',
                    birim: 'dk',
                    deger: gecmisEnAz,
                    adim: 15,
                    enAz: 15,
                    enCok: 720,
                    degisti: (v) =>
                        gecmisEnAzHedefYaz(db, ref.read(bugunProvider), v),
                  ),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${sureYaz(gecmisEnAz)} · Bugünden önceki günler seride buna göre sayılır. Kendi hedefini yazdığın günlerde o hedef geçerli.',
                      style: ikincil,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                SayiGirici(
                  etiket: 'Odak süresi',
                  birim: 'dk',
                  deger: a.odakDk,
                  adim: 5,
                  enAz: 5,
                  enCok: 180,
                  degisti: (v) => db.ayarYaz(AyarAnahtari.odakDk, '$v'),
                ),
                SayiGirici(
                  etiket: 'Mola süresi',
                  birim: 'dk',
                  deger: a.molaDk,
                  adim: 5,
                  enAz: 0,
                  enCok: 60,
                  degisti: (v) => db.ayarYaz(AyarAnahtari.molaDk, '$v'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Symbols.ac_unit),
                  title: const Text('Seri dondurma hakkı'),
                  subtitle: const Text(
                    'Ayda 3 hak, her ayın 1\'inde yenilenir. Hedefi tutturamadığın gün otomatik kullanılır.',
                  ),
                  trailing: Text(
                    '${seri.kalanHak} / 3',
                    style: context.yazi.titleMedium,
                  ),
                ),
              ],
            ),
          ),
          const Baslik('Müfredat'),
          Kutu(
            padding: EdgeInsets.zero,
            child: RadioGroup<Mufredat>(
              groupValue: a.mufredat,
              onChanged: (m) {
                if (m != null) db.ayarYaz(AyarAnahtari.mufredat, m.kod);
              },
              child: const Column(
                children: [
                  RadioListTile<Mufredat>(
                    value: Mufredat.klasik,
                    title: Text('Klasik'),
                    subtitle: Text("2027 YKS'ye girenler için (2018 programı)"),
                  ),
                  Divider(height: 1),
                  RadioListTile<Mufredat>(
                    value: Mufredat.maarif,
                    title: Row(
                      children: [
                        Text('Maarif'),
                        SizedBox(width: 8),
                        MaarifRozeti(),
                      ],
                    ),
                    subtitle: Text(
                      '2028 YKS ve sonrası (Türkiye Yüzyılı Maarif Modeli)',
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
            child: Text(
              'Konular, soru kaydı ve defterlerdeki konu listeleri seçtiğin '
              'müfredata göre gösterilir; Maarif seçiliyken YKS sayacı 2028 '
              'sınavına sayar. İstediğin an değiştirebilirsin, eski kayıtların '
              "silinmez. ÖSYM 2028 YKS'nin konu kapsamını henüz açıklamadı; "
              "Maarif listesi MEB'in öğretim programına göre hazırlandı.",
              style: ikincil,
            ),
          ),
          const Baslik('Takvim'),
          Kutu(
            padding: EdgeInsets.zero,
            child: SwitchListTile(
              secondary: const Icon(Symbols.event_repeat),
              title: const Text('Yapılmayan görevleri ertesi güne aktar'),
              value: a.aktarma,
              onChanged: (v) => db.ayarBayrak(AyarAnahtari.aktarma, v),
            ),
          ),
          const Baslik('Odada görünenler'),
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                kilitli('Bugünkü ve haftalık çalışma süresi'),
                kilitli('Çalışma ve uyku serisi'),
                kilitli('Günlük hedefe ulaşma durumu'),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Symbols.radio_button_checked),
                  title: const Text('"Şu an çalışıyor" durumu'),
                  subtitle: const Text('Örn. "Kimya çalışıyor · 38 dk"'),
                  value: a.odaSuAnCalisiyor,
                  onChanged: (v) =>
                      db.ayarBayrak(AyarAnahtari.odaSuAnCalisiyor, v),
                ),
                SwitchListTile(
                  secondary: const Icon(Symbols.logout),
                  title: const Text('Bugünkü odaktan çıkış sayısı'),
                  value: a.odaCikisSayisi,
                  onChanged: (v) =>
                      db.ayarBayrak(AyarAnahtari.odaCikisSayisi, v),
                ),
                SwitchListTile(
                  secondary: const Icon(Symbols.assignment),
                  title: const Text('Son genel deneme neti'),
                  value: a.odaDenemeNeti,
                  onChanged: (v) =>
                      db.ayarBayrak(AyarAnahtari.odaDenemeNeti, v),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Text(
                    'Soru sayıların, doğru/yanlışların, defterlerin, notların, takvim ayrıntıların ve uyku saatlerin hiçbir zaman odada görünmez.',
                    style: ikincil,
                  ),
                ),
              ],
            ),
          ),
          const Baslik('Görünüm'),
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Symbols.dark_mode),
                  title: const Text('Karanlık mod'),
                  value: a.koyuMod,
                  onChanged: (v) => db.ayarBayrak(AyarAnahtari.koyuMod, v),
                ),
                ListTile(
                  leading: const Icon(Symbols.palette),
                  title: const Text('Tema rengi'),
                  trailing: SegmentedButton<TemaRengi>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: TemaRengi.kizil,
                        label: Text('Kızıl'),
                      ),
                      ButtonSegment(value: TemaRengi.mavi, label: Text('Mavi')),
                    ],
                    selected: {a.temaRengi},
                    onSelectionChanged: (s) => db.ayarYaz(
                      AyarAnahtari.temaRengi,
                      s.first == TemaRengi.mavi ? 'mavi' : 'kizil',
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Web sürümünde bildirim ayarı aşağıdaki PushKarti'nda.
          if (!kIsWeb) ...[
            const Baslik('Bildirimler'),
            Kutu(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: ListTile(
                leading: const Icon(Symbols.notifications),
                title: const Text('Bildirimlere izin ver'),
                subtitle: const Text(
                  'Odak bitişi, görev hatırlatıcıları ve alarmlar için.',
                ),
                onTap: () async {
                  final ok = await BildirimServisi.ornek.izinIste(
                    kesinAlarm: true,
                  );
                  if (context.mounted) {
                    bilgiVer(
                      context,
                      ok
                          ? 'Bildirim izni var.'
                          : 'İzin verilmedi. Telefon ayarlarından açabilirsin.',
                    );
                  }
                },
              ),
            ),
          ],
          if (PlatformServisi.ornek.android) ...[
            const Baslik('Ekran süresi'),
            Kutu(
              padding: EdgeInsets.zero,
              child: SwitchListTile(
                secondary: const Icon(Symbols.smartphone),
                title: const Text('Kendi ekran süremi göster'),
                subtitle: const Text(
                  'İstatistik ekranında görünür. Sadece sana görünür, sunucuya ve odaya gönderilmez.',
                ),
                value: a.ekranSuresiGoster,
                onChanged: (v) async {
                  await db.ayarBayrak(AyarAnahtari.ekranSuresiGoster, v);
                  if (v && !await PlatformServisi.ornek.ekranSuresiIzniVar()) {
                    await PlatformServisi.ornek.ekranSuresiAyariniAc();
                  }
                },
              ),
            ),
          ],
          const PushKarti(),
          if (Ortam.hesapBagli) ...[
            const Baslik('iPhone widget\'ı'),
            const WidgetKoduKarti(),
          ],
          const Baslik('Hesap ve veriler'),
          Kutu(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Symbols.account_circle),
                  title: const Text('Hesap'),
                  subtitle: Text(
                    Ortam.hesapBagli ? 'Giriş, senkronizasyon ve çıkış' : 'Henüz bağlı değil. Uygulama bu cihazda tam çalışır; hesap ve oda sunucu kurulunca açılır.',
                  ),
                  trailing: const Icon(Symbols.chevron_right),
                  onTap: () => context.push('/hesap'),
                ),
                ListTile(
                  leading: const Icon(Symbols.download),
                  title: const Text('Verilerimi dışa aktar'),
                  subtitle: const Text(
                    'Tüm kayıtların tek bir JSON dosyası olarak. Yedek olarak sakla.',
                  ),
                  onTap: () => _disaAktar(context, ref),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Kızılelma · $sloganUst $sloganAlt',
              style: ikincil,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _disaAktar(BuildContext context, WidgetRef ref) async {
    final secim = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Verilerimi dışa aktar'),
        content: const Text(
          'Defterlerdeki fotoğraflar da eklensin mi? Fotoğraflar dosyayı büyütür.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Fotoğrafsız'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Fotoğraflarla'),
          ),
        ],
      ),
    );
    if (secim == null) return;
    try {
      await verileriDisaAktar(ref.read(veritabaniProvider), fotograflar: secim);
    } catch (_) {
      if (context.mounted) {
        bilgiVer(context, 'Dosya oluşturulamadı. Tekrar dene.');
      }
    }
  }
}
