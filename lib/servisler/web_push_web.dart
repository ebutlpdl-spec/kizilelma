import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'web_push_tip.dart';

bool get _destekVar =>
    globalContext.has('Notification') &&
    globalContext.has('PushManager') &&
    (web.window.navigator as JSObject).has('serviceWorker');

bool get _iphone {
  final ua = web.window.navigator.userAgent;
  return ua.contains('iPhone') ||
      ua.contains('iPad') ||
      (ua.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1);
}

bool get _anaEkrandaMi {
  if (web.window.matchMedia('(display-mode: standalone)').matches) return true;
  return (web.window.navigator as JSObject)['standalone'].dartify() == true;
}

Uint8List _base64urlBayt(String s) {
  var d = s.replaceAll('-', '+').replaceAll('_', '/');
  while (d.length % 4 != 0) {
    d += '=';
  }
  return base64.decode(d);
}

String _base64urlYaz(Uint8List b) => base64Url.encode(b).replaceAll('=', '');

/// Kayıtlı service worker'ı bulur; yoksa kaydeder.
Future<web.ServiceWorkerRegistration?> _kayit() async {
  final kap = web.window.navigator.serviceWorker;
  final kayitli = await kap.getRegistration().toDart;
  if (kayitli != null) return kayitli;
  try {
    return await kap.register('kizilelma_sw.js'.toJS).toDart;
  } catch (_) {
    return null;
  }
}

Future<PushDurumu> pushDurumu() async {
  if (!_destekVar) {
    return _iphone && !_anaEkrandaMi
        ? PushDurumu.anaEkranaEkle
        : PushDurumu.desteklenmiyor;
  }
  switch (web.Notification.permission) {
    case 'denied':
      return PushDurumu.izinVerilmedi;
    case 'default':
      return PushDurumu.izinGerek;
  }
  try {
    final k = await _kayit();
    final abone = await k?.pushManager.getSubscription().toDart;
    return abone == null ? PushDurumu.kapali : PushDurumu.acik;
  } catch (_) {
    return PushDurumu.kapali;
  }
}

/// İzin ister. iPhone bunu sadece dokunuşun hemen ardından kabul eder; bu yüzden
/// düğmeye basılınca başka bir şey beklemeden ilk iş bu çağrılmalı.
Future<bool> pushIzinIste() async {
  if (!_destekVar) return false;
  if (web.Notification.permission == 'granted') return true;
  final izin = (await web.Notification.requestPermission().toDart).toDart;
  return izin == 'granted';
}

Future<PushAbonelik?> pushAboneOl(String vapidAnahtari) async {
  if (!_destekVar || web.Notification.permission != 'granted') return null;
  final k = await web.window.navigator.serviceWorker.ready.toDart;
  final abone =
      await k.pushManager.getSubscription().toDart ??
      await k.pushManager
          .subscribe(
            web.PushSubscriptionOptionsInit(
              userVisibleOnly: true,
              applicationServerKey: _base64urlBayt(vapidAnahtari).toJS,
            ),
          )
          .toDart;
  final p = abone.getKey('p256dh');
  final a = abone.getKey('auth');
  if (p == null || a == null) return null;
  return PushAbonelik(
    abone.endpoint,
    _base64urlYaz(p.toDart.asUint8List()),
    _base64urlYaz(a.toDart.asUint8List()),
  );
}

Future<String?> pushMevcutAdres() async {
  if (!_destekVar) return null;
  try {
    final k = await _kayit();
    return (await k?.pushManager.getSubscription().toDart)?.endpoint;
  } catch (_) {
    return null;
  }
}

Future<String?> pushVazgec() async {
  if (!_destekVar) return null;
  try {
    final k = await _kayit();
    final abone = await k?.pushManager.getSubscription().toDart;
    if (abone == null) return null;
    final adres = abone.endpoint;
    await abone.unsubscribe().toDart;
    return adres;
  } catch (_) {
    return null;
  }
}
