import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiServiceProvider = Provider((ref) => MultiAIService());

class MultiAIService {
  // Model Constants
  static const String geminiModel = 'gemini-2.0-flash-exp';
  static const String openRouterModel = 'google/gemini-2.0-flash-exp:free';
  static const String groqModel = 'llama-3.1-8b-instant';
  static const String cerebrasModel = 'llama3.1-8b';

  // Providers fallback sequence
  Future<String?> generateContent({
    required String prompt,
    File? image,
    bool isJsonResponse = false,
  }) async {
    // 1. Try Gemini (Primary)
    try {
      final result = await _callGemini(prompt, image);
      if (result != null) return result;
    } catch (e) {
      // Log or handle error quietly in production
    }

    // 2. Try OpenRouter (Fallback 1)
    try {
      final result = await _callOpenRouter(prompt, image);
      if (result != null) return result;
    } catch (e) {
      // Fallback
    }

    // 3. Try Groq (Fallback 2 - Text only for now)
    try {
      if (image == null) {
        final result = await _callGroq(prompt);
        if (result != null) return result;
      }
    } catch (e) {
      // Fallback
    }

    // 4. Try Cerebras (Fallback 3 - Text only)
    try {
      if (image == null) {
        final result = await _callCerebras(prompt);
        if (result != null) return result;
      }
    } catch (e) {
      // Fallback
    }

    return null;
  }

  /// --- Individual Provider Implementations ---

  Future<String?> _callGemini(String prompt, File? image) async {
    final apiKey = dotenv.env['GEMINI_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return null;

    final model = GenerativeModel(model: geminiModel, apiKey: apiKey);
    final content = [
      if (image != null)
        Content.multi([
          TextPart(prompt),
          DataPart('image/jpeg', await image.readAsBytes()),
        ])
      else
        Content.text(prompt),
    ];

    final response = await model.generateContent(content);
    return response.text;
  }

  Future<String?> _callOpenRouter(String prompt, File? image) async {
    final apiKey = dotenv.env['OPENROUTER_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return null;

    final url = Uri.parse('https://openrouter.ai/api/v1/chat/completions');
    
    // Simplification: OpenRouter multi-modal requires base64
    List<Map<String, dynamic>> messages = [
      {
        "role": "user",
        "content": image != null 
          ? [
              {"type": "text", "text": prompt},
              {
                "type": "image_url",
                "image_url": {"url": "data:image/jpeg;base64,${base64Encode(await image.readAsBytes())}"}
              }
            ]
          : prompt
      }
    ];

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://nutrilens.ai',
        'X-Title': 'NutriLens AI',
      },
      body: jsonEncode({
        "model": openRouterModel,
        "messages": messages,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    }
    return null;
  }

  Future<String?> _callGroq(String prompt) async {
    final apiKey = dotenv.env['GROQ_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return null;

    final url = Uri.parse('https://api.groq.com/openai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": groqModel,
        "messages": [{"role": "user", "content": prompt}],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    }
    return null;
  }

  Future<String?> _callCerebras(String prompt) async {
    final apiKey = dotenv.env['CEREBRAS_API_KEY'];
    if (apiKey == null || apiKey.isEmpty) return null;

    final url = Uri.parse('https://api.cerebras.ai/v1/chat/completions');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $apiKey',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "model": cerebrasModel,
        "messages": [{"role": "user", "content": prompt}],
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'];
    }
    return null;
  }
}
