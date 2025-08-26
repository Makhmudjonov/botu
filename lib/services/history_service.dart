import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/diagnosis_result.dart';

class HistoryService {
  static const _key = 'diagnosis_history';

  static Future<void> saveResult(DiagnosisResult result) async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_key) ?? [];
    history.add(jsonEncode(result.toJson()));
    await prefs.setStringList(_key, history);
  }

  static Future<List<DiagnosisResult>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final history = prefs.getStringList(_key) ?? [];
    return history.map((e) => DiagnosisResult.fromJson(jsonDecode(e))).toList();
  }
}
