import 'package:hive/hive.dart';

part 'calorie_log.g.dart';

@HiveType(typeId: 1)
class CalorieLog extends HiveObject {
  @HiveField(0)
  final String foodName;
  
  @HiveField(1)
  final int totalCalories;
  
  @HiveField(2)
  final DateTime timestamp;
  
  @HiveField(3)
  final String? imageUrl;
  
  @HiveField(4)
  final double protein;
  
  @HiveField(5)
  final double carbs;
  
  @HiveField(6)
  final double fat;
  
  @HiveField(7)
  final String? analysisNotes;

  CalorieLog({
    required this.foodName,
    required this.totalCalories,
    required this.timestamp,
    this.imageUrl,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.analysisNotes,
  });

  Map<String, dynamic> toJson() {
    return {
      'foodName': foodName,
      'totalCalories': totalCalories,
      'timestamp': timestamp.toIso8601String(),
      'imageUrl': imageUrl,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'analysisNotes': analysisNotes,
    };
  }

  factory CalorieLog.fromJson(Map<String, dynamic> json) {
    return CalorieLog(
      foodName: json['foodName'],
      totalCalories: json['totalCalories'],
      timestamp: DateTime.parse(json['timestamp']),
      imageUrl: json['imageUrl'],
      protein: (json['protein'] as num).toDouble(),
      carbs: (json['carbs'] as num).toDouble(),
      fat: (json['fat'] as num).toDouble(),
      analysisNotes: json['analysisNotes'],
    );
  }
}
