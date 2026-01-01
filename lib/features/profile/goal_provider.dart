import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nutrilens_ai/core/services/sync_service.dart';
import '../../shared/models/user_goal.dart';

final goalProvider = StateNotifierProvider<GoalNotifier, UserGoal?>((ref) {
  return GoalNotifier(ref.read(syncServiceProvider));
});

class GoalNotifier extends StateNotifier<UserGoal?> {
  final SyncService _syncService;
  GoalNotifier(this._syncService) : super(null) {
    _load();
  }

  final _box = Hive.box<UserGoal>('user_goals_box');

  void _load() {
    final goal = _box.get('current_goal');
    if (goal is UserGoal) {
      state = goal;
    }
  }

  Future<void> saveAssessment({
    required GoalType type,
    required double currentWeight,
    required double targetWeight,
    required double height,
    required int age,
    required String gender,
    required String activity,
  }) async {
    final goal = UserGoal(
      goalType: type,
      currentWeight: currentWeight,
      targetWeight: targetWeight,
      height: height,
      age: age,
      gender: gender,
      activityLevel: activity.toLowerCase(),
      targetWeeks: 12, // Default
      createdAt: DateTime.now(),
    );
    
    state = goal;
    await _box.put('current_goal', goal);
    await _syncService.syncToCloud();
  }

  Future<void> clear() async {
    state = null;
    await _box.delete('current_goal');
  }
}
