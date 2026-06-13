import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:flutter/foundation.dart';

class AIService {
  static final AIService _instance = AIService._();
  factory AIService() => _instance;
  AIService._();

  GenerativeModel? _model;
  bool _initialized = false;

  void initialize(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-2.0-flash',
      apiKey: apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        maxOutputTokens: 2048,
      ),
    );
    _initialized = true;
  }

  bool get isAvailable => _initialized && _model != null;

  Future<List<Map<String, dynamic>>> suggestItemsForShow({
    required String showTitle,
    required List<String> pastItemNames,
    String? notes,
  }) async {
    if (!isAvailable) return [];

    try {
      final prompt = '''
You are an AI assistant for church technical staff planning equipment for shows and programs.

Based on the following information, suggest equipment items needed:

SHOW TITLE: $showTitle
${notes != null ? "ADDITIONAL NOTES: $notes" : ""}
PAST ITEMS USED IN SIMILAR SHOWS: ${pastItemNames.isNotEmpty ? pastItemNames.join(', ') : "None (this is a first-time show)"}

Respond with a JSON array of objects, each with:
- name: equipment item name
- quantity: estimated number needed (integer)
- reason: brief explanation of why this is needed
- category: one of "audio", "lighting", "video", "staging", "cabling", "other"

Only respond with the JSON array, no other text. Keep each item practical and specific.
''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      final text = response.text ?? '[]';
      final cleaned = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final List<dynamic> parsed = jsonDecode(cleaned) as List<dynamic>;
      return parsed
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    } catch (e) {
      debugPrint('AI suggestion error: $e');
      return [];
    }
  }

  Future<String?> getEquipmentTip(String query) async {
    if (!isAvailable) return null;

    try {
      final prompt = '''
You are an AV technical expert. Provide a brief, practical tip about: $query

Keep it under 100 words, focused on church/event production context.
''';

      final response = await _model!.generateContent([Content.text(prompt)]);
      return response.text;
    } catch (e) {
      return null;
    }
  }
}
