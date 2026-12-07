import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lua_ciclo/features/body_guide/knowledge_base_repository.dart';
import 'package:lua_ciclo/features/cycle_engine/models/cycle_models.dart';
import 'package:lua_ciclo/features/home_wheel/widgets/hormone_curves_chart.dart';

void main() {
  group('Base educativa 100 % offline (v2.0 — modo avión)', () {
    test('pregnancy_weeks.json cubre las 40 semanas completas (1 a 40) y signos de alarma', () {
      final raw = File('assets/knowledge_base/pregnancy_weeks.json').readAsStringSync();
      final data = PregnancyKnowledgeData.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );

      expect(data.weeks.length, 40);
      expect(data.obstetricAlarmSigns.length, greaterThanOrEqualTo(4));
      for (var w = 1; w <= 40; w++) {
        final entry = data.weeks[w - 1];
        expect(entry.week, w);
        expect(entry.fruit, isNotEmpty);
        expect(entry.fetal, isNotEmpty);
        expect(entry.maternal, isNotEmpty);
        expect(entry.trimester, inInclusiveRange(1, 3));
      }
    });

    test('body_stages.json contiene las 4 etapas previas y guía posparto con loquios rubra/serosa/alba', () {
      final raw = File('assets/knowledge_base/body_stages.json').readAsStringSync();
      final data = BodyStagesKnowledgeData.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );

      expect(data.beforePregnancy.length, 4);
      expect(data.lochiaStages.length, 3);
      expect(data.hormonesBody, contains('14 días ANTES'));
      expect(data.emotionalBody, contains('baby blues'));
    });

    test('fertility_nutrition.json incluye checklist preconcepcional y guías clínicas de alimentación', () {
      final raw = File('assets/knowledge_base/fertility_nutrition.json').readAsStringSync();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final fertility = json['fertility_guide'] as Map<String, dynamic>;
      final checklist = fertility['preconception_checklist'] as List<dynamic>;
      final nutrition = json['nutrition_guide'] as List<dynamic>;

      expect(checklist.length, greaterThanOrEqualTo(5));
      expect(fertility['wilcox_context'], contains('Wilcox'));
      expect(fertility['lubricants_tip'], contains('isotónico'));
      expect(nutrition.length, greaterThanOrEqualTo(4));
    });

    test('daily_stories.json contiene historias contextuales para cólicos y fases del ciclo', () {
      final raw = File('assets/knowledge_base/daily_stories.json').readAsStringSync();
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final stories = (decoded['stories'] as List<dynamic>)
          .map((e) => DailyStoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();

      expect(stories.length, greaterThanOrEqualTo(5));
      expect(stories.any((s) => s.triggerSymptom == 'colicos'), isTrue);
    });
  });

  group('Gráfica ilustrativa de curvas hormonales', () {
    test('Se oculta automáticamente en todos los modos anticonceptivos hormonales, embarazo y posparto', () {
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.ciclo), isTrue);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.fertilidad), isTrue);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.diuCobre), isTrue);

      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.hormonalConPausa), isFalse);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.hormonalContinuo), isFalse);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.hormonalLargaDuracion), isFalse);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.embarazo), isFalse);
      expect(HormoneCurvesReferenceCard.shouldShowForMode(UserGoalMode.posparto), isFalse);
    });
  });
}
