import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/servisler/bildirim_servisi.dart';

void main() {
  // iPhone'da arka plandan dönünce geç çalışan zamanlayıcı, sunucudan zaten
  // gelmiş bildirimi ikinci kez göstermemeli.
  group('Web bildirimi gecikme kontrolü', () {
    final an = DateTime(2026, 12, 20, 21, 0);

    test('zamanında çalışan zamanlayıcı geç sayılmaz', () {
      expect(gecKaldiMi(an, an), isFalse);
      expect(gecKaldiMi(an, an.add(const Duration(seconds: 2))), isFalse);
    });

    test('dakikalar sonra çalışan zamanlayıcı geç sayılır', () {
      expect(gecKaldiMi(an, an.add(const Duration(minutes: 1))), isTrue);
      expect(gecKaldiMi(an, an.add(const Duration(hours: 3))), isTrue);
    });
  });
}
