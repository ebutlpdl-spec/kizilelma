import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Web'de: sayfa açıksa kısa bir uyarı sesi (titreşim yok).
Future<void> uyariSesiCal() async {
  try {
    final ctx = web.AudioContext();
    for (var i = 0; i < 3; i++) {
      final osc = ctx.createOscillator();
      final kazanc = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.value = 880;
      final bas = ctx.currentTime + i * 0.35;
      kazanc.gain.setValueAtTime(0.0001, bas);
      kazanc.gain.exponentialRampToValueAtTime(0.4, bas + 0.02);
      kazanc.gain.exponentialRampToValueAtTime(0.0001, bas + 0.3);
      osc.connect(kazanc);
      kazanc.connect(ctx.destination);
      osc.start(bas);
      osc.stop(bas + 0.32);
    }
    // Kısa süre sonra kapat
    Future<void>.delayed(const Duration(seconds: 2), () => ctx.close().toDart);
  } catch (_) {}
}
