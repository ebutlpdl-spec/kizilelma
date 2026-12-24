import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart' show Color;
import 'package:timezone/data/latest.dart' as tzveri;
import 'package:timezone/timezone.dart' as tz;

/// Sabit bildirim numaraları.
abstract final class BildirimNo {
  static const odakBitti = 1;
  static const molaBitti = 2;
  static const odaktanCikis = 3;
  static const sabahAlarmi = 4;

  /// Android: odak ya da mola sürerken kalıcı, canlı geri sayımlı bildirim.
  static const canliSayac = 5;

  /// Görev bildirimlerinin numaraları buradan başlar.
  static const gorevTabani = 1000;

  /// Görev hatırlatıcıları için kimlikten türetilen numara. Her telefonda ve
  /// her derlemede aynı çıkar (`hashCode` platforma göre değişir).
  static int gorev(String id) {
    var h = 7;
    for (final c in id.codeUnits) {
      h = (h * 31 + c) % 999983;
    }
    return gorevTabani + h;
  }
}

/// Bir görevin kurulacak hatırlatıcısı ya da alarmı.
class GorevBildirimi {
  const GorevBildirimi({
    required this.gorevId,
    required this.an,
    required this.baslik,
    required this.govde,
    this.alarm = false,
  });
  final String gorevId;
  final DateTime an;
  final String baslik;
  final String govde;
  final bool alarm;

  int get no => BildirimNo.gorev(gorevId);

  /// Sunucudaki bildirim kuyruğunda görevin anahtarı.
  String get anahtar => 'g:$gorevId';

  String get imza => '${an.millisecondsSinceEpoch}|$alarm|$baslik|$govde';
}

/// Bildirim kanalları (Android).
enum BildirimKanali { odak, hatirlatici, alarm }

/// Telefonun kendi yerel bildirimleri. Ücretli bildirim servisi yok.
/// Web'de zamanlanmış bildirim yok: sayfa açıkken zamanlayıcı kullanılır.
class BildirimServisi {
  BildirimServisi._();
  static final ornek = BildirimServisi._();

  final _eklenti = FlutterLocalNotificationsPlugin();
  final _webZamanlayicilar = <int, Timer>{};
  bool _hazir = false;

  /// Bildirim eylemi (ör. sabah alarmındaki "Kalktım") dinleyicisi.
  final eylemler = StreamController<NotificationResponse>.broadcast();

  /// Web'de zamanı gelen bildirim (sayfa açıkken ekranda uyarı için).
  final webUyari = StreamController<(String, String)>.broadcast();

  /// Web bildirimi: açıksa bildirimler sunucuya da yazılır, uygulama kapalıyken
  /// sunucu gönderir. Hesap ve izin varken uygulama bu iki işlevi bağlar.
  /// Görev hatırlatıcıları buradan geçmez; onların listesi sunucuyla topluca
  /// eşitlenir (`UzakGorevBildirimleri`).
  Future<void> Function(
    String anahtar,
    DateTime an,
    String baslik,
    String govde,
  )?
  uzakPlan;
  Future<void> Function(String anahtar)? uzakIptal;

  /// Sunucuya giden istekler sırayla gider: "sil" ve "kur" yer değiştirmesin.
  Future<void> _uzakSira = Future.value();

  void _uzakSil(String anahtar) {
    final f = uzakIptal;
    if (f != null) _uzakSira = _uzakSira.then((_) => f(anahtar));
  }

  /// Sunucuya planlanabilen sabit bildirimler. Önceki açılışta planlanmış
  /// olabilir; bu yüzden iptalde her zaman sunucudan da silinir.
  static const _uzakSabit = {
    BildirimNo.odakBitti,
    BildirimNo.molaBitti,
    BildirimNo.sabahAlarmi,
  };

  /// Kurulu görev bildirimleri: numara → içerik.
  final _gorevImzalari = <int, String>{};
  Future<void> _gorevSira = Future.value();

  /// Telefonda kurulu görev bildirimlerini [liste] ile aynı yapar: listede
  /// olmayan (silinen, yapılan, taşınan) kaldırılır, yeni ya da değişen
  /// kurulur. [hepsi] ise değişmeyenler de yeniden kurulur.
  Future<void> gorevleriEsitle(
    List<GorevBildirimi> liste, {
    bool hepsi = false,
  }) => _gorevSira = _gorevSira.then((_) async {
    if (!_hazir) return;
    try {
      final istenen = {for (final b in liste) b.no: b};
      final kurulu = {..._gorevImzalari.keys};
      if (!kIsWeb) {
        // Önceki açılışlardan kalanlar da görülsün.
        for (final b in await _eklenti.pendingNotificationRequests()) {
          if (b.id >= BildirimNo.gorevTabani) kurulu.add(b.id);
        }
      }
      for (final no in kurulu) {
        if (istenen.containsKey(no)) continue;
        await iptal(no);
        _gorevImzalari.remove(no);
      }
      for (final b in istenen.values) {
        if (!hepsi && _gorevImzalari[b.no] == b.imza) continue;
        await zamanla(
          no: b.no,
          baslik: b.baslik,
          govde: b.govde,
          an: b.an,
          kanal: b.alarm ? BildirimKanali.alarm : BildirimKanali.hatirlatici,
          uzakAnahtar: b.anahtar,
        );
        _gorevImzalari[b.no] = b.imza;
      }
    } catch (e) {
      debugPrint('Görev bildirimleri eşitlenemedi: $e');
    }
  });

  late final tz.Location istanbul;

  Future<void> baslat() async {
    if (_hazir) return;
    tzveri.initializeTimeZones();
    istanbul = tz.getLocation('Europe/Istanbul');
    try {
      await _eklenti.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
          web: WebInitializationSettings(),
        ),
        onDidReceiveNotificationResponse: eylemler.add,
      );
      final acilis = await _eklenti.getNotificationAppLaunchDetails();
      final yanit = acilis?.notificationResponse;
      if (acilis?.didNotificationLaunchApp == true && yanit != null) {
        // Uygulama bildirimle açıldıysa dinleyiciler kurulduktan sonra ilet.
        Future<void>.delayed(
          const Duration(seconds: 1),
          () => eylemler.add(yanit),
        );
      }
      _hazir = true;
    } catch (e) {
      debugPrint('Bildirim başlatılamadı: $e');
    }
  }

  bool get _android =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
  bool get _ios => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  /// İzin ister. Web'de sadece bir butona basıldıktan sonra çağrılmalı.
  Future<bool> izinIste({bool kesinAlarm = false}) async {
    try {
      if (_android) {
        final a = _eklenti
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final izin = await a?.requestNotificationsPermission() ?? false;
        if (kesinAlarm &&
            (await a?.canScheduleExactNotifications() ?? true) == false) {
          await a?.requestExactAlarmsPermission();
        }
        return izin;
      }
      if (_ios) {
        final i = _eklenti
            .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin
            >();
        return await i?.requestPermissions(alert: true, sound: true) ?? false;
      }
      if (kIsWeb) {
        final w = _eklenti
            .resolvePlatformSpecificImplementation<
              WebFlutterLocalNotificationsPlugin
            >();
        if (w == null) return false;
        if (w.permissionStatus == WebNotificationPermission.granted) {
          return true;
        }
        return await w.requestNotificationsPermission() ?? false;
      }
    } catch (e) {
      debugPrint('İzin istenemedi: $e');
    }
    return false;
  }

  NotificationDetails _ayrinti(
    BildirimKanali kanal, {
    List<AndroidNotificationAction>? eylem,
  }) {
    switch (kanal) {
      case BildirimKanali.odak:
        return NotificationDetails(
          android: AndroidNotificationDetails(
            'odak',
            'Odak modu',
            channelDescription: 'Odak ve mola bittiğinde',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
            vibrationPattern: Int64List.fromList([0, 400, 200, 400, 200, 600]),
            color: const Color(0xFFE5383B),
          ),
          iOS: const DarwinNotificationDetails(
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        );
      case BildirimKanali.hatirlatici:
        return const NotificationDetails(
          android: AndroidNotificationDetails(
            'hatirlatici',
            'Görev hatırlatıcıları',
            channelDescription: 'Takvimdeki görevler',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            color: Color(0xFFE5383B),
          ),
          iOS: DarwinNotificationDetails(),
        );
      case BildirimKanali.alarm:
        return NotificationDetails(
          android: AndroidNotificationDetails(
            'alarm',
            'Alarmlar',
            channelDescription: 'Görev alarmları ve sabah alarmı',
            importance: Importance.max,
            priority: Priority.max,
            category: AndroidNotificationCategory.alarm,
            fullScreenIntent: true,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            additionalFlags: Int32List.fromList([
              4,
            ]), // FLAG_INSISTENT: kapatılana kadar çalar
            vibrationPattern: Int64List.fromList([0, 800, 400, 800, 400, 800]),
            actions: eylem,
            color: const Color(0xFFE5383B),
          ),
          iOS: const DarwinNotificationDetails(
            interruptionLevel: InterruptionLevel.timeSensitive,
          ),
        );
    }
  }

  /// Belirli bir anda bildirim. Android'de kesin alarm (exact alarm) kullanılır.
  /// [uzakAnahtar] verilirse bildirim sunucuya ayrıca (toplu) yazılıyordur.
  Future<void> zamanla({
    required int no,
    required String baslik,
    required String govde,
    required DateTime an,
    BildirimKanali kanal = BildirimKanali.odak,
    List<AndroidNotificationAction>? eylem,
    String? yuk,
    String? uzakAnahtar,
  }) async {
    if (!_hazir) return;
    if (an.isBefore(DateTime.now())) return;
    if (kIsWeb) {
      _webZamanlayicilar.remove(no)?.cancel();
      final anahtar = uzakAnahtar ?? 'n$no';
      final plan = uzakPlan;
      if (plan != null && uzakAnahtar == null) {
        _uzakSira = _uzakSira.then((_) => plan(anahtar, an, baslik, govde));
      }
      _webZamanlayicilar[no] = Timer(an.difference(DateTime.now()), () {
        _webZamanlayicilar.remove(no);
        // iPhone, arka plandaki sayfanın zamanlayıcılarını dondurur; uygulamaya
        // dönünce geç çalışırlar. Bildirim o arada sunucudan geldiyse ikinci
        // kez gösterme.
        if (gecKaldiMi(an, DateTime.now()) && uzakIptal != null) return;
        // Sayfa açıkken bildirim burada gösterilir; sunucudan da gitmesin.
        _uzakSil(anahtar);
        webUyari.add((baslik, govde));
        goster(no: no, baslik: baslik, govde: govde, kanal: kanal);
      });
      return;
    }
    try {
      AndroidScheduleMode kip = AndroidScheduleMode.exactAllowWhileIdle;
      if (_android) {
        final a = _eklenti
            .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin
            >();
        final kesin = await a?.canScheduleExactNotifications() ?? false;
        if (kanal == BildirimKanali.alarm && kesin) {
          kip = AndroidScheduleMode.alarmClock;
        } else if (!kesin) {
          kip = AndroidScheduleMode.inexactAllowWhileIdle;
        }
      }
      await _eklenti.zonedSchedule(
        id: no,
        title: baslik,
        body: govde,
        scheduledDate: tz.TZDateTime.from(an, istanbul),
        notificationDetails: _ayrinti(kanal, eylem: eylem),
        androidScheduleMode: kip,
        payload: yuk,
      );
    } catch (e) {
      debugPrint('Bildirim zamanlanamadı: $e');
    }
  }

  Future<void> goster({
    required int no,
    required String baslik,
    required String govde,
    BildirimKanali kanal = BildirimKanali.odak,
  }) async {
    if (!_hazir) return;
    try {
      await _eklenti.show(
        id: no,
        title: baslik,
        body: govde,
        notificationDetails: _ayrinti(kanal),
      );
    } catch (e) {
      debugPrint('Bildirim gösterilemedi: $e');
    }
  }

  /// Android: bildirimde canlı geri sayım. Sayaç telefonun kendisinde
  /// işler; uygulama kapalıyken de akar. [bitis] boşsa sayaç durur
  /// (duraklatıldı) ve sadece metin gösterilir.
  /// [bitis] verilirse geri sayar; [baslangic] verilirse ileri sayar
  /// (serbest seans).
  Future<void> canliSayac({
    required String baslik,
    required String govde,
    DateTime? bitis,
    DateTime? baslangic,
  }) async {
    if (!_android || !_hazir) return;
    final an = bitis ?? baslangic;
    final kalanMs = bitis?.difference(DateTime.now()).inMilliseconds;
    if (kalanMs != null && kalanMs <= 0) {
      await iptal(BildirimNo.canliSayac);
      return;
    }
    try {
      await _eklenti.show(
        id: BildirimNo.canliSayac,
        title: baslik,
        body: govde,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'canli_sayac',
            'Süren odak',
            channelDescription: 'Odak ve mola sürerken kalan süre',
            importance: Importance.low,
            priority: Priority.low,
            category: AndroidNotificationCategory.stopwatch,
            ongoing: true,
            autoCancel: false,
            onlyAlertOnce: true,
            playSound: false,
            enableVibration: false,
            visibility: NotificationVisibility.public,
            color: const Color(0xFFE5383B),
            showWhen: an != null,
            when: an?.millisecondsSinceEpoch,
            usesChronometer: an != null,
            chronometerCountDown: bitis != null,
            // Süre dolunca kendiliğinden kalkar (bitiş bildirimi ayrıca gelir).
            timeoutAfter: kalanMs,
            // Android 16 ve sonrası: durum çubuğunda "canlı" gösterim.
            requestPromotedOngoing: true,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Canlı sayaç gösterilemedi: $e');
    }
  }

  Future<void> iptal(int no) async {
    _webZamanlayicilar.remove(no)?.cancel();
    if (_uzakSabit.contains(no)) _uzakSil('n$no');
    if (!_hazir) return;
    try {
      await _eklenti.cancel(id: no);
    } catch (_) {}
  }
}

/// Web zamanlayıcısı bildirim anından bu kadar geç çalıştıysa sayfa arka
/// planda dondurulmuştur; sunucu bildirimi o arada göndermiştir.
const webGecikmeSiniri = Duration(seconds: 45);

bool gecKaldiMi(DateTime an, DateTime simdi) =>
    simdi.difference(an) > webGecikmeSiniri;
