/// Modelos puros en Dart (sin dependencia de Flutter ni de Drift)
/// para el motor clínico del ciclo menstrual de Lúa.
library;

enum UserGoalMode {
  ciclo,
  fertilidad,
  hormonalConPausa,
  hormonalContinuo,
  hormonalLargaDuracion,
  diuCobre,
  irregularSop,
  embarazo,
  posparto;

  static UserGoalMode fromDb(String value) {
    switch (value) {
      case 'fertilidad':
        return UserGoalMode.fertilidad;
      case 'hormonal_con_pausa':
        return UserGoalMode.hormonalConPausa;
      case 'hormonal_continuo':
        return UserGoalMode.hormonalContinuo;
      case 'hormonal_larga_duracion':
        return UserGoalMode.hormonalLargaDuracion;
      case 'diu_cobre':
        return UserGoalMode.diuCobre;
      case 'irregular_sop':
        return UserGoalMode.irregularSop;
      case 'embarazo':
        return UserGoalMode.embarazo;
      case 'posparto':
        return UserGoalMode.posparto;
      default:
        return UserGoalMode.ciclo;
    }
  }

  String toDb() {
    switch (this) {
      case UserGoalMode.ciclo:
        return 'ciclo';
      case UserGoalMode.fertilidad:
        return 'fertilidad';
      case UserGoalMode.hormonalConPausa:
        return 'hormonal_con_pausa';
      case UserGoalMode.hormonalContinuo:
        return 'hormonal_continuo';
      case UserGoalMode.hormonalLargaDuracion:
        return 'hormonal_larga_duracion';
      case UserGoalMode.diuCobre:
        return 'diu_cobre';
      case UserGoalMode.irregularSop:
        return 'irregular_sop';
      case UserGoalMode.embarazo:
        return 'embarazo';
      case UserGoalMode.posparto:
        return 'posparto';
    }
  }

  bool get isHormonalSuppressed =>
      this == UserGoalMode.hormonalConPausa ||
      this == UserGoalMode.hormonalContinuo ||
      this == UserGoalMode.hormonalLargaDuracion;

  bool get hidesFertilityAndOvulation =>
      isHormonalSuppressed ||
      this == UserGoalMode.irregularSop ||
      this == UserGoalMode.embarazo ||
      this == UserGoalMode.posparto;

  bool get inheritsContraceptiveProtection =>
      isHormonalSuppressed || this == UserGoalMode.diuCobre;
}

/// Cinco etiquetas cualitativas exactas de probabilidad de embarazo (PLAN_MAESTRO_LUA.md §3).
enum PregnancyProbabilityLabel {
  oculta,
  muyBaja,
  baja,
  moderada,
  alta,
  maxima;

  String get displayEs {
    switch (this) {
      case PregnancyProbabilityLabel.oculta:
        return 'No aplica';
      case PregnancyProbabilityLabel.muyBaja:
        return 'Muy baja';
      case PregnancyProbabilityLabel.baja:
        return 'Baja';
      case PregnancyProbabilityLabel.moderada:
        return 'Moderada';
      case PregnancyProbabilityLabel.alta:
        return 'Alta';
      case PregnancyProbabilityLabel.maxima:
        return 'Máxima';
    }
  }
}

enum CycleDayKind {
  confirmedPeriod,
  estimatedPeriod,
  fertileWindow,
  estimatedOvulation,
  delay,
  calmFollicular,
  calmLuteal,
  hormonalActive,
  hormonalPause,
  pregnancy,
  postpartum,
}

enum ConfidenceLevel {
  alta,
  moderada,
  margenAmplio,
  calibracionPostHormonal,
  noAplica;

  String get displayEs {
    switch (this) {
      case ConfidenceLevel.alta:
        return 'Confianza alta';
      case ConfidenceLevel.moderada:
        return 'Confianza moderada';
      case ConfidenceLevel.margenAmplio:
        return 'Predicción con margen amplio';
      case ConfidenceLevel.calibracionPostHormonal:
        return 'Calibración post-hormonal';
      case ConfidenceLevel.noAplica:
        return 'Seguimiento personalizado';
    }
  }
}

class ConfirmedPeriodRecord {
  const ConfirmedPeriodRecord({
    required this.id,
    required this.startDateIso,
    this.endDateIso,
    this.isAtypical = false,
  });

  final int id;
  final String startDateIso; // YYYY-MM-DD
  final String? endDateIso; // YYYY-MM-DD, null si sigue activo
  final bool isAtypical;
}

class BiologicalSignalRecord {
  const BiologicalSignalRecord({
    required this.dateIso,
    this.fluidCategory, // seco, pegajoso, cremoso, acuoso, clara_huevo, anomalo
    this.lhResult, // ninguno, negativo, positivo, pico
    this.basalTempC,
    this.isSpotting = false,
    this.bleedingIntensity = 0,
  });

  final String dateIso;
  final String? fluidCategory;
  final String? lhResult;
  final double? basalTempC;
  final bool isSpotting;
  final int bleedingIntensity;

  bool get isFertileMucus =>
      fluidCategory == 'acuoso' || fluidCategory == 'clara_huevo';

  bool get isPositiveLh => lhResult == 'positivo' || lhResult == 'pico';
}

class IntimacySignalRecord {
  const IntimacySignalRecord({
    required this.dateIso,
    required this.protectionType, // sin_proteccion, barrera, heredada_perfil, coito_interrumpido
    this.missedContraceptive = false,
  });

  final String dateIso;
  final String protectionType;
  final bool missedContraceptive;
}

class ContraceptiveSettingsInput {
  const ContraceptiveSettingsInput({
    required this.method,
    required this.startDateIso,
    this.activeDays = 21,
    this.pauseDays = 7,
    this.missedWindowHours = 12,
    this.renewalDateIso,
    this.active = true,
  });

  final String method;
  final String startDateIso;
  final int activeDays;
  final int pauseDays;
  final int missedWindowHours;
  final String? renewalDateIso;
  final bool active;
}

class PregnancyInput {
  const PregnancyInput({
    required this.lmpDateIso,
    required this.stage, // gestacion, posparto, perdida_archivada
    this.eddOverrideIso,
    this.stageEndDateIso,
    this.breastfeedingActive = false,
  });

  final String lmpDateIso;
  final String stage;
  final String? eddOverrideIso;
  final String? stageEndDateIso;
  final bool breastfeedingActive;
}

class CycleEngineInput {
  const CycleEngineInput({
    required this.todayIso,
    required this.periods,
    this.goalMode = UserGoalMode.ciclo,
    this.baseCycleLength = 28,
    this.basePeriodLength = 5,
    this.baseLutealLength = 14,
    this.biologicalSignals = const [],
    this.intimacyEvents = const [],
    this.contraceptive,
    this.pregnancy,
    this.hormonalExitDateIso,
  });

  final String todayIso;
  final List<ConfirmedPeriodRecord> periods;
  final UserGoalMode goalMode;
  final int baseCycleLength;
  final int basePeriodLength;
  final int baseLutealLength;
  final List<BiologicalSignalRecord> biologicalSignals;
  final List<IntimacySignalRecord> intimacyEvents;
  final ContraceptiveSettingsInput? contraceptive;
  final PregnancyInput? pregnancy;
  final String? hormonalExitDateIso;
}

class ProjectedCycleWindow {
  const ProjectedCycleWindow({
    required this.cycleIndex, // 0 = ciclo actual, 1..3 = futuros
    required this.periodStartIso,
    required this.periodEndIso,
    required this.ovulationIso,
    required this.fertileStartIso,
    required this.fertileEndIso,
    required this.isConfirmedPeriod,
  });

  final int cycleIndex;
  final String periodStartIso;
  final String periodEndIso;
  final String? ovulationIso;
  final String? fertileStartIso;
  final String? fertileEndIso;
  final bool isConfirmedPeriod;
}

class DayCycleStatus {
  const DayCycleStatus({
    required this.dateIso,
    required this.kind,
    required this.cycleDayNumber,
    required this.primaryTitle,
    required this.subtitle,
    required this.probabilityLabel,
    required this.probabilityContext,
    required this.isQuietNoPendingDay,
    this.delayDays = 0,
    this.pregnancyWeek,
    this.pregnancyDayRemainder,
    this.protectionNote,
    this.isProjectedMonthFaded = false,
    this.projectionMonthOffset = 0,
  });

  final String dateIso;
  final CycleDayKind kind;
  final int? cycleDayNumber;
  final String primaryTitle;
  final String subtitle;
  final PregnancyProbabilityLabel probabilityLabel;
  final String probabilityContext;
  final bool isQuietNoPendingDay;
  final int delayDays;
  final int? pregnancyWeek;
  final int? pregnancyDayRemainder;
  final String? protectionNote;
  final bool isProjectedMonthFaded;
  final int projectionMonthOffset;
}

class CycleAnalysisSummary {
  const CycleAnalysisSummary({
    required this.todayStatus,
    required this.estimatedCycleLength,
    required this.estimatedPeriodLength,
    required this.effectiveLutealLength,
    required this.lutealPersonalizedByBioSignals,
    required this.standardDeviationDays,
    required this.confidence,
    required this.validCycleLengths,
    required this.projectedCycles,
    required this.ovulationLikelyConfirmedByBbt,
    required this.fertileWindowExtendedByBioSignal,
    required this.showEmergencyContraceptionCard,
    required this.emergencyContraceptionReason,
    required this.delayGuidanceMessage,
    required this.postHormonalCalibrationActive,
    required this.suggestCloseOpenPeriod,
    required this.daysUntilNextPeriod,
  });

  final DayCycleStatus todayStatus;
  final int estimatedCycleLength;
  final int estimatedPeriodLength;
  final int effectiveLutealLength;
  final bool lutealPersonalizedByBioSignals;
  final double standardDeviationDays;
  final ConfidenceLevel confidence;
  final List<int> validCycleLengths;
  final List<ProjectedCycleWindow> projectedCycles;
  final bool ovulationLikelyConfirmedByBbt;
  final bool fertileWindowExtendedByBioSignal;
  final bool showEmergencyContraceptionCard;
  final String? emergencyContraceptionReason;
  final String? delayGuidanceMessage;
  final bool postHormonalCalibrationActive;
  final bool suggestCloseOpenPeriod;
  final int? daysUntilNextPeriod;
}
