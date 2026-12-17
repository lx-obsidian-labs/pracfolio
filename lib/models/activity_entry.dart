class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.activityDate,
    required this.durationMinutes,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final DateTime activityDate;
  final int durationMinutes;
  final String status;
  final DateTime createdAt;

  double get durationHours => durationMinutes / 60;

  factory ActivityEntry.fromMap(Map<String, Object?> map) {
    return ActivityEntry(
      id: map['id']! as String,
      title: map['title']! as String,
      description: map['description'] as String? ?? '',
      category: map['category']! as String,
      activityDate: DateTime.parse(map['activity_date']! as String),
      durationMinutes: map['duration_minutes']! as int,
      status: map['status']! as String,
      createdAt: DateTime.parse(map['created_at']! as String),
    );
  }

  Map<String, Object?> toMap() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'activity_date': activityDate.toIso8601String(),
        'duration_minutes': durationMinutes,
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };
}
