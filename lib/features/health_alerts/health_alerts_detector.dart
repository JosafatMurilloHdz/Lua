import '../../core/constants/app_config.dart';
import '../cycle_engine/models/cycle_models.dart';

enum PreventiveAlertLevel {
  informative,
  consultationSuggested,
  priorityCare,
}

class PreventiveHealthAlert {
  const PreventiveHealthAlert({
    required this.id,
    required this.title,
    required this.summary,
    required this.questionsForDoctor,
    required this.level,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> questionsForDoctor;
  final PreventiveAlertLevel level;
}

class SymptomFactInput {
  const SymptomFactInput({
    required this.dateIso,
    required this.code,
    required this.category,
    required this.intensity,
  });

  final String dateIso;
  final String code;
  final String category;
  final int intensity;
}

class FluidFactInput {
  const FluidFactInput({
    required this.dateIso,
    required this.category,
    required this.unusualOdor,
  });

  final String dateIso;
  final String category;
  final bool unusualOdor;
}

/// Detector local de reglas clínicas preventivas en Dart puro (PLAN_MAESTRO_LUA.md §5).
/// Analiza los últimos 3 a 6 ciclos y genera fichas prudentes orientadas a preparar
/// preguntas útiles para consulta ginecológica sin emitir diagnósticos ni alarmismos.
class HealthAlertsDetector {
  List<PreventiveHealthAlert> evaluate({
    required List<ConfirmedPeriodRecord> periods,
    required List<SymptomFactInput> symptoms,
    required List<FluidFactInput> fluids,
    required String todayIso,
    UserGoalMode goalMode = UserGoalMode.ciclo,
    bool hasIntimacyPainRecent = false,
  }) {
    final alerts = <PreventiveHealthAlert>[];
    final sorted = [...periods]
      ..sort((a, b) => LocalDateUtil.compare(a.startDateIso, b.startDateIso));

    // Ventana clínica reciente (~6 ciclos / 180 días) para patrones crónicos
    final cutoff180 = LocalDateUtil.addDays(todayIso, -180);
    final suppressCycleLengthAlerts = goalMode.isHormonalSuppressed ||
        goalMode == UserGoalMode.embarazo ||
        goalMode == UserGoalMode.posparto;

    // 1. Ciclos repetidamente muy cortos (< 21 días), largos (> 35 días) o
    // amenorrea prolongada (> 90 días sin sangrado en modo natural)
    if (!suppressCycleLengthAlerts) {
      final recentLengths = <int>[];
      for (var i = 1; i < sorted.length; i++) {
        final prev = sorted[i - 1];
        final curr = sorted[i];
        if (prev.isAtypical || curr.isAtypical) continue;
        if (LocalDateUtil.compare(curr.startDateIso, cutoff180) < 0 ||
            LocalDateUtil.compare(curr.startDateIso, todayIso) > 0) {
          continue;
        }
        final diff = LocalDateUtil.daysBetween(prev.startDateIso, curr.startDateIso);
        if (diff >= 10) recentLengths.add(diff);
      }
      final lastSix = recentLengths.length > 6
          ? recentLengths.sublist(recentLengths.length - 6)
          : recentLengths;
      final shortOrLongCount = lastSix.where((l) => l < 21 || l > 35).length;
      final daysSinceLast = sorted.isNotEmpty
          ? LocalDateUtil.daysBetween(sorted.last.startDateIso, todayIso)
          : 0;
      final prolongedAmenorrhea =
          sorted.isNotEmpty && daysSinceLast > 90 && !sorted.last.isAtypical;

      if (shortOrLongCount >= 2 || prolongedAmenorrhea) {
        alerts.add(
          PreventiveHealthAlert(
            id: 'irregular_cycles_sop_thyroid',
            title: prolongedAmenorrhea && shortOrLongCount < 2
                ? 'Más de 90 días sin registro de periodo'
                : 'Ciclos recurrentes fuera del rango de 21 a 35 días',
            summary: prolongedAmenorrhea && shortOrLongCount < 2
                ? 'Han pasado más de 90 días desde tu último periodo registrado. Comentarlo en consulta ginecológica ayuda a descartar embarazo, cambios tiroideos, prolactina o Síndrome de Ovario Poliquístico (SOP).'
                : 'En tus últimos registros varios ciclos duraron menos de 21 días o más de 35 días. Comentarlo en revisión ginecológica ayuda a descartar causas tratables como Síndrome de Ovario Poliquístico (SOP), cambios tiroideos o niveles de prolactina.',
            questionsForDoctor: const [
              '¿Conviene revisar mi perfil hormonal, tiroides y prolactina?',
              '¿Mi patrón de ciclos requiere un ultrasonido pélvico de control?',
            ],
            level: PreventiveAlertLevel.consultationSuggested,
          ),
        );
      }
    }

    // 2. Dolor incapacitante (8-10) + dolor pélvico fuera de la regla o dispareunia -> endometriosis
    final recentSymptoms = symptoms.where(
      (s) =>
          LocalDateUtil.compare(s.dateIso, cutoff180) >= 0 &&
          LocalDateUtil.compare(s.dateIso, todayIso) <= 0,
    );
    final hasSevereCramps = recentSymptoms.any(
      (s) => s.code == 'colicos' && s.intensity >= 8,
    );
    final hasPelvicOrSexPain = hasIntimacyPainRecent ||
        recentSymptoms.any(
          (s) => s.code == 'dolor_fuera_regla' || s.code == 'dispareunia',
        );
    if (hasSevereCramps && hasPelvicOrSexPain) {
      alerts.add(
        const PreventiveHealthAlert(
          id: 'endometriosis_adenomyosis_awareness',
          title: 'El dolor incapacitante no debe normalizarse',
          summary:
              'Registraste cólicos muy intensos (8 a 10) junto con dolor pélvico fuera del periodo o molestias durante las relaciones. Estos patrones merecen valoración ginecológica para investigar condiciones tratables como endometriosis o adenomiosis.',
          questionsForDoctor: [
            '¿Qué estudios nos ayudan a evaluar endometriosis o adenomiosis?',
            '¿Qué plan de alivio efectivo existe para los días de dolor intenso?',
          ],
          level: PreventiveAlertLevel.consultationSuggested,
        ),
      );
    }

    // 3. Sangrados prolongados repetidos (> 8 días) o coágulos grandes + fatiga -> ferritina/anemia
    final recentPeriods = sorted.length > 6 ? sorted.sublist(sorted.length - 6) : sorted;
    final prolongedCount = recentPeriods.where((p) {
      if (LocalDateUtil.compare(p.startDateIso, cutoff180) < 0 ||
          LocalDateUtil.compare(p.startDateIso, todayIso) > 0) {
        return false;
      }
      if (p.endDateIso != null) {
        return LocalDateUtil.daysBetween(p.startDateIso, p.endDateIso!) + 1 > 8;
      }
      // Considerar periodo más reciente aún abierto si ya supera 8 días (hasta 21 días)
      if (identical(p, sorted.last) && LocalDateUtil.compare(todayIso, p.startDateIso) >= 0) {
        final openDays = LocalDateUtil.daysBetween(p.startDateIso, todayIso) + 1;
        return openDays > 8 && openDays <= 21;
      }
      return false;
    }).length;
    final hasLargeClots = recentSymptoms.any((s) => s.code == 'coagulos_grandes');
    final hasFatigue = recentSymptoms.any((s) => s.code == 'fatiga');

    if (prolongedCount >= 2 || (hasLargeClots && hasFatigue)) {
      alerts.add(
        const PreventiveHealthAlert(
          id: 'prolonged_bleeding_ferritin',
          title: 'Sangrado prolongado o coágulos frecuentes',
          summary:
              'Tus registros muestran sangrados de más de 8 días o coágulos grandes con fatiga. Conviene comentarlo con tu médica para revisar biometría hemática y niveles de ferritina (hierro), y descartar miomas o pólipos.',
          questionsForDoctor: [
            '¿Es recomendable solicitar biometría hemática y ferritina sérica?',
            '¿Conviene valorar si existen miomas o pólipos endometriales?',
          ],
          level: PreventiveAlertLevel.consultationSuggested,
        ),
      );
    }

    // 4. Señales agudas recientes (últimos 14 días), separando urgencias
    // (hemorragia / dolor unilateral / fiebre) de señales infecciosas o cervicales.
    final fourteenDaysAgo = LocalDateUtil.addDays(todayIso, -14);
    const urgentCodes = {
      'sangrado_cada_hora',
      'dolor_unilateral',
      'fiebre',
    };
    const infectionOrCervicalCodes = {
      'sangrado_postcoital',
      'ardor_orinar',
    };
    final recentUrgent = symptoms.where(
      (s) =>
          urgentCodes.contains(s.code) &&
          LocalDateUtil.compare(s.dateIso, fourteenDaysAgo) >= 0 &&
          LocalDateUtil.compare(s.dateIso, todayIso) <= 0,
    );
    final recentInfection = symptoms.where(
      (s) =>
          infectionOrCervicalCodes.contains(s.code) &&
          LocalDateUtil.compare(s.dateIso, fourteenDaysAgo) >= 0 &&
          LocalDateUtil.compare(s.dateIso, todayIso) <= 0,
    );
    final recentAbnormalFluid = fluids.where(
      (f) =>
          (f.category == 'anomalo' || f.unusualOdor) &&
          LocalDateUtil.compare(f.dateIso, fourteenDaysAgo) >= 0 &&
          LocalDateUtil.compare(f.dateIso, todayIso) <= 0,
    );

    if (recentUrgent.isNotEmpty) {
      alerts.add(
        const PreventiveHealthAlert(
          id: 'recent_acute_red_flags',
          title: 'Señal aguda que amerita valoración médica pronta',
          summary:
              'En los últimos 14 días registraste una señal de atención prioritaria (sangrado muy abundante cada hora, dolor pélvico agudo de un solo lado o fiebre). Si persiste o empeora, acude a valoración médica inmediata.',
          questionsForDoctor: [
            '¿Necesito valoración clínica o ultrasonido inmediato para descartar urgencias?',
            '¿Qué signos adicionales requieren acudir a urgencias de inmediato?',
          ],
          level: PreventiveAlertLevel.priorityCare,
        ),
      );
    } else if (recentInfection.isNotEmpty || recentAbnormalFluid.isNotEmpty) {
      alerts.add(
        const PreventiveHealthAlert(
          id: 'recent_acute_red_flags',
          title: 'Señal reciente que conviene revisar pronto',
          summary:
              'En los últimos 14 días anotaste ardor al orinar, sangrado tras relaciones o flujo inusual con olor/irritación. Evita automedicarte y acude a valoración médica.',
          questionsForDoctor: [
            '¿Requiere cultivo vaginal, examen general de orina o valoración cervical?',
          ],
          level: PreventiveAlertLevel.priorityCare,
        ),
      );
    }

    return alerts;
  }
}
