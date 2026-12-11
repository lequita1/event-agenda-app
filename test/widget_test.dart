import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:event_agenda_app/main.dart';

void main() {
  testWidgets('Event Agenda app launches and shows tabs', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const EventAgendaApp());
    await tester.pumpAndSettle();

    expect(find.text('Event Sessions'), findsOneWidget);
    expect(find.text('All Sessions'), findsOneWidget);
    expect(find.text('My Agenda'), findsOneWidget);
  });
}