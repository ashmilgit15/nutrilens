import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nutrilens_ai/shared/models/calorie_log.dart';
import 'package:nutrilens_ai/shared/models/user_goal.dart';

class SyncService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Pulse Sync: Push Hive to Cloud
  Future<void> syncToCloud() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final logBox = Hive.box<CalorieLog>('calorie_logs_box');
    final goalBox = Hive.box<UserGoal>('user_goals_box');

    final batch = _firestore.batch();
    
    // Sync Goals
    final currentGoal = goalBox.get('current_goal');
    if (currentGoal != null) {
      final goalRef = _firestore.collection('users').doc(user.uid).collection('profile').doc('current_goal');
      batch.set(goalRef, {
        'goalType': currentGoal.goalType.index,
        'currentWeight': currentGoal.currentWeight,
        'targetWeight': currentGoal.targetWeight,
        'height': currentGoal.height,
        'age': currentGoal.age,
        'gender': currentGoal.gender,
        'activityLevel': currentGoal.activityLevel,
        'targetWeeks': currentGoal.targetWeeks,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    // Sync Recent Logs
    for (var log in logBox.values) {
      final logRef = _firestore.collection('users').doc(user.uid).collection('logs').doc(log.timestamp.toIso8601String());
      batch.set(logRef, {
        'foodName': log.foodName,
        'calories': log.totalCalories,
        'protein': log.protein,
        'carbs': log.carbs,
        'fat': log.fat,
        'timestamp': log.timestamp,
        'notes': log.analysisNotes,
      });
    }

    await batch.commit();
  }

  // Recall: Pull Cloud to Hive
  Future<void> syncFromCloud() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final logBox = Hive.box<CalorieLog>('calorie_logs_box');
    final goalBox = Hive.box<UserGoal>('user_goals_box');

    // Fetch Profile
    final goalDoc = await _firestore.collection('users').doc(user.uid).collection('profile').doc('current_goal').get();
    if (goalDoc.exists) {
      final data = goalDoc.data()!;
      final goal = UserGoal(
        goalType: GoalType.values[data['goalType'] ?? 0],
        currentWeight: (data['currentWeight'] ?? 70).toDouble(),
        targetWeight: (data['targetWeight'] ?? 70).toDouble(),
        height: (data['height'] ?? 170).toDouble(),
        age: data['age'] ?? 25,
        gender: data['gender'] ?? 'Male',
        activityLevel: data['activityLevel'] ?? 'moderate',
        targetWeeks: data['targetWeeks'] ?? 12,
        createdAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
      await goalBox.put('current_goal', goal);
    }

    // Fetch Logs
    final logsSnap = await _firestore.collection('users').doc(user.uid).collection('logs').limit(50).get();
    for (var doc in logsSnap.docs) {
      final data = doc.data();
      final log = CalorieLog(
        foodName: data['foodName'],
        totalCalories: data['calories'],
        protein: (data['protein'] ?? 0).toDouble(),
        carbs: (data['carbs'] ?? 0).toDouble(),
        fat: (data['fat'] ?? 0).toDouble(),
        timestamp: (data['timestamp'] as Timestamp).toDate(),
        analysisNotes: data['notes'],
      );
      
      // Add if doesn't exist (primitive check by timestamp)
      bool exists = logBox.values.any((l) => l.timestamp == log.timestamp);
      if (!exists) {
        await logBox.add(log);
      }
    }
  }

  Future<void> clearLocal() async {
    await Hive.box<CalorieLog>('calorie_logs_box').clear();
    await Hive.box<UserGoal>('user_goals_box').clear();
  }
}

final syncServiceProvider = Provider((ref) => SyncService());
