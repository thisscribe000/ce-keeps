import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ce_keeps/app.dart';
import 'package:ce_keeps/services/database_service.dart';
import 'package:ce_keeps/services/ai_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DatabaseService().load();
  const apiKey = String.fromEnvironment('GEMINI_API_KEY');
  if (apiKey.isNotEmpty) {
    AIService().initialize(apiKey);
  }
  runApp(const ProviderScope(child: CEKeepsApp()));
}
