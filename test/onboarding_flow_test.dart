import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/database/app_database.dart';
import 'package:lua_ciclo/core/database/database_provider.dart';
import 'package:lua_ciclo/features/onboarding/onboarding_screen.dart';

void main() {
  testWidgets(
    'Onboarding muestra Objetivo antes de Periodos y permite Posparto en 2 pasos',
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
          child: const MaterialApp(home: OnboardingScreen()),
        ),
      );
      await tester.pumpAndSettle();

      // Paso 1: Bienvenida + aviso médico obligatorio
      expect(find.text('Paso 1 de 4 · 100 % privado en tu celular'), findsOneWidget);
      final continueBtn = find.widgetWithText(FilledButton, 'Continuar');
      expect(tester.widget<FilledButton>(continueBtn).onPressed, isNull);

      // Aceptar aviso médico habilita Continuar
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      expect(tester.widget<FilledButton>(continueBtn).onPressed, isNotNull);

      await tester.tap(continueBtn);
      await tester.pumpAndSettle();

      // Paso 2: Objetivo actual (incluyendo Posparto)
      expect(find.text('¿Cuál es tu objetivo actual?'), findsOneWidget);
      expect(find.text('Posparto y lactancia'), findsOneWidget);

      // Seleccionar Posparto reduce a 2 pasos (omite fechas de periodo y ciclo)
      await tester.scrollUntilVisible(
        find.text('Posparto y lactancia'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Posparto y lactancia'));
      await tester.pumpAndSettle();

      expect(find.text('Paso 2 de 2 · 100 % privado en tu celular'), findsOneWidget);
      expect(find.text('Empezar a usar Lúa'), findsOneWidget);
    },
  );
}
