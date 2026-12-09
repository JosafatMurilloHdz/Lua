import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/core/ui/lua_progress_dialog.dart';

void main() {
  Future<BuildContext> pumpHost(WidgetTester tester) async {
    late BuildContext hostContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            hostContext = context;
            return const Scaffold(body: Text('pantalla base'));
          },
        ),
      ),
    );
    return hostContext;
  }

  testWidgets('El diálogo desaparece cuando la tarea termina (error de 1.1.0: se quedaba trabado)',
      (tester) async {
    final context = await pumpHost(tester);

    Future<String>? result;
    result = showLuaProgressDialog<String>(
      context: context,
      message: 'Buscando actualizaciones…',
      task: () => Future<String>.delayed(const Duration(seconds: 1), () => 'listo'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Buscando actualizaciones…'), findsOneWidget);

    await tester.pump(const Duration(seconds: 1));
    expect(await result, 'listo');
    await tester.pumpAndSettle();

    expect(find.text('Buscando actualizaciones…'), findsNothing);
    expect(find.text('pantalla base'), findsOneWidget);
  });

  testWidgets('También se cierra si la tarea falla y propaga el error', (tester) async {
    final context = await pumpHost(tester);

    final future = showLuaProgressDialog<void>(
      context: context,
      message: 'Trabajando',
      task: () async {
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw StateError('falló');
      },
    );
    final expectation = expectLater(future, throwsStateError);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await expectation;
    await tester.pumpAndSettle();

    expect(find.text('Trabajando'), findsNothing);
  });

  testWidgets('Si la tarea termina al instante igual se quita el diálogo sin cerrar otras pantallas',
      (tester) async {
    final context = await pumpHost(tester);

    final future = showLuaProgressDialog<int>(
      context: context,
      message: 'Rápido',
      task: () async => 7,
    );
    await tester.pump();
    expect(await future, 7);
    await tester.pumpAndSettle();

    expect(find.text('Rápido'), findsNothing);
    expect(find.text('pantalla base'), findsOneWidget);
  });
}
