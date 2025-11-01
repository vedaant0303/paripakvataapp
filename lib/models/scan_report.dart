class ScanReport {
  final String id;
  final String userId;
  final String imagePath;
  final String imageName;
  final String title;
  final String summary;
  final DateTime scanDate;

  ScanReport({
    required this.id,
    required this.userId,
    required this.imagePath,
    required this.imageName,
    required this.title,
    required this.summary,
    required this.scanDate,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'image_path': imagePath,
      'image_name': imageName,
      'title': title,
      'summary': summary,
      'scan_date': scanDate.toIso8601String(),
    };
  }

  factory ScanReport.fromJson(Map<String, dynamic> json) {
    return ScanReport(
      id: json['id'],
      userId: json['user_id'],
      imagePath: json['image_path'],
      imageName: json['image_name'],
      title: json['title'] ?? 'Medical Report',
      summary: json['summary'],
      scanDate: DateTime.parse(json['scan_date']),
    );
  }
}
