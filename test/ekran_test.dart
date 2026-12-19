import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:material_ui/material_ui.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kizilelma/uygulama.dart';
import 'package:kizilelma/veri/saglayicilar.dart';
import 'package:kizilelma/veri/veritabani.dart';

/// Uygulamayı bellek içi veritabanıyla açar.
Future<Veritabani> uygulamayiAc(WidgetTester t) async {
  final db = Veritabani(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  await t.binding.setSurfaceSize(const Size(390, 844));
  await t.pumpWidget(
    ProviderScope(
      overrides: [veritabaniProvider.overrideWithValue(db)],
      child: const KizilelmaUygulamasi(),
    ),
  );
  await t.pump(const Duration(milliseconds: 800));
  await t.pump(const Duration(milliseconds: 800));
  return db;
}

Future<void> kapat(WidgetTester t, Veritabani db) async {
  await t.pumpWidget(const SizedBox());
  await db.close();
  await t.pump(const Duration(seconds: 1));
}

void main() {
  testWidgets('Açılış sonrası ana sayfa açılır', (t) async {
    final db = await uygulamayiAc(t);
    expect(find.text('Bugün'), findsOneWidget);
    expect(find.textContaining("YKS'ye kalan"), findsOneWidget);
    await t.scrollUntilVisible(
      find.text('Odak seansı başlat'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Odak seansı başlat'), findsOneWidget);
    await kapat(t, db);
  });
}
