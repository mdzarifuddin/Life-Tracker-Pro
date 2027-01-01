import 'package:flutter_test/flutter_test.dart';
import 'package:life_tracker_pro/core/clash.dart';
import 'package:life_tracker_pro/models.dart';

void main() {
  // 2027-01-15 is a Friday (day 4). Classes run 16:00–17:00.
  ScheduleItem item(String id, {String onDate = '', int day = 4}) => ScheduleItem(
      id: id, studentId: id, dayOfWeek: day, startMinutes: 960, onDate: onDate);

  final all = [
    item('weekly'),
    item('dated', onDate: '2027-01-15'),
    item('old', onDate: '2026-12-25'),
    item('monday', day: 0),
  ];

  List<String> ids(String onDate, {int start = 960, String? excludeId}) => findClashes(all,
          day: 4, onDate: onDate, start: start, end: start + 60,
          today: '2027-01-01', excludeId: excludeId)
      .map((e) => e.id)
      .toList();

  test('a booked date clashes with that date and the weekly class on its weekday', () {
    expect(ids('2027-01-15'), ['weekly', 'dated']);
    expect(ids('2027-01-22'), ['weekly']);
  });

  test('a weekly class also clashes with upcoming booked dates, not past ones', () {
    expect(ids(''), ['weekly', 'dated']);
  });

  test('back-to-back classes and the class being edited do not clash', () {
    expect(ids('2027-01-15', start: 1020), isEmpty);
    expect(ids('2027-01-15', excludeId: 'dated'), ['weekly']);
  });
}
