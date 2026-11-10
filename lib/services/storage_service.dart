import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lecture_class.dart';

class StorageService {
  static const String _keyClasses = 'lecture_classes';
  static const String _keyApiKey = 'gemini_api_key';

  Future<List<LectureClass>> getClasses() async {
    final prefs = await SharedPreferences.getInstance();
    final String? jsonString = prefs.getString(_keyClasses);
    if (jsonString == null) return [];
    try {
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => LectureClass.fromJson(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> saveClasses(List<LectureClass> classes) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(classes.map((c) => c.toJson()).toList());
    await prefs.setString(_keyClasses, encoded);
  }

  Future<String?> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyApiKey);
  }

  Future<void> saveApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyApiKey, apiKey);
  }
}
