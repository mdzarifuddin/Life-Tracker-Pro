import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:life_tracker_pro/features/schedule/multi_date_picker.dart';

void main() {
  testWidgets('several dates can be tapped on and off, across months', (t) async {
    List<DateTime>? result;
    await t.pumpWidget(MaterialApp(
      home: Builder(
        builder: (c) => TextButton(
          onPressed: () async => result = await pickDates(c, initial: [DateTime(2027, 1, 5)]),
          child: const Text('open'),
        ),
      ),
    ));
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    await t.tap(find.text('20'));
    await t.tap(find.text('12'));
    await t.tap(find.text('5')); // off again
    await t.tap(find.byIcon(Icons.chevron_right));
    await t.pump();
    await t.tap(find.text('3'));
    await t.pump();
    await t.tap(find.text('OK (3)'));
    await t.pumpAndSettle();
    expect(result, [DateTime(2027, 1, 12), DateTime(2027, 1, 20), DateTime(2027, 2, 3)]);
  });
}
