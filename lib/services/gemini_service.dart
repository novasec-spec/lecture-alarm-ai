import 'dart:convert';
import 'dart:typed_data';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/lecture_class.dart';

class GeminiService {
  final String apiKey;

  GeminiService({required this.apiKey});

  GenerativeModel get _visionModel => GenerativeModel(
        model: 'gemini-3.5-flash-lite',
        apiKey: apiKey,
      );

  GenerativeModel get _textModel => GenerativeModel(
        model: 'gemini-3.5-flash-lite',
        apiKey: apiKey,
        systemInstruction: Content.text(
          'You are an intelligent university lecture assistant AI. Your job is to help students manage their timetable, wake up on time, and answer schedule questions. '
          'When asked to modify the schedule or answer questions, be concise, helpful, and polite.',
        ),
      );

  Future<List<LectureClass>> parseTimetableImage(Uint8List imageBytes, String mimeType) async {
    final prompt = '''
Analyze this timetable image and extract all classes into a JSON array.
Each object in the array must have these exact keys:
- "courseName": string (e.g. "Advanced Calculus")
- "dayOfWeek": string (e.g. "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
- "startTime": string in 24-hour format "HH:mm" (e.g. "08:30")
- "endTime": string in 24-hour format "HH:mm" (e.g. "10:00")
- "location": string (e.g. "Room 302" or "Hall A")
- "lecturer": string (e.g. "Dr. Johnson")

Return ONLY valid JSON array without markdown code blocks if possible, or inside standard json markdown. Ensure all classes present in the image are extracted accurately.
''';

    try {
      final content = [
        Content.multi([
          TextPart(prompt),
          DataPart(mimeType, imageBytes),
        ])
      ];

      final response = await _visionModel.generateContent(content);
      final text = response.text ?? '[]';
      
      // Clean up markdown code blocks if present
      String cleanedJson = text.replaceAll('```json', '').replaceAll('```', '').trim();
      
      // Find JSON array bounds
      int startIdx = cleanedJson.indexOf('[');
      int endIdx = cleanedJson.lastIndexOf(']');
      if (startIdx != -1 && endIdx != -1 && endIdx > startIdx) {
        cleanedJson = cleanedJson.substring(startIdx, endIdx + 1);
      }

      final List<dynamic> decoded = jsonDecode(cleanedJson);
      return decoded.map((item) => LectureClass.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Failed to parse timetable image with Gemini: $e');
    }
  }

  Future<String> chatWithAssistant(String userMessage, List<LectureClass> currentClasses) async {
    try {
      final chat = _textModel.startChat(history: [
        Content.text('Current timetable state: ${jsonEncode(currentClasses.map((c) => c.toJson()).toList())}')
      ]);

      final response = await chat.sendMessage(Content.text(userMessage));
      return response.text ?? 'I am here to help you with your lectures!';
    } catch (e) {
      return 'Error communicating with Gemini AI: $e';
    }
  }
}
