import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/core/hata_yakalayici.dart';

void main() {
  group('Takılma algılama', () {
    final t0 = DateTime(2026, 12, 25, 20);

    test('tek tük hata takılma sayılmaz', () {
      final s = HataSayaci();
      for (var i = 0; i < 14; i++) {
        expect(s.kaydet(t0.add(Duration(seconds: i * 10))), isFalse);
      }
    });

    test('her karede tekrarlayan hata takılma sayılır, bir kez bildirilir', () {
      final s = HataSayaci();
      var bildirim = 0;
      for (var i = 0; i < 60; i++) {
        if (s.kaydet(t0.add(Duration(milliseconds: i * 16)))) bildirim++;
      }
      expect(bildirim, 1);
    });
  });
}
