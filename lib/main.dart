import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'shared/models/calorie_log.dart';
import 'shared/models/user_goal.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  // Load environment variables
  await dotenv.load(fileName: ".env");
  
  // Initialize Hive
  await Hive.initFlutter();
  
  // Register Adapters
  Hive.registerAdapter(CalorieLogAdapter());
  Hive.registerAdapter(GoalTypeAdapter());
  Hive.registerAdapter(UserGoalAdapter());
  
  try {
    // Open boxes
    await Hive.openBox<CalorieLog>('calorie_logs_box');
    await Hive.openBox<UserGoal>('user_goals_box');
  } catch (e) {
    developer.log('Initialization error: $e');
  }

  runApp(
    const ProviderScope(
      child: NutriLensApp(),
    ),
  );
}
