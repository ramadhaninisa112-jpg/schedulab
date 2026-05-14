class StudentProfile {
  const StudentProfile({
    this.name = '',
    this.nim = '',
    this.major = '',
    this.semester = '',
    this.photoPath = '',
  });

  final String name;
  final String nim;
  final String major;
  final String semester;
  final String photoPath;

  factory StudentProfile.fromJson(Map<String, dynamic> json) {
    return StudentProfile(
      name: json['name'] as String? ?? '',
      nim: json['nim'] as String? ?? '',
      major: json['major'] as String? ?? 'Teknik Informatika',
      semester: json['semester'] as String? ?? '',
      photoPath: json['photoPath'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'nim': nim,
      'major': major,
      'semester': semester,
      'photoPath': photoPath,
    };
  }
}
