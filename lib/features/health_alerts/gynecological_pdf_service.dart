import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_config.dart';
import '../../core/database/app_database.dart';
import '../../core/security/biometric_lock_service.dart';
import '../cycle_engine/cycle_engine.dart';
import '../cycle_engine/models/cycle_models.dart';
import 'health_alerts_detector.dart';

/// Generador de Informe Ginecológico en PDF 100 % offline (Dart puro).
/// Cumple con el borrado temporal inmediato del archivo sin cifrar apenas se cierra
/// la hoja de compartir de Android (PLAN_MAESTRO_LUA.md §5 y §10).
class GynecologicalPdfService {
  GynecologicalPdfService({
    this.biometricLockService,
  });

  final BiometricLockService? biometricLockService;

  /// Construye los bytes del PDF completamente en memoria (testeable sin IO).
  Future<Uint8List> buildReportPdfBytes({
    required int monthsRange, // 6 o 12
    required String todayIso,
    required CycleAnalysisSummary analysis,
    required List<ConfirmedPeriodRecord> periods,
    required List<SymptomFactInput> symptoms,
    required List<PreventiveHealthAlert> alerts,
    String userAlias = '',
  }) async {
    final cutoffIso = LocalDateUtil.addDays(todayIso, -(monthsRange * 31));
    final filteredPeriods = periods
        .where((pr) => LocalDateUtil.compare(pr.startDateIso, cutoffIso) >= 0)
        .toList()
      ..sort((a, b) => LocalDateUtil.compare(b.startDateIso, a.startDateIso));

    final filteredSymptoms = symptoms
        .where((s) => LocalDateUtil.compare(s.dateIso, cutoffIso) >= 0)
        .toList();

    const painCodes = <String>{
      'colicos',
      'dolor_lumbar',
      'dolor_espalda',
      'dolor_cabeza',
      'migrana',
      'dolor_fuera_regla',
      'dolor_unilateral',
      'dispareunia',
    };

    final symptomCounts = <String, int>{};
    var maxPain = 0;
    for (final s in filteredSymptoms) {
      symptomCounts[s.code] = (symptomCounts[s.code] ?? 0) + 1;
      if (painCodes.contains(s.code) && s.intensity > maxPain) {
        maxPain = s.intensity;
      }
    }
    final topSymptoms = symptomCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final safeAlias = _sanitizeForPdf(userAlias);

    pw.ThemeData? pdfTheme;
    try {
      final reg = await rootBundle.load('assets/fonts/Inter-Regular.ttf');
      final bold = await rootBundle.load('assets/fonts/Inter-Bold.ttf');
      pdfTheme = pw.ThemeData.withFont(
        base: pw.Font.ttf(reg),
        bold: pw.Font.ttf(bold),
      );
    } catch (_) {
      // En pruebas sin Flutter asset bundle usa la tipografía integrada sin fallar
    }

    final pdf = pw.Document(
      title: 'Informe Ginecologico - Lua',
      author: 'Lua (local-first)',
      theme: pdfTheme,
    );

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.letter,
        margin: const pw.EdgeInsets.all(32),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Informe Ginecológico de Seguimiento - Lúa',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromInt(0xFFB82035),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Periodo cubierto: últimos $monthsRange meses | Generado el ${LocalDateUtil.formatShortEs(todayIso)}',
                    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
                  ),
                  if (safeAlias.isNotEmpty)
                    pw.Text(
                      'Referencia: $safeAlias',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
          pw.Divider(height: 24, color: PdfColor.fromInt(0xFFFF6B81)),

          // Resumen métrico
          pw.Text(
            '1. Resumen Estadístico del Ciclo',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const ['Indicador', 'Valor estimado'],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 10),
            data: [
              ['Duración media del ciclo (ponderada)', '${analysis.estimatedCycleLength} días'],
              ['Variabilidad personal (desviación estándar)', '± ${analysis.standardDeviationDays.toStringAsFixed(1)} días'],
              ['Duración habitual del sangrado', '${analysis.estimatedPeriodLength} días'],
              ['Fase lútea de referencia', '${analysis.effectiveLutealLength} días (${analysis.lutealPersonalizedByBioSignals ? 'ajustada con LH' : 'estándar'})'],
              ['Nivel de confianza estadística', analysis.confidence.displayEs],
              ['Intensidad máxima de cólicos/dolor registrada', '$maxPain / 10'],
            ],
          ),
          pw.SizedBox(height: 18),

          // Tabla de periodos confirmados
          pw.Text(
            '2. Periodos Confirmados (${filteredPeriods.length})',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (filteredPeriods.isEmpty)
            pw.Text('Sin periodos confirmados en el rango seleccionado.',
                style: const pw.TextStyle(fontSize: 10))
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Inicio', 'Fin', 'Días', 'Observación'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 10),
              data: filteredPeriods.map((pr) {
                final days = pr.endDateIso == null
                    ? 'En curso'
                    : '${LocalDateUtil.daysBetween(pr.startDateIso, pr.endDateIso!) + 1} d';
                return [
                  LocalDateUtil.formatShortEs(pr.startDateIso),
                  pr.endDateIso == null ? 'Abierto' : LocalDateUtil.formatShortEs(pr.endDateIso!),
                  days,
                  pr.isAtypical ? 'Marcado atípico' : 'Normal',
                ];
              }).toList(),
            ),
          pw.SizedBox(height: 18),

          // Síntomas frecuentes
          pw.Text(
            '3. Síntomas y Anomalías Frecuentes',
            style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          if (topSymptoms.isEmpty)
            pw.Text('Sin síntomas registrados en este rango.',
                style: const pw.TextStyle(fontSize: 10))
          else
            pw.TableHelper.fromTextArray(
              headers: const ['Síntoma / Evento', 'Frecuencia'],
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
              cellStyle: const pw.TextStyle(fontSize: 10),
              data: topSymptoms
                  .take(10)
                  .map((e) => [_humanSymptomLabel(e.key), '${e.value} veces'])
                  .toList(),
            ),

          if (alerts.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Text(
              '4. Observaciones Preventivas para Conversar en Consulta',
              style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            for (final a in alerts) ...[
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 8),
                padding: const pw.EdgeInsets.all(10),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColors.grey400),
                  borderRadius: pw.BorderRadius.circular(6),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(a.title,
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    pw.SizedBox(height: 3),
                    pw.Text(a.summary, style: const pw.TextStyle(fontSize: 9.5)),
                    if (a.questionsForDoctor.isNotEmpty) ...[
                      pw.SizedBox(height: 5),
                      pw.Text(
                        'Preguntas sugeridas para tu consulta:',
                        style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9),
                      ),
                      for (final q in a.questionsForDoctor)
                        pw.Padding(
                          padding: const pw.EdgeInsets.only(left: 8, top: 2),
                          child: pw.Text('• $q', style: const pw.TextStyle(fontSize: 9)),
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ],

          pw.SizedBox(height: 20),
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            color: PdfColor.fromInt(0xFFFFF2F4),
            child: pw.Text(
              'Aviso médico: Este documento resume registros personales ingresados por la usuaria en la app Lúa (100 % sin conexión). No constituye un diagnóstico clínico ni reemplaza la valoración médica presencial.',
              style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey800),
            ),
          ),
        ],
      ),
    );

    return pdf.save();
  }

  /// Elimina emojis y caracteres fuera de Latin-1/extendido que la fuente Inter TTF no soporta en PDF.
  static String _sanitizeForPdf(String raw) {
    final cleaned = raw.replaceAll(RegExp(r'[^\x20-\x7E\xA0-\xFF]'), '').trim();
    return cleaned;
  }

  /// Elimina cualquier PDF temporal sin cifrar que haya quedado tanto en `pdf_exports/`
  /// como en la carpeta de caché interna de `share_plus/` (Android).
  static Future<void> cleanupResidualPdfs() async {
    try {
      final cacheDir = await getTemporaryDirectory();
      for (final folder in const ['pdf_exports', 'share_plus']) {
        final dir = Directory(p.join(cacheDir.path, folder));
        if (!await dir.exists()) continue;
        await for (final entity in dir.list()) {
          if (entity is File && entity.path.toLowerCase().endsWith('.pdf')) {
            try {
              await entity.delete();
            } catch (_) {
              // Continuar limpiando el resto de archivos aunque alguno esté en uso
            }
          }
        }
      }
    } catch (_) {
      // Limpieza no crítica en entornos sin filesystem temporal
    }
  }

  static String _humanSymptomLabel(String code) {
    const labels = <String, String>{
      'colicos': 'Cólicos',
      'dolor_cabeza': 'Dolor de cabeza',
      'migrana': 'Migraña',
      'sensibilidad_mamaria': 'Sensibilidad mamaria',
      'senos_sensibles': 'Senos sensibles',
      'hinchazon': 'Hinchazón',
      'fatiga': 'Fatiga',
      'acne': 'Acné',
      'dolor_espalda': 'Dolor de espalda',
      'dolor_lumbar': 'Dolor lumbar',
      'insomnio': 'Insomnio',
      'nauseas': 'Náuseas',
      'coagulos_grandes': 'Coágulos grandes',
      'dolor_fuera_regla': 'Dolor pélvico fuera de regla',
      'dispareunia': 'Molestias en relaciones (dispareunia)',
      'sangrado_cada_hora': 'Sangrado muy abundante cada hora',
      'dolor_unilateral': 'Dolor pélvico agudo unilateral',
      'sangrado_postcoital': 'Sangrado tras relaciones',
      'fiebre': 'Fiebre',
      'ardor_orinar': 'Ardor al orinar',
      'feliz': 'Ánimo: Feliz',
      'tranquila': 'Ánimo: Tranquila',
      'sensible': 'Ánimo: Sensible',
      'irritable': 'Ánimo: Irritable',
      'ansiosa': 'Ánimo: Ansiosa',
      'triste': 'Ánimo: Triste',
      'cansada': 'Ánimo: Cansada',
      'energia': 'Ánimo: Con energía',
      'con_energia': 'Ánimo: Con energía',
    };
    return labels[code] ?? code.replaceAll('_', ' ');
  }

  /// Genera el PDF desde la base local, abre la hoja de compartir y programa la eliminación
  /// del archivo temporal (incluida la copia de caché de `share_plus`).
  Future<void> exportAndShareFromDatabase({
    required AppDatabase db,
    required CycleAnalysisSummary analysis,
    required int monthsRange,
  }) async {
    // Limpiar primero posibles residuos anteriores antes de crear uno nuevo
    await cleanupResidualPdfs();

    final todayIso = LocalDateUtil.todayIso();
    final profile = await db.ensureDefaultProfile();
    final periodRows = await db.select(db.periodosConfirmados).get();
    final symRows = await db.select(db.sintomasYAnomalias).get();
    final fluidRows = await db.select(db.fluidosRegistrados).get();

    final periods = periodRows
        .map(
          (r) => ConfirmedPeriodRecord(
            id: r.idPeriodo,
            startDateIso: r.fechaInicio,
            endDateIso: r.fechaFin,
            isAtypical: r.esCicloAtipico,
          ),
        )
        .toList();
    final symptoms = symRows
        .map(
          (s) => SymptomFactInput(
            dateIso: s.fecha,
            code: s.codigoSintoma,
            category: s.categoria,
            intensity: s.intensidad1A10,
          ),
        )
        .toList();
    final fluids = fluidRows
        .map(
          (f) => FluidFactInput(
            dateIso: f.fecha,
            category: f.categoriaFluido,
            unusualOdor: f.olorInusual,
          ),
        )
        .toList();

    final alerts = HealthAlertsDetector().evaluate(
      periods: periods,
      symptoms: symptoms,
      fluids: fluids,
      todayIso: todayIso,
      goalMode: UserGoalMode.fromDb(profile.modoObjetivo),
    );

    final bytes = await buildReportPdfBytes(
      monthsRange: monthsRange,
      todayIso: todayIso,
      analysis: analysis,
      periods: periods,
      symptoms: symptoms,
      alerts: alerts,
      userAlias: profile.nombreApodo,
    );

    final cacheDir = await getTemporaryDirectory();
    final exportDir = Directory(p.join(cacheDir.path, 'pdf_exports'));
    if (!await exportDir.exists()) {
      await exportDir.create(recursive: true);
    }

    final tempFile = File(p.join(exportDir.path, 'Informe_Ginecologico_Lua_$todayIso.pdf'));
    await tempFile.writeAsBytes(bytes, flush: true);

    try {
      biometricLockService?.markInternalOsIntentInProgress();
      await Share.shareXFiles(
        [XFile(tempFile.path, mimeType: 'application/pdf')],
        subject: 'Informe Ginecológico — Lúa ($monthsRange meses)',
      );
    } finally {
      biometricLockService?.finishInternalOsIntent();
      // Dar un margen breve a la app receptora (WhatsApp/Drive/Gmail) para leer el URI
      // antes de borrar las copias sin cifrar; además se limpia al reanudar y al iniciar la app.
      Future<void>.delayed(const Duration(seconds: 20), () async {
        try {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
        } catch (_) {}
        await cleanupResidualPdfs();
      });
    }
  }
}

/// Extensión de conveniencia para probar desde Dart puro si no hay base SQLite.
CycleAnalysisSummary analyzeForReportTest(CycleEngineInput input) {
  return CycleEngine().analyze(input);
}
