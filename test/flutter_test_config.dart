import 'dart:async';

import 'package:kizilelma/ozellikler/ana_sayfa/gunluk_hedef.dart';

/// Bütün testlerden önce çalışır. Günün ilk açılışında çıkan hedef penceresi
/// diğer ekran testlerinde dokunmaları engellemesin diye kapalı; kendi
/// testinde (gunluk_hedef_ekran_test.dart) açılır.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  GunlukHedefSorucu.etkin = false;
  await testMain();
}
