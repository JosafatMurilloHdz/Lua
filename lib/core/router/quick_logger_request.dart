import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Contador de solicitudes externas para abrir el registro rápido
/// (deep link de los widgets de pantalla de inicio).
///
/// Cada incremento es un evento nuevo e independiente de la ruta: ir dos veces
/// a '/hoy?openLogger=1' no reconstruye la pantalla, por lo que el parámetro de
/// consulta solo no basta para reabrir la hoja. `HomeWheelScreen` escucha este
/// contador y abre el registro una sola vez por solicitud.
class QuickLoggerRequestNotifier extends StateNotifier<int> {
  QuickLoggerRequestNotifier() : super(0);

  void request() => state = state + 1;
}

final quickLoggerRequestProvider =
    StateNotifierProvider<QuickLoggerRequestNotifier, int>(
  (ref) => QuickLoggerRequestNotifier(),
);
