import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/constants/app_config.dart';
import 'package:lua_ciclo/core/database/app_database.dart';
import 'package:lua_ciclo/core/database/database_provider.dart';
import 'package:lua_ciclo/features/daily_logger/daily_logger_sheet.dart';

/// Plegado de búsqueda del registro rápido (PLAN.md Fase 6, UI-007): la
/// búsqueda sin acentos encuentra "Cólicos", pliega las secciones que no
/// aplican y "Limpiar búsqueda" vacía también el texto visible del campo.
class _SheetHost extends StatelessWidget {
  const _SheetHost({required this.initialDateIso});

  final String initialDateIso;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (_) => DailyLoggerSheet(initialDateIso: initialDateIso),
          ),
          child: const Text('Abrir registro'),
        ),
      ),
    );
  }
}

void main() {
  testWidgets(
    'búsqueda sin acentos pliega secciones y "Limpiar búsqueda" vacía el campo',
    (tester) async {
      final db = AppDatabase.forTesting(
        DatabaseConnection(
          NativeDatabase.memory(),
          closeStreamsSynchronously: true,
        ),
      );
      await db.ensureDefaultProfile();
      addTearDown(() => db.close());

      const hint = 'Buscar síntoma, cólicos, flujo, anomalía...';
      final initialDateIso = LocalDateUtil.todayIso();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(home: _SheetHost(initialDateIso: initialDateIso)),
        ),
      );
      await tester.tap(find.text('Abrir registro'));
      await tester.pumpAndSettle();

      // Sin búsqueda: la primera sección está visible.
      expect(find.text('Flujo menstrual y manchado'), findsOneWidget);

      // "colicos" sin acentos encuentra "Cólicos" (UI-007): la sección de
      // sangrado se pliega y la de síntomas queda al frente.
      final searchField = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.hintText == hint,
      );
      expect(searchField, findsOneWidget);
      await tester.enterText(searchField, 'colicos');
      await tester.pump();

      expect(
        find.text('Flujo menstrual y manchado'),
        findsNothing,
        reason: 'la sección de sangrado se pliega con la búsqueda',
      );
      expect(find.text('Síntomas'), findsOneWidget);
      expect(find.text('Cólicos'), findsOneWidget);

      // Sin resultados: estado vacío con limpieza, nunca silencio.
      await tester.enterText(searchField, 'zzsinresultadoszz');
      await tester.pump();
      expect(find.text('Sin resultados para "zzsinresultadoszz"'),
          findsOneWidget);
      expect(find.text('Limpiar búsqueda'), findsOneWidget);

      await tester.tap(find.text('Limpiar búsqueda'));
      await tester.pump();

      // El texto visible quedó vacío (el hint vuelve a mostrarse) y todas
      // las secciones regresan.
      expect(searchField, findsOneWidget);
      expect(tester.widget<TextField>(searchField).controller?.text, isEmpty);
      expect(find.text('Flujo menstrual y manchado'), findsOneWidget);
    },
  );
}
