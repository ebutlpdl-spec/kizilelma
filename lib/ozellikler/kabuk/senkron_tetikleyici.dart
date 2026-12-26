import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../veri/durum_yayini.dart';
import '../../veri/hesap.dart';
import '../../veri/saglayicilar.dart';
import '../../veri/senkron.dart';
import '../../veri/uzak_depo.dart';
import '../takvim/gorev_bildirimleri.dart';
import 'push_baglayici.dart';

/// Giriş yapılmışsa senkronizasyonu arka planda çalıştırır:
/// - uygulama açılınca, öne gelince ve arkaya geçerken,
/// - yerel veritabanında değişiklik olunca (1 saniye bekleyip, toplu),
/// - aynı hesabın başka bir cihazı "değişiklik var" haberi verince (canlı
///   bağlantı; sadece uygulama öndeyken açık),
/// - açıkken 3 dakikada bir; canlı bağlantı kurulamadıysa 20 saniyede bir.
/// Ayrıca odada görünen anlık durumu (şu an çalışıyor, seriler) sunucuya yazar.
/// Hesap yoksa hiçbir şey yapmaz; uygulama tamamen yerel çalışır.
class SenkronTetikleyici extends ConsumerStatefulWidget {
  const SenkronTetikleyici({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SenkronTetikleyici> createState() => _SenkronTetikleyiciState();
}

class _SenkronTetikleyiciState extends ConsumerState<SenkronTetikleyici> {
  static const _degisiklikBeklemesi = Duration(seconds: 1);
  static const _haberBeklemesi = Duration(milliseconds: 200);
  static const _kapatmaBeklemesi = Duration(seconds: 5);
  static const _aralik = Duration(seconds: 20);
  static const _bagliAralik = Duration(minutes: 3);
  static const _durumBeklemesi = Duration(seconds: 3);

  Timer? _bekleme;
  Timer? _periyodik;
  Timer? _durumBekleme;
  StreamSubscription<Object?>? _degisiklik;
  AppLifecycleListener? _dinleyici;
  bool _calisiyor = false;
  bool _tekrarGerekli = false;
  String? _sonDurum;

  // Aynı hesabın diğer cihazlarıyla canlı bağlantı.
  CanliBaglanti? _canli;
  String? _canliKullanici;
  Timer? _canliKapatma;
  bool _canliBagli = false;
  bool _onde = true;
  Timer? _haberBekleme;
  DateTime? _sonHata;
  DateTime _sonTur = DateTime.fromMillisecondsSinceEpoch(0);

  // Sunucudaki görev bildirimleri: ilk başarılı turdan sonra eşitlenir.
  var _uzakBildirimler = UzakGorevBildirimleri();
  bool _ilkTurBitti = false;
  Timer? _bildirimBekleme;
  Future<void> _bildirimSira = Future.value();

  @override
  void initState() {
    super.initState();
    _dinleyici = AppLifecycleListener(
      onShow: () {
        _onde = true;
        _canliKapatma?.cancel();
        _canliAyarla();
      },
      onResume: () => calistir(),
      onHide: () {
        _onde = false;
        _degisiklikGonder();
        // Son değişikliğin haberi de gitsin diye bağlantı biraz sonra kapanır.
        _canliKapatma?.cancel();
        _canliKapatma = Timer(_kapatmaBeklemesi, _canliAyarla);
      },
    );
    // Yerel değişiklikleri dinle. Senkronun kendi yazdıkları da tetikler,
    // ama gönderilecek kayıt kalmadığı için sunucuya gidilmez.
    final db = ref.read(veritabaniProvider);
    _degisiklik = db.tableUpdates().listen((_) {
      _bekleme?.cancel();
      _bekleme = Timer(_degisiklikBeklemesi, _degisiklikGonder);
    });
    // Oturum açılışta zaten hazırsa bağlantı hemen kurulur.
    _canliAyarla();
    _periyodik = Timer.periodic(_aralik, (_) {
      if (!_onde) return;
      if (_canliBagli && DateTime.now().difference(_sonTur) < _bagliAralik) {
        return;
      }
      calistir();
    });
  }

  @override
  void dispose() {
    _bekleme?.cancel();
    _haberBekleme?.cancel();
    _canliKapatma?.cancel();
    _canli?.kapat();
    _periyodik?.cancel();
    _durumBekleme?.cancel();
    _bildirimBekleme?.cancel();
    _degisiklik?.cancel();
    _dinleyici?.dispose();
    super.dispose();
  }

  /// Bu cihazda gönderilmemiş değişiklik varsa hemen gönderir.
  Future<void> _degisiklikGonder() async {
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) return;
    // Son tur hata verdiyse periyodik tur dener; burada üst üste denenmez.
    if (_sonHata != null && DateTime.now().difference(_sonHata!) < _aralik) {
      return;
    }
    final db = ref.read(veritabaniProvider);
    if (await Senkron(db, depo).gonderilecekVar()) await calistir();
  }

  /// Canlı bağlantıyı uygulama öndeyken ve giriş yapılmışken açık tutar.
  void _canliAyarla() {
    final depo = ref.read(uzakDepoProvider);
    final kullanici = _onde ? depo?.kullaniciId : null;
    // Oturum yenilenince (aynı kullanıcı) açık bağlantı korunur.
    if (kullanici == _canliKullanici) return;
    _canli?.kapat();
    _canli = null;
    _canliBagli = false;
    _canliKullanici = kullanici;
    if (depo == null || kullanici == null) return;
    _canli = depo.canliBaglan(
      degisti: _haberGeldi,
      bagli: (b) {
        final yeni = b && !_canliBagli;
        _canliBagli = b;
        // Bağlantı kurulana kadar kaçan değişiklikler alınır.
        if (yeni) _haberGeldi();
      },
    );
  }

  void _haberGeldi() {
    if (!mounted) return;
    _haberBekleme?.cancel();
    _haberBekleme = Timer(_haberBeklemesi, calistir);
  }

  /// Bir senkron turu. Aynı anda iki tur çalışmaz; çalışırken istek gelirse
  /// tur bitince bir kez daha çalışır.
  Future<void> calistir() async {
    if (!mounted) return;
    final depo = ref.read(uzakDepoProvider);
    if (depo == null) return;
    if (_calisiyor) {
      _tekrarGerekli = true;
      return;
    }
    _calisiyor = true;
    final durum = ref.read(senkronDurumuProvider.notifier);
    try {
      do {
        _tekrarGerekli = false;
        final db = ref.read(veritabaniProvider);
        // Bu cihazdaki veriler başka bir hesaba aitse senkron yapılmaz;
        // seçim Hesap ekranında yapılır.
        final kayitli = await db.ayarOku(AyarAnahtari.kullaniciId);
        if (kayitli == null) {
          await Senkron(db, depo).ilkBaglanti();
          await db.ayarYaz(AyarAnahtari.kullaniciId, depo.kullaniciId);
        } else if (kayitli != depo.kullaniciId) {
          durum.hataVerdi(
            'Bu cihazdaki veriler başka bir hesaba ait. Hesap ekranından seçim yap.',
          );
          return;
        }
        durum.basladi();
        await Senkron(db, depo).calistir(gonderildi: () => _canli?.haberVer());
        _sonTur = DateTime.now();
        _sonHata = null;
        durum.bitti();
        _ilkTurBitti = true;
        await _bildirimleriGonder();
      } while (_tekrarGerekli && mounted);
    } catch (e) {
      _sonHata = DateTime.now();
      durum.hataVerdi(hataMetni(e));
    } finally {
      _calisiyor = false;
    }
  }

  /// Sunucudaki bekleyen görev bildirimlerini güncel takvimle eşitler.
  Future<void> _bildirimleriGonder() =>
      _bildirimSira = _bildirimSira.then((_) async {
        if (!mounted || !_ilkTurBitti) return;
        final depo = ref.read(uzakDepoProvider);
        if (depo == null) return;
        try {
          await _uzakBildirimler.gonder(
            ref.read(veritabaniProvider),
            depo,
            pushAcik: ref.read(ayarProvider).pushAcik,
          );
        } catch (e) {
          // İnternet yoksa bir sonraki turda tekrar denenir.
          debugPrint('Bildirimler eşitlenemedi: $e');
        }
      });

  void _durumGonder(Map<String, Object?> d) {
    _durumBekleme?.cancel();
    _durumBekleme = Timer(_durumBeklemesi, () async {
      final depo = ref.read(uzakDepoProvider);
      if (depo == null) return;
      final metin = jsonEncode(d);
      if (metin == _sonDurum) return;
      try {
        await depo.durumYaz({
          ...d,
          'guncellendi': DateTime.now().toUtc().toIso8601String(),
        });
        _sonDurum = metin;
      } catch (_) {
        // İnternet yoksa bir sonraki değişiklikte tekrar denenir.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Web bildirimi: izin ve hesap varken zamanlanan bildirimler sunucuya da yazılır.
    pushBaglantisiniAyarla(
      ref.watch(uzakDepoProvider),
      ref.watch(ayarlarProvider).value?.pushAcik ?? false,
    );
    // Giriş yapılınca hemen bir tur; çıkışta durum sıfırlanır.
    ref.listen(uzakDepoProvider, (once, simdi) {
      _sonDurum = null;
      _uzakBildirimler = UzakGorevBildirimleri();
      _ilkTurBitti = false;
      _canliAyarla();
      if (simdi != null) {
        calistir();
        _durumGonder(ref.read(odaDurumuProvider));
      }
    });
    // Görev silinince uygulama hemen kapatılabilir; senkronu beklemeden gönder.
    ref.listen(bildirimliGorevlerProvider, (_, _) {
      _bildirimBekleme?.cancel();
      _bildirimBekleme = Timer(
        const Duration(milliseconds: 500),
        _bildirimleriGonder,
      );
    });
    ref.listen(ayarProvider.select((a) => a.pushAcik), (_, _) {
      _bildirimleriGonder();
    });
    ref.listen(senkronIstegiProvider, (_, _) => calistir());
    ref.listen(odaDurumuProvider, (_, d) {
      if (ref.read(uzakDepoProvider) != null) _durumGonder(d);
    });
    return widget.child;
  }
}
