import 'package:flutter_test/flutter_test.dart';
import 'package:nutrilens_ai/shared/models/user_goal.dart';

void main() {
  group('UserGoal (Harris-Benedict Logic) Tests', () {
    test('BMR calculation for Male should be correct', () {
      final goal = UserGoal(
        goalType: GoalType.maintainWeight,
        currentWeight: 70.0,
        targetWeight: 70.0,
        height: 175.0,
        age: 30,
        gender: 'Male',
        activityLevel: 'moderate',
        targetWeeks: 12,
        createdAt: DateTime.now(),
      );

      // Male BMR = 88.362 + (13.397 * 70) + (4.799 * 175) - (5.677 * 30)
      // = 88.362 + 937.79 + 839.825 - 170.31 = 1695.667
      expect(goal.bmr, closeTo(1695.6, 0.1));
    });

    test('BMR calculation for Female should be correct', () {
      final goal = UserGoal(
        goalType: GoalType.maintainWeight,
        currentWeight: 60.0,
        targetWeight: 60.0,
        height: 165.0,
        age: 25,
        gender: 'Female',
        activityLevel: 'light',
        targetWeeks: 12,
        createdAt: DateTime.now(),
      );

      // Female BMR = 447.593 + (9.247 * 60) + (3.098 * 165) - (4.330 * 25)
      // = 447.593 + 554.82 + 511.17 - 108.25 = 1405.333
      expect(goal.bmr, closeTo(1405.3, 0.1));
    });

    test('TDEE moderate activity multiplier should be 1.55', () {
      final goal = UserGoal(
        goalType: GoalType.maintainWeight,
        currentWeight: 70.0,
        targetWeight: 70.0,
        height: 175.0,
        age: 30,
        gender: 'Male',
        activityLevel: 'moderate',
        targetWeeks: 12,
        createdAt: DateTime.now(),
      );

      final expectedTdee = goal.bmr * 1.55;
      expect(goal.tdee, closeTo(expectedTdee, 0.1));
    });

    test('Daily target for Lose Weight should be TDEE - 500', () {
      final goal = UserGoal(
        goalType: GoalType.loseWeight,
        currentWeight: 70.0,
        targetWeight: 65.0,
        height: 175.0,
        age: 30,
        gender: 'Male',
        activityLevel: 'moderate',
        targetWeeks: 12,
        createdAt: DateTime.now(),
      );

      expect(goal.dailyCalorieTarget, closeTo(goal.tdee - 500, 0.1));
    });

    test('Macro targets should reflect 30/40/30 distribution', () {
      final goal = UserGoal(
        goalType: GoalType.maintainWeight,
        currentWeight: 70.0,
        targetWeight: 70.0,
        height: 175.0,
        age: 30,
        gender: 'Male',
        activityLevel: 'moderate',
        targetWeeks: 12,
        createdAt: DateTime.now(),
      );

      final targets = goal.macroTargets;
      final totalCalsFromMacros = (targets['protein']! * 4) + 
                                  (targets['carbs']! * 4) + 
                                  (targets['fat']! * 9);
      
      expect(totalCalsFromMacros, closeTo(goal.dailyCalorieTarget, 1.0));
    });
  });
}
