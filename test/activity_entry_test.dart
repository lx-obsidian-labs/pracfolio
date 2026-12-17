import 'package:flutter_test/flutter_test.dart';
import 'package:pracfolio/models/activity_entry.dart';

void main() {
  test('activity duration is represented in minutes and converted to hours', () {
    final entry = ActivityEntry(
      id: 'test-entry',
      title: 'Workshop setup',
      description: '',
      category: 'Technical',
      activityDate: DateTime(2026, 12, 17),
      durationMinutes: 90,
      status: 'Draft',
      createdAt: DateTime(2026, 12, 17),
    );

    expect(entry.durationHours, 1.5);
    expect(entry.toMap()['duration_minutes'], 90);
    expect(ActivityEntry.fromMap(entry.toMap()).durationMinutes, 90);
  });
}
