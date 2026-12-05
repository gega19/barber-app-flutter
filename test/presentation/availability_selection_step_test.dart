import 'package:barber_app/presentation/widgets/booking/availability_selection_step.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'availability errors offer retry instead of claiming the day is full',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var retried = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: AvailabilitySelectionStep(
                selectedDate: DateTime.now(),
                selectedTime: null,
                availableSlots: const [],
                loadingSlots: false,
                errorMessage:
                    'No pudimos cargar los horarios. Revisa tu conexión.',
                onRetry: () => retried = true,
                onDateSelected: (_) {},
                onTimeSelected: (_) {},
              ),
            ),
          ),
        ),
      );
      expect(
        find.text('No pudimos cargar los horarios. Revisa tu conexión.'),
        findsOneWidget,
      );
      expect(
        find.text('No hay horarios disponibles para esta fecha'),
        findsNothing,
      );
      await tester.tap(find.text('Reintentar horarios'));
      expect(retried, isTrue);
    },
  );

  testWidgets('a successfully loaded empty day is shown as unavailable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: AvailabilitySelectionStep(
              selectedDate: DateTime.now(),
              selectedTime: null,
              availableSlots: const [],
              loadingSlots: false,
              onDateSelected: (_) {},
              onTimeSelected: (_) {},
            ),
          ),
        ),
      ),
    );
    expect(
      find.text('No hay horarios disponibles para esta fecha'),
      findsOneWidget,
    );
    expect(find.text('Reintentar horarios'), findsNothing);
    await tester.pumpAndSettle();
  });
}
