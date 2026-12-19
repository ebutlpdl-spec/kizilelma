import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/bicim.dart';
import '../../core/dersler.dart';
import '../../core/renkler.dart';
import '../../core/tema.dart';
import '../../servisler/odak_servisi.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../ortak/bilesenler.dart';
import 'oda_islemleri.dart';

/// Arkadaş odası: haftalık çalışma süresine göre sıralama, seriler,
/// şu an çalışanlar ve birlikte seans.
class OdaEkrani extends ConsumerWidget {
  const OdaEkrani({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final depo = ref.watch(odaDeposuProvider);
    final Widget govde;
    var menu = false;
    if (!supabaseHazir) {
      govde = const BosDurum(
        ikon: Symbols.groups,
        baslik: 'Oda henüz bağlı değil',
        aciklama:
            'Arkadaş odası için sunucu (Supabase) gerekiyor; kurulum rehberinin 5. bölümü bunu anlatıyor. '
            'Uygulamanın geri kalanı bu cihazda tam çalışır.',
      );
    } else if (depo == null) {
      govde = BosDurum(
        ikon: Symbols.groups,
        baslik: 'Odaya katılmak için giriş yap',
        aciklama:
            'Odada arkadaşların sadece çalışma süreni, serilerini ve şu an çalışıp çalışmadığını görür. '
            'Soru sayıların, netlerin ve notların gizli kalır.',
        buton: FilledButton.icon(
          onPressed: () => context.push('/hesap'),
          icon: const Icon(Symbols.login),
          label: const Text('Giriş yap'),
        ),
      );
    } else {
      final odalar = ref.watch(odalarimProvider);
      govde = switch (odalar) {
        AsyncData(:final value) when value.isEmpty => const _OdaYok(),
        AsyncData(:final value) => _OdaGorunumu(odalar: value),
        AsyncError(:final error) => _Hata(
          metin: hataMetni(error),
          yenile: () => ref.invalidate(odalarimProvider),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      };
      menu = odalar.value?.isNotEmpty ?? false;
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Oda'),
        actions: [
          if (menu)
            PopupMenuButton<String>(
              tooltip: 'Oda işlemleri',
              icon: const Icon(Symbols.more_vert),
              onSelected: (s) => switch (s) {
                'kur' => odaKur(context, ref),
                'katil' => odayaKatil(context, ref),
                _ => null,
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'kur', child: Text('Yeni oda kur')),
                PopupMenuItem(value: 'katil', child: Text('Koda katıl')),
              ],
            ),
        ],
      ),
      body: govde,
    );
  }
}

class _Hata extends StatelessWidget {
  const _Hata({required this.metin, required this.yenile});
  final String metin;
  final VoidCallback yenile;

  @override
  Widget build(BuildContext context) => BosDurum(
    ikon: Symbols.cloud_off,
    baslik: 'Oda yüklenemedi',
    aciklama: metin,
    buton: OutlinedButton.icon(
      onPressed: yenile,
      icon: const Icon(Symbols.refresh),
      label: const Text('Tekrar dene'),
    ),
  );
}

// ------------------------------------------------------- ODA KUR / KATIL

Future<void> odaKur(BuildContext context, WidgetRef ref) async {
  final k = TextEditingController();
  final ad = await showDialog<String>(
    context: context,
    builder: (c) => AlertDialog(
      title: const Text('Yeni oda kur'),
      content: TextField(
        controller: k,
        autofocus: true,
        maxLength: 40,
        decoration: const InputDecoration(
          labelText: 'Odanın adı',
          hintText: 'Örnek: 12-A çalışma',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, k.text.trim()),
          child: const Text('Kur'),
        ),
      ],
    ),
  );
  k.dispose();
  if (ad == null) return;
  final depo = ref.read(odaDeposuProvider);
  if (depo == null) return;
  try {
    final oda = await depo.kur(ad);
    await ref.read(veritabaniProvider).ayarYaz(AyarAnahtari.sonOda, oda.id);
    ref.invalidate(odalarimProvider);
    if (context.mounted) {
      bilgiVer(context, 'Oda kuruldu. Davet kodu: ${oda.kod}');
    }
  } catch (e) {
    if (context.mounted) bilgiVer(context, hataMetni(e));
  }
}

Future<void> odayaKatil(BuildContext context, WidgetRef ref) async {
  final kod = await showDialog<String>(
    context: context,
    builder: (_) => const _KodPenceresi(),
  );
  if (kod == null) return;
  final depo = ref.read(odaDeposuProvider);
  if (depo == null) return;
  try {
    final id = await depo.katil(kod);
    await ref.read(veritabaniProvider).ayarYaz(AyarAnahtari.sonOda, id);
    ref.invalidate(odalarimProvider);
    if (context.mounted) bilgiVer(context, 'Odaya katıldın.');
  } catch (e) {
    if (context.mounted) bilgiVer(context, hataMetni(e));
  }
}

class _KodPenceresi extends StatefulWidget {
  const _KodPenceresi();

  @override
  State<_KodPenceresi> createState() => _KodPenceresiState();
}

class _KodPenceresiState extends State<_KodPenceresi> {
  final _k = TextEditingController();
  String? _hata;

  @override
  void dispose() {
    _k.dispose();
    super.dispose();
  }

  void _gonder() {
    final kod = kodDuzelt(_k.text);
    if (!kodGecerli(kod)) {
      setState(() => _hata = 'Kod 6 harf ya da rakam olmalı.');
      return;
    }
    Navigator.pop(context, kod);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Koda katıl'),
    content: TextField(
      controller: _k,
      autofocus: true,
      maxLength: 6,
      textCapitalization: TextCapitalization.characters,
      autocorrect: false,
      style: context.yazi.headlineSmall?.copyWith(letterSpacing: 4),
      decoration: InputDecoration(
        labelText: 'Davet kodu',
        hintText: 'ABC123',
        errorText: _hata,
      ),
      onSubmitted: (_) => _gonder(),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Vazgeç'),
      ),
      FilledButton(onPressed: _gonder, child: const Text('Katıl')),
    ],
  );
}

class _OdaYok extends ConsumerWidget {
  const _OdaYok();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ikincil = context.yazi.bodyMedium?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Kutu(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Henüz bir odada değilsin', style: context.yazi.titleMedium),
              const SizedBox(height: 8),
              Text(
                'Bir oda kur ve davet kodunu arkadaşlarına gönder ya da arkadaşının kodunu girip katıl. '
                'Bir odada en fazla 20 kişi olur.',
                style: ikincil,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => odaKur(context, ref),
                icon: const Icon(Symbols.add),
                label: const Text('Oda kur'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => odayaKatil(context, ref),
                icon: const Icon(Symbols.key),
                label: const Text('Koda katıl'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
        const _Gizlilik(),
      ],
    );
  }
}

class _Gizlilik extends StatelessWidget {
  const _Gizlilik();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(8, 16, 8, 24),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Symbols.lock, size: 18, color: context.renk.onSurfaceVariant),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Sıralamada odak modunda ölçülen ve elle eklenen süre sayılır. Soru sayıları ve netler gizli.',
            style: context.yazi.bodySmall?.copyWith(
              color: context.renk.onSurfaceVariant,
            ),
          ),
        ),
      ],
    ),
  );
}

// ------------------------------------------------------------ ODA GÖRÜNÜMÜ

class _OdaGorunumu extends ConsumerStatefulWidget {
  const _OdaGorunumu({required this.odalar});
  final List<Oda> odalar;

  @override
  ConsumerState<_OdaGorunumu> createState() => _OdaGorunumuState();
}

class _OdaGorunumuState extends ConsumerState<_OdaGorunumu> {
  static const _yenilemeAraligi = Duration(seconds: 60);

  ValueListenable<TickerModeData>? _sekmeAcik;
  AppLifecycleListener? _yasam;
  bool _uygulamaOnde = true;

  // Canlı dinleme (Realtime) sadece oda sekmesi açıkken ve uygulama öndeyken.
  String? _dinlenenOda;
  void Function()? _dinlemeyiKapat;
  Timer? _yenileme;

  @override
  void initState() {
    super.initState();
    _yasam = AppLifecycleListener(
      onShow: () {
        _uygulamaOnde = true;
        _yenile();
        _dinlemeyiAyarla();
      },
      onHide: () {
        _uygulamaOnde = false;
        _dinlemeyiAyarla();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Alt menüde başka sekmeye geçilince bu sekme kapanmaz, gizlenir;
    // gizliyken TickerMode kapalıdır.
    final n = TickerMode.getValuesNotifier(context);
    if (n != _sekmeAcik) {
      _sekmeAcik?.removeListener(_sekmeDegisti);
      _sekmeAcik = n..addListener(_sekmeDegisti);
    }
  }

  void _sekmeDegisti() {
    if (_sekmeAcik?.value.enabled ?? false) {
      // Kendi son seansın sunucuya gitmemişse önce gönderilsin;
      // senkron bitince tablo yeniden yüklenir. (Sekme değişimi ekran
      // kurulurken bildirilebilir; istek bir sonraki karede yapılır.)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) ref.read(senkronIstegiProvider.notifier).iste();
      });
      _yenile();
    }
    _dinlemeyiAyarla();
  }

  @override
  void dispose() {
    _sekmeAcik?.removeListener(_sekmeDegisti);
    _yasam?.dispose();
    _dinlemeyiKapat?.call();
    _yenileme?.cancel();
    super.dispose();
  }

  Oda _seciliOda() {
    final id = ref.read(ayarProvider).metin(AyarAnahtari.sonOda);
    return widget.odalar.firstWhere(
      (o) => o.id == id,
      orElse: () => widget.odalar.first,
    );
  }

  void _dinlemeyiAyarla() {
    if (!mounted) return;
    final acik = (_sekmeAcik?.value.enabled ?? true) && _uygulamaOnde;
    final oda = acik ? _seciliOda().id : null;
    if (oda == _dinlenenOda) return;
    _dinlemeyiKapat?.call();
    _dinlemeyiKapat = null;
    _yenileme?.cancel();
    _yenileme = null;
    _dinlenenOda = oda;
    final depo = ref.read(odaDeposuProvider);
    if (oda == null || depo == null) return;
    try {
      _dinlemeyiKapat = depo.dinle(oda, () {
        if (mounted) ref.invalidate(ortakSeanslarProvider(oda));
      });
    } catch (_) {
      // Canlı dinleme açılamazsa dakikalık yenileme yeter.
    }
    _yenileme = Timer.periodic(_yenilemeAraligi, (_) => _yenile());
  }

  void _yenile() {
    if (!mounted) return;
    final oda = _seciliOda().id;
    ref.invalidate(odaTablosuProvider(oda));
    ref.invalidate(ortakSeanslarProvider(oda));
  }

  Future<void> _ayril(Oda oda) async {
    final evet = await onayIste(
      context,
      'Odadan ayrıl',
      '"${oda.ad}" odasından ayrılırsın. Tekrar katılmak için davet kodu gerekir. '
          'Odada kimse kalmazsa oda silinir.',
      evet: 'Ayrıl',
    );
    if (!evet || !mounted) return;
    try {
      await ref.read(odaDeposuProvider)?.ayril(oda.id);
      await ref.read(veritabaniProvider).ayarSil(AyarAnahtari.sonOda);
      ref.invalidate(odalarimProvider);
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    }
  }

  Future<void> _ortakBaslat(Oda oda) async {
    final odak = ref.read(odakProvider);
    if (odak.hesap != null) {
      bilgiVer(context, 'Önce süren odak seansını bitir.');
      return;
    }
    final ayar = ref.read(ayarProvider);
    final secim = await showModalBottomSheet<(int, String?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _OrtakSeansFormu(varsayilanDk: ayar.odakDk.clamp(5, 240)),
    );
    if (secim == null || !mounted) return;
    final depo = ref.read(odaDeposuProvider);
    if (depo == null) return;
    try {
      final id = await depo.ortakSeansBaslat(oda.id, secim.$1, secim.$2);
      await ref
          .read(odakProvider.notifier)
          .baslat(
            odakDk: secim.$1,
            molaDk: ayar.molaDk,
            ders: secim.$2,
            ortakSeansId: id,
          );
      ref.invalidate(ortakSeanslarProvider(oda.id));
      if (mounted) context.push('/odak');
    } catch (e) {
      if (mounted) bilgiVer(context, hataMetni(e));
    }
  }

  Future<void> _katil(OrtakSeans s) async {
    final odak = ref.read(odakProvider);
    if (odak.hesap != null) {
      bilgiVer(context, 'Önce süren odak seansını bitir.');
      return;
    }
    final kalanSn = s.bitis.difference(DateTime.now()).inSeconds;
    if (kalanSn < 60) {
      bilgiVer(context, 'Bu seans bitmek üzere.');
      return;
    }
    // Herkes aynı anda bitirsin diye süre, seansın bitişine göre ayarlanır.
    await ref
        .read(odakProvider.notifier)
        .baslat(
          odakDk: (kalanSn / 60).ceil(),
          planSn: kalanSn,
          molaDk: ref.read(ayarProvider).molaDk,
          ortakSeansId: s.id,
        );
    if (mounted) context.push('/odak');
  }

  @override
  Widget build(BuildContext context) {
    // Seçili oda değişince dinleme yeniden kurulur.
    ref.listen(
      ayarProvider.select((a) => a.metin(AyarAnahtari.sonOda)),
      (_, _) => _dinlemeyiAyarla(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) => _dinlemeyiAyarla());
    // Her başarılı senkrondan sonra (oda ekranı açıksa) tablo yenilenir:
    // biten seansın süresi beklemeden görünür.
    ref.listen(senkronDurumuProvider.select((d) => d.sonBasari), (_, _) {
      if (_dinlenenOda != null) _yenile();
    });
    final senkronHatasi = ref.watch(
      senkronDurumuProvider.select((d) => d.hata),
    );

    ref.watch(ayarProvider.select((a) => a.metin(AyarAnahtari.sonOda)));
    final oda = _seciliOda();
    final tablo = ref.watch(odaTablosuProvider(oda.id));
    final seanslar = ref.watch(ortakSeanslarProvider(oda.id)).value ?? const [];
    final odak = ref.watch(odakProvider);
    final simdi = DateTime.now();
    final suren = seanslar.where((s) => s.suren(simdi)).toList();
    final benimId = ref.read(odaDeposuProvider)?.kullaniciId;

    final uyeler = tablo.value ?? const <OdaUyesi>[];
    final siralar = siraNumaralari(uyeler);

    return RefreshIndicator(
      onRefresh: () async {
        ref.read(senkronIstegiProvider.notifier).iste();
        ref.invalidate(odalarimProvider);
        _yenile();
        await ref
            .read(odaTablosuProvider(oda.id).future)
            .catchError((_) => const <OdaUyesi>[]);
      },
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        // Başlık bölümü + üyeler + alt bilgi
        itemCount: 1 + (uyeler.isEmpty ? 1 : uyeler.length) + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.odalar.length > 1) ...[
                  SecimCipleri<Oda>(
                    secenekler: widget.odalar,
                    secili: oda,
                    yazi: (o) => o.ad,
                    secildi: (o) => ref
                        .read(veritabaniProvider)
                        .ayarYaz(AyarAnahtari.sonOda, o.id),
                  ),
                  const SizedBox(height: 8),
                ],
                _OdaBasligi(oda: oda, ayril: () => _ayril(oda)),
                if (senkronHatasi != null)
                  _SenkronUyarisi(
                    hata: senkronHatasi,
                    tekrar: () =>
                        ref.read(senkronIstegiProvider.notifier).iste(),
                  ),
                for (final s in suren)
                  _OrtakSeansKarti(
                    seans: s,
                    simdi: simdi,
                    benim: s.baslatan == benimId,
                    katildim: odak.ortakSeansId == s.id && odak.hesap != null,
                    katil: () => _katil(s),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => _ortakBaslat(oda),
                  icon: const Icon(Symbols.group_add),
                  label: const Text('Birlikte seans başlat'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
                const Baslik('Bu hafta'),
              ],
            );
          }
          final son = 1 + (uyeler.isEmpty ? 1 : uyeler.length);
          if (i == son) return const _Gizlilik();
          if (uyeler.isEmpty) {
            return switch (tablo) {
              AsyncError(:final error) => _Hata(
                metin: hataMetni(error),
                yenile: _yenile,
              ),
              _ => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
            };
          }
          return _UyeSatiri(uye: uyeler[i - 1], sira: siralar[i - 1]);
        },
      ),
    );
  }
}

class _OdaBasligi extends StatelessWidget {
  const _OdaBasligi({required this.oda, required this.ayril});
  final Oda oda;
  final VoidCallback ayril;

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    return Kutu(
      padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  oda.ad,
                  style: context.yazi.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text('Davet kodu', style: ikincil),
                SelectableText(
                  oda.kod,
                  style: context.yazi.headlineSmall?.copyWith(letterSpacing: 3),
                ),
                Text('${oda.uyeSayisi} / 20 kişi', style: ikincil),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Kodu kopyala',
            icon: const Icon(Symbols.content_copy),
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: oda.kod));
              if (context.mounted) bilgiVer(context, 'Kod kopyalandı.');
            },
          ),
          IconButton(
            tooltip: 'Kodu paylaş',
            icon: const Icon(Symbols.share),
            onPressed: () => SharePlus.instance.share(
              ShareParams(
                text:
                    'Kızılelma odama katıl: uygulamada Oda > Koda katıl, kod: ${oda.kod}',
              ),
            ),
          ),
          PopupMenuButton<String>(
            tooltip: 'Bu oda',
            icon: const Icon(Symbols.more_vert),
            onSelected: (_) => ayril(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ayril', child: Text('Odadan ayrıl')),
            ],
          ),
        ],
      ),
    );
  }
}

class _OrtakSeansKarti extends StatelessWidget {
  const _OrtakSeansKarti({
    required this.seans,
    required this.simdi,
    required this.benim,
    required this.katildim,
    required this.katil,
  });
  final OrtakSeans seans;
  final DateTime simdi;
  final bool benim;
  final bool katildim;
  final VoidCallback katil;

  @override
  Widget build(BuildContext context) {
    final kalan = seans.kalanDk(simdi);
    final ders = seans.ders == null ? '' : '${seans.ders} · ';
    final baslik = benim
        ? 'Birlikte seans başlattın · ${seans.sureDk} dk'
        : '${seans.baslatanAd} birlikte seans başlattı · ${seans.sureDk} dk';
    return Kutu(
      renk: Renkler.mavi.withValues(alpha: context.koyuMu ? 0.22 : 0.08),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Row(
        children: [
          Icon(Symbols.groups, color: context.renk.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: context.yazi.bodyLarge),
                Text(
                  '$ders$kalan dk kaldı',
                  style: context.yazi.bodySmall?.copyWith(
                    color: context.renk.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (katildim || benim)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                katildim ? 'Katıldın' : '',
                style: context.yazi.labelLarge,
              ),
            )
          else
            FilledButton(onPressed: katil, child: const Text('Katıl')),
        ],
      ),
    );
  }
}

class _UyeSatiri extends StatelessWidget {
  const _UyeSatiri({required this.uye, required this.sira});
  final OdaUyesi uye;
  final int sira;

  @override
  Widget build(BuildContext context) {
    final ikincil = context.yazi.bodySmall?.copyWith(
      color: context.renk.onSurfaceVariant,
    );
    final yesil = context.koyuMu ? const Color(0xFF51CF66) : Renkler.yesil;
    final ogeler = <Widget>[
      _Ozellik(ikon: Symbols.today, metin: 'Bugün ${sureYaz(uye.bugunDk)}'),
      _Ozellik(
        ikon: Symbols.local_fire_department,
        metin: '${uye.calismaSerisi} gün',
        ipucu: 'Çalışma serisi',
      ),
      _Ozellik(
        ikon: Symbols.bedtime,
        metin: '${uye.uykuSerisi} gün',
        ipucu: 'Uyku serisi',
      ),
      if (uye.hedefeUlasti)
        _Ozellik(ikon: Symbols.check_circle, metin: 'Hedef tamam', renk: yesil)
      else
        const _Ozellik(
          ikon: Symbols.radio_button_unchecked,
          metin: 'Hedef henüz değil',
        ),
      if (uye.cikisSayisi != null)
        _Ozellik(
          ikon: Symbols.move_up,
          metin: '${uye.cikisSayisi} çıkış',
          ipucu: 'Bugün odaktan çıkış',
        ),
      if (uye.sonDenemeNet != null)
        _Ozellik(
          ikon: Symbols.assignment,
          metin: 'Son deneme ${netYaz(uye.sonDenemeNet!)}',
        ),
    ];
    return Kutu(
      renk: uye.ben
          ? context.renk.primary.withValues(alpha: context.koyuMu ? 0.14 : 0.05)
          : null,
      padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Text(
              '$sira',
              textAlign: TextAlign.center,
              style: context.yazi.titleLarge,
              semanticsLabel: '$sira. sıra',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        uye.ben ? '${uye.ad} (sen)' : uye.ad,
                        style: context.yazi.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          sureYaz(uye.haftaDk),
                          style: context.yazi.titleMedium,
                        ),
                        Text('bu hafta', style: ikincil),
                      ],
                    ),
                  ],
                ),
                if (uye.calisiyor) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: yesil,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          calisiyorMetni(uye.calisiyorDers!, uye.calisiyorDk),
                          style: context.yazi.bodyMedium?.copyWith(
                            color: context.koyuMu
                                ? yesil
                                : Color.lerp(Renkler.yesil, Colors.black, 0.15),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 6),
                Wrap(spacing: 12, runSpacing: 4, children: ogeler),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ozellik extends StatelessWidget {
  const _Ozellik({
    required this.ikon,
    required this.metin,
    this.renk,
    this.ipucu,
  });
  final IconData ikon;
  final String metin;
  final Color? renk;
  final String? ipucu;

  @override
  Widget build(BuildContext context) {
    final r = renk ?? context.renk.onSurfaceVariant;
    final w = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(ikon, size: 16, color: r),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            metin,
            style: context.yazi.bodySmall?.copyWith(
              color: renk == null ? null : r,
            ),
          ),
        ),
      ],
    );
    return ipucu == null ? w : Tooltip(message: ipucu, child: w);
  }
}

/// Birlikte seans: süre ve (isteğe bağlı) ders.
class _OrtakSeansFormu extends StatefulWidget {
  const _OrtakSeansFormu({required this.varsayilanDk});
  final int varsayilanDk;

  @override
  State<_OrtakSeansFormu> createState() => _OrtakSeansFormuState();
}

class _OrtakSeansFormuState extends State<_OrtakSeansFormu> {
  late int _dk = (widget.varsayilanDk ~/ 5 * 5).clamp(5, 240);
  String? _ders;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      0,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Birlikte seans başlat', style: context.yazi.titleLarge),
        const SizedBox(height: 4),
        Text(
          'Odadakiler "Katıl"a dokunup aynı anda bitecek şekilde seansa girer.',
          style: context.yazi.bodyMedium?.copyWith(
            color: context.renk.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        SayiGirici(
          etiket: 'Süre',
          deger: _dk,
          adim: 5,
          enAz: 5,
          enCok: 240,
          birim: 'dk',
          degisti: (v) => setState(() => _dk = v),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String?>(
          initialValue: _ders,
          decoration: const InputDecoration(labelText: 'Ders (isteğe bağlı)'),
          items: [
            const DropdownMenuItem(value: null, child: Text('Ders seçme')),
            for (final d in tumDersler())
              DropdownMenuItem(value: d, child: Text(d)),
          ],
          onChanged: (v) => setState(() => _ders = v),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: () => Navigator.pop(context, (_dk, _ders)),
          icon: const Icon(Symbols.play_arrow),
          label: const Text('Başlat'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
        ),
      ],
    ),
  );
}

/// Senkron hata verdiyse: kendi süren odaya gitmemiş olabilir.
class _SenkronUyarisi extends StatelessWidget {
  const _SenkronUyarisi({required this.hata, required this.tekrar});
  final String hata;
  final VoidCallback tekrar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Kutu(
        renk: Renkler.turuncu.withValues(alpha: 0.08),
        child: Row(
          children: [
            const Icon(Symbols.sync_problem, color: Renkler.turuncu),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Kayıtların sunucuya gönderilemedi, süren odada eksik '
                'görünebilir. Sebep: $hata',
                style: context.yazi.bodySmall,
              ),
            ),
            TextButton(onPressed: tekrar, child: const Text('Tekrar dene')),
          ],
        ),
      ),
    );
  }
}
