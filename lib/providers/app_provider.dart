import 'package:flutter/foundation.dart';
import '../models/lecture_class.dart';
import '../services/storage_service.dart';
import '../services/gemini_service.dart';
import '../services/notification_service.dart';

class AppProvider extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  GeminiService? _geminiService;

  List<LectureClass> _classes = [];
  String? _apiKey;
  bool _isLoading = false;
  String? _errorMessage;

  List<LectureClass> get classes => _classes;
  String? get apiKey => _apiKey;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get hasApiKey => _apiKey != null && _apiKey!.isNotEmpty;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _apiKey = await _storageService.getApiKey();
      _classes = await _storageService.getClasses();
      if (_apiKey != null && _apiKey!.isNotEmpty) {
        _geminiService = GeminiService(apiKey: _apiKey!);
      }
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setApiKey(String key) async {
    await _storageService.saveApiKey(key);
    _apiKey = key;
    _geminiService = GeminiService(apiKey: key);
    notifyListeners();
  }

  Future<void> addClass(LectureClass lectureClass) async {
    _classes.add(lectureClass);
    await _storageService.saveClasses(_classes);
    _scheduleAlarmForClass(lectureClass);
    notifyListeners();
  }

  Future<void> deleteClass(String id) async {
    _classes.removeWhere((c) => c.id == id);
    await _storageService.saveClasses(_classes);
    notifyListeners();
  }

  Future<void> parseTimetableImage(Uint8List imageBytes, String mimeType) async {
    if (_geminiService == null) {
      throw Exception('Gemini API key is not configured.');
    }
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final parsedClasses = await _geminiService!.parseTimetableImage(imageBytes, mimeType);
      _classes = parsedClasses;
      await _storageService.saveClasses(_classes);
      _scheduleAllAlarms();
    } catch (e) {
      _errorMessage = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String> chat(String message) async {
    if (_geminiService == null) {
      return 'Please configure your Gemini API key in Settings first.';
    }
    return await _geminiService!.chatWithAssistant(message, _classes);
  }

  void _scheduleAlarmForClass(LectureClass c) {
    // Schedule notification/alarm based on day and start time
    // For simplicity, we can trigger a notification
    NotificationService.showNotification(
      id: c.hashCode,
      title: 'Lecture Added: ${c.courseName}',
      body: '${c.startTime} at ${c.location} (${c.dayOfWeek})',
    );
  }

  void _scheduleAllAlarms() {
    for (var c in _classes) {
      _scheduleAlarmForClass(c);
    }
  }
}
