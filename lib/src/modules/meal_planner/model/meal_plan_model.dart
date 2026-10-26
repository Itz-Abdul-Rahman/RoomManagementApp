import 'package:cloud_firestore/cloud_firestore.dart';

class MealPlanModel {
  final String weekId;
  final DateTime weekStart;
  final Map<String, Map<String, String>> days;
  final DateTime? updatedAt;
  final String? updatedBy;

  const MealPlanModel({
    required this.weekId,
    required this.weekStart,
    required this.days,
    this.updatedAt,
    this.updatedBy,
  });

  static const dayKeys = [
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  static const mealKeys = ['breakfast', 'lunch', 'dinner'];

  factory MealPlanModel.empty(DateTime weekStart, String weekId) {
    return MealPlanModel(
      weekId: weekId,
      weekStart: weekStart,
      days: {for (final day in dayKeys) day: {}},
    );
  }

  String mealFor(String day, String meal) => days[day]?[meal] ?? '';

  factory MealPlanModel.fromMap(Map<String, dynamic> map, String weekId) {
    final rawDays = map['days'] as Map<String, dynamic>? ?? const {};
    final days = <String, Map<String, String>>{
      for (final day in dayKeys)
        day: Map<String, String>.from(
          (rawDays[day] as Map<String, dynamic>? ?? const {}).map(
            (key, value) => MapEntry(key, value?.toString() ?? ''),
          ),
        ),
    };
    final rawWeekStart = map['weekStart'];
    return MealPlanModel(
      weekId: weekId,
      weekStart: rawWeekStart is Timestamp ? rawWeekStart.toDate() : DateTime.now(),
      days: days,
      updatedAt: map['updatedAt'] is Timestamp
          ? (map['updatedAt'] as Timestamp).toDate()
          : null,
      updatedBy: map['updatedBy'] as String?,
    );
  }
}
