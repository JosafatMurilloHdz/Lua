/// Configuración de compilación y utilidades de fechas locales sin zona horaria.
class AppConfig {
  static const String appName = 'Lúa';
  static const String applicationId = 'app.luaciclo.android';

  /// Repositorio público de GitHub para actualizaciones OTA.
  /// Puede sobreescribirse en compilación con `--dart-define=GITHUB_REPO=usuario/repo`.
  static const String githubRepo = String.fromEnvironment(
    'GITHUB_REPO',
    defaultValue: 'JosafatMurilloHdz/Lua',
  );

  static Uri get githubLatestReleaseUri => Uri.https(
        'api.github.com',
        '/repos/$githubRepo/releases/latest',
      );

  /// Manifiesto de la última release servido directamente por github.com (sin cuota de la API).
  /// Se usa cuando la API responde con límite de uso o con un error temporal.
  static Uri get githubLatestManifestUri => Uri.https(
        'github.com',
        '/$githubRepo/releases/latest/download/version.json',
      );

  /// Intervalo mínimo entre comprobaciones automáticas de OTA (12 horas).
  static const Duration otaCheckInterval = Duration(hours: 12);

  /// Máximo de meses proyectados a futuro en el calendario.
  static const int maxProjectionMonths = 3;
}

/// Utilidades estrictas para fechas de calendario sin zona horaria (`YYYY-MM-DD`).
/// Evita que viajes o cambios de horario de verano desplacen días del ciclo.
class LocalDateUtil {
  static String todayIso() => toIso(DateTime.now());

  static String toIso(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Convierte `YYYY-MM-DD` en un `DateTime.utc(y, m, d)` estable para aritmética de días.
  static DateTime parseUtc(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      throw FormatException('Fecha inválida, se esperaba YYYY-MM-DD: $iso');
    }
    final y = int.parse(parts[0]);
    final m = int.parse(parts[1]);
    final d = int.parse(parts[2]);
    final dt = DateTime.utc(y, m, d);
    if (dt.year != y || dt.month != m || dt.day != d) {
      throw FormatException('Fecha calendario inexistente: $iso');
    }
    return dt;
  }

  static String addDays(String iso, int days) {
    return toIso(parseUtc(iso).add(Duration(days: days)));
  }

  static int daysBetween(String fromIso, String toIso) {
    return parseUtc(toIso).difference(parseUtc(fromIso)).inDays;
  }

  static int compare(String aIso, String bIso) => aIso.compareTo(bIso);

  static bool isBetweenInclusive(String dateIso, String startIso, String endIso) {
    return dateIso.compareTo(startIso) >= 0 && dateIso.compareTo(endIso) <= 0;
  }

  static String formatShortEs(String iso) {
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    final d = parseUtc(iso);
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String formatDayMonthEs(String iso) {
    const months = [
      'ene',
      'feb',
      'mar',
      'abr',
      'may',
      'jun',
      'jul',
      'ago',
      'sep',
      'oct',
      'nov',
      'dic',
    ];
    final d = parseUtc(iso);
    return '${d.day} de ${months[d.month - 1]}';
  }
}
