class LectureClass {
  final String id;
  final String courseName;
  final String dayOfWeek; // "Monday", "Tuesday", etc.
  final String startTime; // "HH:mm" e.g. "08:00"
  final String endTime; // "HH:mm" e.g. "10:00"
  final String location;
  final String lecturer;

  LectureClass({
    required this.id,
    required this.courseName,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.location,
    required this.lecturer,
  });

  factory LectureClass.fromJson(Map<String, dynamic> json) {
    return LectureClass(
      id: json['id'] ?? DateTime.now().millisecondsSinceEpoch.toString(),
      courseName: json['courseName'] ?? 'Unknown Course',
      dayOfWeek: json['dayOfWeek'] ?? 'Monday',
      startTime: json['startTime'] ?? '08:00',
      endTime: json['endTime'] ?? '10:00',
      location: json['location'] ?? 'Room 101',
      lecturer: json['lecturer'] ?? 'Dr. Smith',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseName': courseName,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'location': location,
      'lecturer': lecturer,
    };
  }

  LectureClass copyWith({
    String? courseName,
    String? dayOfWeek,
    String? startTime,
    String? endTime,
    String? location,
    String? lecturer,
  }) {
    return LectureClass(
      id: id,
      courseName: courseName ?? this.courseName,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      location: location ?? this.location,
      lecturer: lecturer ?? this.lecturer,
    );
  }
}
