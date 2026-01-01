import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:nutrilens_ai/core/services/sync_service.dart';
import '../../shared/models/calorie_log.dart';

final nutrientProvider = StateNotifierProvider<NutrientNotifier, List<CalorieLog>>((ref) {
  return NutrientNotifier(ref.read(syncServiceProvider));
});

class NutrientNotifier extends StateNotifier<List<CalorieLog>> {
  final SyncService _syncService;
  NutrientNotifier(this._syncService) : super([]) {
    _loadLogs();
  }

  final Box<CalorieLog> _box = Hive.box<CalorieLog>('calorie_logs_box');

  void _loadLogs() {
    state = _box.values.toList().reversed.toList();
  }

  Future<void> addLog(CalorieLog log) async {
    await _box.add(log);
    state = [log, ...state];
    await _syncService.syncToCloud();
  }

  Future<void> deleteLog(int index) async {
    final log = state[index];
    await log.delete();
    _loadLogs();
  }

  // Daily Stats
  int get todayCalories {
    final now = DateTime.now();
    return state
        .where((l) => l.timestamp.year == now.year && l.timestamp.month == now.month && l.timestamp.day == now.day)
        .fold(0, (sum, l) => sum + l.totalCalories);
  }

  double get todayProtein => _sumMacro((l) => l.protein);
  double get todayCarbs => _sumMacro((l) => l.carbs);
  double get todayFat => _sumMacro((l) => l.fat);

  double _sumMacro(double Function(CalorieLog) selector) {
    final now = DateTime.now();
    return state
        .where((l) => l.timestamp.year == now.year && l.timestamp.month == now.month && l.timestamp.day == now.day)
        .fold(0.0, (sum, l) => sum + selector(l));
  }
}
