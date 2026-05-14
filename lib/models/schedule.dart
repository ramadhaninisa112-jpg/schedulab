class Schedule {
  Schedule({
    required this.id,
    required this.courseName,
    required this.day,
    required this.time,
    required this.lecturer,
    required this.room,
  });

  final String id;
  final String courseName;
  final String day;
  final String time;
  final String lecturer;
  final String room;

  factory Schedule.fromJson(Map<String, dynamic> json) {
    return Schedule(
      id: json['id'] as String,
      courseName: json['courseName'] as String,
      day: json['day'] as String,
      time: json['time'] as String,
      lecturer: json['lecturer'] as String,
      room: json['room'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'courseName': courseName,
      'day': day,
      'time': time,
      'lecturer': lecturer,
      'room': room,
    };
  }
}
