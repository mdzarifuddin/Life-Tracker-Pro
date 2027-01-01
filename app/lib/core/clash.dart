import '../models.dart';

/// Classes in [all] whose time overlaps a class at [start]–[end] (minutes).
///
/// [onDate] is 'yyyy-MM-dd' for a one-off class, '' for a weekly one on [day]
/// (0 = Monday). A weekly class also clashes with one-off classes from [today]
/// onward that fall on that weekday. [excludeId] skips the class being edited.
List<ScheduleItem> findClashes(
  Iterable<ScheduleItem> all, {
  required int day,
  required String onDate,
  required int start,
  required int end,
  required String today,
  String? excludeId,
}) {
  bool sameDay(ScheduleItem e) {
    if (onDate.isNotEmpty) {
      return e.isDated ? e.onDate == onDate : e.dayOfWeek == day;
    }
    if (!e.isDated) return e.dayOfWeek == day;
    final d = e.dateOn;
    return d != null && d.weekday - 1 == day && e.onDate.compareTo(today) >= 0;
  }

  return all
      .where((e) =>
          e.id != excludeId &&
          sameDay(e) &&
          start < e.endMinutes &&
          e.startMinutes < end)
      .toList()
    ..sort((a, b) {
      final c = a.onDate.compareTo(b.onDate);
      return c != 0 ? c : a.startMinutes.compareTo(b.startMinutes);
    });
}
