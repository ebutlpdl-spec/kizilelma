import 'package:flutter/services.dart';

/// Telefonda: titreşim + sistem sesi (bildirim de ayrıca çalar).
Future<void> uyariSesiCal() async {
  await HapticFeedback.heavyImpact();
  await SystemSound.play(SystemSoundType.alert);
}
