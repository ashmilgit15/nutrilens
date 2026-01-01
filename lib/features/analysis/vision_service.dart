import 'dart:convert';
import 'dart:io';
import 'package:nutrilens_ai/core/services/multi_ai_service.dart';

class NutriLensVisionService {
  final MultiAIService _aiService = MultiAIService();

  final String _systemPrompt = '''
    As NutriLens AI, you are a world-class nutritional assistant. 
    Analyze the provided food image or text description and return a detailed nutritional breakdown.
    
    CRITICAL REQUIREMENTS:
    1. Identify all visible or described ingredients.
    2. Estimate total calories and macronutrients (Protein, Carbs, Fat in grams).
    3. Provide a brief "AI Health Strategist" insight for this meal.
    4. MUST return valid JSON only.

    JSON Format Example:
    {
      "foodName": "Spaghetti Carbonara",
      "totalCalories": 650,
      "protein": 25.5,
      "carbs": 70.0,
      "fat": 30.2,
      "ingredients": ["pasta", "eggs", "pancetta", "parmesan"],
      "analysisNotes": "High in saturated fats and refined carbs. Consider adding a side of greens for fiber."
    }
  ''';

  Future<Map<String, dynamic>> analyzeFood(File? image, {String? text}) async {
    try {
      final prompt = '$_systemPrompt\n\nUser input: ${text ?? "Analyze this photo."}';
      
      final result = await _aiService.generateContent(
        prompt: prompt,
        image: image,
        isJsonResponse: true,
      );

      if (result == null) throw Exception('All AI models failed');
      
      // Extract JSON from markdown
      final jsonString = result.contains('```json') 
          ? result.split('```json')[1].split('```')[0].trim() 
          : result.trim();
          
      return jsonDecode(jsonString);
    } catch (e) {
      return {
        "foodName": "Unknown Meal",
        "totalCalories": 0,
        "protein": 0.0,
        "carbs": 0.0,
        "fat": 0.0,
        "ingredients": [],
        "analysisNotes": "Analysis error (Models failed): ${e.toString()}"
      };
    }
  }
}
