import 'dart:convert';

import 'package:flutter/services.dart';

class PregnancyWeekEntry {
  const PregnancyWeekEntry({
    required this.week,
    required this.trimester,
    required this.fruit,
    required this.sizeCm,
    required this.fetal,
    required this.maternal,
    required this.tip,
  });

  final int week;
  final int trimester;
  final String fruit;
  final String sizeCm;
  final String fetal;
  final String maternal;
  final String tip;

  factory PregnancyWeekEntry.fromJson(Map<String, dynamic> j) => PregnancyWeekEntry(
        week: (j['week'] as num).toInt(),
        trimester: (j['trimester'] as num).toInt(),
        fruit: j['fruit'] as String,
        sizeCm: j['size_cm'] as String,
        fetal: j['fetal'] as String,
        maternal: j['maternal'] as String,
        tip: j['tip'] as String,
      );
}

class PregnancyKnowledgeData {
  const PregnancyKnowledgeData({
    required this.weeks,
    required this.obstetricAlarmSigns,
  });

  final List<PregnancyWeekEntry> weeks;
  final List<String> obstetricAlarmSigns;

  factory PregnancyKnowledgeData.fromJson(Map<String, dynamic> j) =>
      PregnancyKnowledgeData(
        obstetricAlarmSigns: (j['obstetric_alarm_signs'] as List<dynamic>)
            .map((e) => e.toString())
            .toList(),
        weeks: (j['weeks'] as List<dynamic>)
            .map((e) => PregnancyWeekEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class BeforePregnancyStage {
  const BeforePregnancyStage({
    required this.id,
    required this.title,
    required this.daysHint,
    required this.summary,
    required this.hormones,
    required this.bodyFeel,
  });

  final String id;
  final String title;
  final String daysHint;
  final String summary;
  final String hormones;
  final String bodyFeel;

  factory BeforePregnancyStage.fromJson(Map<String, dynamic> j) => BeforePregnancyStage(
        id: j['id'] as String,
        title: j['title'] as String,
        daysHint: j['days_hint'] as String,
        summary: j['summary'] as String,
        hormones: j['hormones'] as String,
        bodyFeel: j['body_feel'] as String,
      );
}

class LochiaStage {
  const LochiaStage({
    required this.stage,
    required this.colorHex,
    required this.description,
  });

  final String stage;
  final String colorHex;
  final String description;

  factory LochiaStage.fromJson(Map<String, dynamic> j) => LochiaStage(
        stage: j['stage'] as String,
        colorHex: j['color_hex'] as String,
        description: j['description'] as String,
      );
}

class BodyStagesKnowledgeData {
  const BodyStagesKnowledgeData({
    required this.beforePregnancy,
    required this.uterineTitle,
    required this.uterineBody,
    required this.lochiaStages,
    required this.lochiaRedFlags,
    required this.hormonesTitle,
    required this.hormonesBody,
    required this.pelvicTitle,
    required this.pelvicBody,
    required this.emotionalTitle,
    required this.emotionalBody,
  });

  final List<BeforePregnancyStage> beforePregnancy;
  final String uterineTitle;
  final String uterineBody;
  final List<LochiaStage> lochiaStages;
  final String lochiaRedFlags;
  final String hormonesTitle;
  final String hormonesBody;
  final String pelvicTitle;
  final String pelvicBody;
  final String emotionalTitle;
  final String emotionalBody;

  factory BodyStagesKnowledgeData.fromJson(Map<String, dynamic> j) {
    final post = Map<String, dynamic>.from(j['postpartum'] as Map);
    return BodyStagesKnowledgeData(
      beforePregnancy: (j['before_pregnancy'] as List<dynamic>)
          .map((e) => BeforePregnancyStage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      uterineTitle: post['uterine_involution']['title'] as String,
      uterineBody: post['uterine_involution']['body'] as String,
      lochiaStages: (post['lochia_stages'] as List<dynamic>)
          .map((e) => LochiaStage.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList(),
      lochiaRedFlags: post['lochia_red_flags'] as String,
      hormonesTitle: post['hormones_and_fertility']['title'] as String,
      hormonesBody: post['hormones_and_fertility']['body'] as String,
      pelvicTitle: post['pelvic_floor_and_healing']['title'] as String,
      pelvicBody: post['pelvic_floor_and_healing']['body'] as String,
      emotionalTitle: post['emotional_health']['title'] as String,
      emotionalBody: post['emotional_health']['body'] as String,
    );
  }
}

class DailyStorySlide {
  const DailyStorySlide({required this.title, required this.body});
  final String title;
  final String body;
}

class DailyStoryItem {
  const DailyStoryItem({
    required this.id,
    required this.triggerSymptom,
    required this.triggerPhase,
    required this.shortLabel,
    required this.colorHex,
    required this.slides,
  });

  final String id;
  final String triggerSymptom;
  final String triggerPhase;
  final String shortLabel;
  final String colorHex;
  final List<DailyStorySlide> slides;

  factory DailyStoryItem.fromJson(Map<String, dynamic> j) => DailyStoryItem(
        id: j['id'] as String,
        triggerSymptom: j['trigger_symptom'] as String? ?? '',
        triggerPhase: j['trigger_phase'] as String? ?? '',
        shortLabel: j['short_label'] as String,
        colorHex: j['color_hex'] as String,
        slides: (j['slides'] as List<dynamic>)
            .map((s) => DailyStorySlide(
                  title: (s as Map)['title'] as String,
                  body: s['body'] as String,
                ))
            .toList(),
      );
}

/// Repositorio 100 % offline para la base educativa de Lúa (modo avión garantizado).
class KnowledgeBaseRepository {
  static Future<PregnancyKnowledgeData> loadPregnancyWeeks() async {
    final raw = await rootBundle.loadString('assets/knowledge_base/pregnancy_weeks.json');
    return PregnancyKnowledgeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<BodyStagesKnowledgeData> loadBodyStages() async {
    final raw = await rootBundle.loadString('assets/knowledge_base/body_stages.json');
    return BodyStagesKnowledgeData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<Map<String, dynamic>> loadFertilityAndNutrition() async {
    final raw =
        await rootBundle.loadString('assets/knowledge_base/fertility_nutrition.json');
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  static Future<List<DailyStoryItem>> loadDailyStories() async {
    final raw = await rootBundle.loadString('assets/knowledge_base/daily_stories.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return (decoded['stories'] as List<dynamic>)
        .map((e) => DailyStoryItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }
}
