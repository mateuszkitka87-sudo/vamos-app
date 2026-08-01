import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:vamos_app/widgets/calendar/calendar_experimental_dark.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('pl_PL', null);
  });

  testWidgets('CalendarExperimentalDark has no RenderFlex overflow', (
    WidgetTester tester,
  ) async {
    final List<FlutterErrorDetails> errors = <FlutterErrorDetails>[];
    final void Function(FlutterErrorDetails)? oldHandler = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      errors.add(details);
      oldHandler?.call(details);
    };

    addTearDown(() {
      FlutterError.onError = oldHandler;
    });

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            width: 400,
            height: 520,
            child: CalendarExperimentalDark(
              showTasks: true,
              showNearbyEvents: true,
              showSuggestions: true,
              calendarFormat: CalendarFormat.month,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final bool hasOverflow = errors.any(
      (FlutterErrorDetails e) =>
          e.toString().contains('overflowed') ||
          e.toString().contains('RenderFlex'),
    );

    expect(hasOverflow, isFalse, reason: errors.toString());
    expect(tester.takeException(), isNull);
  });
}
