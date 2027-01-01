import 'package:flutter/material.dart';

import '../../core/theme.dart';

/// A calendar where any number of dates can be tapped on and off.
/// Returns the chosen dates in order, or null if cancelled.
Future<List<DateTime>?> pickDates(BuildContext context, {Iterable<DateTime> initial = const []}) =>
    showDialog<List<DateTime>>(context: context, builder: (_) => MultiDateDialog(initial: initial));

class MultiDateDialog extends StatefulWidget {
  const MultiDateDialog({super.key, this.initial = const []});
  final Iterable<DateTime> initial;
  @override
  State<MultiDateDialog> createState() => _MultiDateDialogState();
}

class _MultiDateDialogState extends State<MultiDateDialog> {
  late final Set<DateTime> _picked = {...widget.initial};
  late DateTime _month = () {
    final d = widget.initial.isEmpty ? DateTime.now() : widget.initial.first;
    return DateTime(d.year, d.month);
  }();

  void _shift(int by) => setState(() => _month = DateTime(_month.year, _month.month + by));

  Widget _day(int day) {
    final date = DateTime(_month.year, _month.month, day);
    final on = _picked.contains(date);
    final now = DateTime.now();
    final isToday = date == DateTime(now.year, now.month, now.day);
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: () => setState(() => on ? _picked.remove(date) : _picked.add(date)),
      child: Container(
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: on ? scheme.primary : null,
          border: isToday ? Border.all(color: scheme.primary) : null,
        ),
        child: Text('$day',
            style: TextStyle(
                color: on ? scheme.onPrimary : null,
                fontWeight: on ? FontWeight.bold : FontWeight.normal)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final blanks = _month.weekday - 1; // Monday-first grid
    final count = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = <Widget>[
      for (final w in const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'])
        Center(child: Text(w, style: TextStyle(color: Theme.of(context).hintColor, fontSize: 12))),
      for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
      for (var d = 1; d <= count; d++) _day(d),
    ];
    return AlertDialog(
      title: const Text('Pick dates'),
      scrollable: true,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      contentPadding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      // Rows (not a GridView) so the dialog can measure its own size.
      content: SizedBox(
        width: 320,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            IconButton(onPressed: () => _shift(-1), icon: const Icon(Icons.chevron_left)),
            Expanded(child: Center(child: Text(monthLabel(_month),
                style: const TextStyle(fontWeight: FontWeight.w700)))),
            IconButton(onPressed: () => _shift(1), icon: const Icon(Icons.chevron_right)),
          ]),
          for (var r = 0; r < cells.length; r += 7)
            Row(children: [
              for (var c = r; c < r + 7; c++)
                Expanded(child: SizedBox(height: 40, child: c < cells.length ? cells[c] : null)),
            ]),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _picked.toList()..sort()),
          child: Text('OK (${_picked.length})'),
        ),
      ],
    );
  }
}
