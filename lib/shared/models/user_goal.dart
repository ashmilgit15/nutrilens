import 'package:hive/hive.dart';

part 'user_goal.g.dart';

@HiveType(typeId: 2)
enum GoalType {
  @HiveField(0)
  loseWeight,
  @HiveField(1)
  maintainWeight,
  @HiveField(2)
  gainWeight,
}

@HiveType(typeId: 7)
class UserGoal extends HiveObject {
  @HiveField(0)
  final GoalType goalType;
  
  @HiveField(1)
  final double targetWeight;
  
  @HiveField(2)
  final double currentWeight;
  
  @HiveField(3)
  final int targetWeeks;
  
  @HiveField(4)
  final int age;
  
  @HiveField(5)
  final double height;
  
  @HiveField(6)
  final String gender;
  
  @HiveField(7)
  final String activityLevel;
  
  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final DateTime? updatedAt;

  UserGoal({
    required this.goalType,
    required this.targetWeight,
    required this.currentWeight,
    required this.targetWeeks,
    required this.age,
    required this.height,
    required this.gender,
    required this.activityLevel,
    required this.createdAt,
    this.updatedAt,
  });

  // Revised Harris-Benedict Equation as requested
  double get bmr {
    double result;
    if (gender.toLowerCase() == 'male') {
      result = 88.362 + (13.397 * currentWeight) + (4.799 * height) - (5.677 * age);
    } else {
      result = 447.593 + (9.247 * currentWeight) + (3.098 * height) - (4.330 * age);
    }
    return (result.isNaN || result.isInfinite) ? 1500.0 : result;
  }

  double get tdee {
    final activityMultipliers = {
      'sedentary': 1.2,
      'light': 1.375,
      'moderate': 1.55,
      'active': 1.725,
      'very_active': 1.9,
    };
    
    final multiplier = activityMultipliers[activityLevel] ?? 1.55;
    final result = bmr * multiplier;
    return (result.isNaN || result.isInfinite) ? 2000.0 : result;
  }

  double get dailyCalorieTarget {
    double result;
    switch (goalType) {
      case GoalType.loseWeight:
        result = tdee - 500; // Deficit
        break;
      case GoalType.gainWeight:
        result = tdee + 500; // Surplus
        break;
      case GoalType.maintainWeight:
        result = tdee;
        break;
    }
    return result.clamp(1200.0, 5000.0);
  }

  // Macronutrient Targets (Apple Health logic: 30% Protein, 40% Carbs, 30% Fat)
  Map<String, double> get macroTargets {
    final calories = dailyCalorieTarget;
    return {
      'protein': (calories * 0.30) / 4,
      'carbs': (calories * 0.40) / 4,
      'fat': (calories * 0.30) / 9,
    };
  }

  UserGoal copyWith({
    GoalType? goalType,
    double? targetWeight,
    double? currentWeight,
    int? targetWeeks,
    int? age,
    double? height,
    String? gender,
    String? activityLevel,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserGoal(
      goalType: goalType ?? this.goalType,
      targetWeight: targetWeight ?? this.targetWeight,
      currentWeight: currentWeight ?? this.currentWeight,
      targetWeeks: targetWeeks ?? this.targetWeeks,
      age: age ?? this.age,
      height: height ?? this.height,
      gender: gender ?? this.gender,
      activityLevel: activityLevel ?? this.activityLevel,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
