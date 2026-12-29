import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/database/app_database.dart';
import 'package:lua_ciclo/core/database/database_provider.dart';
import 'package:lua_ciclo/features/wellness/cramps_relief_screen.dart';

void main() {
  Future<void> advanceSeconds(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
  }

  testWidgets('La respiración 4-7-8 se detiene sola al completar 4 ciclos',
      (tester) async {
    final db = AppDatabase.forTesting(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    await db.ensureDefaultProfile();
    addTearDown(() => db.close());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(db)],
        child: const MaterialApp(home: CrampsReliefScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Sesión guiada de 4 ciclos (≈ 1 min 16 s)'),
      findsOneWidget,
    );
    await tester.tap(find.text('Iniciar respiración 4-7-8'));
    await tester.pump();
    expect(find.text('Detener guía'), findsOneWidget);

    await advanceSeconds(tester, 19);
    expect(find.textContaining('Inhala suave por la nariz · Ciclo 2 de 4'),
        findsOneWidget);

    await advanceSeconds(tester, 57);
    expect(find.text('Ejercicio completado · 4 ciclos'), findsOneWidget);
    expect(find.text('Repetir respiración 4-7-8'), findsOneWidget);
    expect(find.text('Detener guía'), findsNothing);

    await tester.tap(find.text('Repetir respiración 4-7-8'));
    await tester.pump();
    expect(find.text('Detener guía'), findsOneWidget);
    await tester.tap(find.text('Detener guía'));
    await tester.pump();
    expect(find.text('Iniciar respiración 4-7-8'), findsOneWidget);
  });
}
