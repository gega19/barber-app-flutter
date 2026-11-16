import 'dart:typed_data';
import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:barber_app/core/injection/injection.dart';
import 'package:barber_app/core/theme/app_theme.dart';
import 'package:barber_app/data/models/appointment_model.dart';
import 'package:barber_app/domain/entities/appointment_entity.dart';
import 'package:barber_app/domain/entities/barber_entity.dart';
import 'package:barber_app/presentation/widgets/retention/cut_preferences_sheet.dart';
import 'package:barber_app/presentation/screens/retention/reschedule_screen.dart';
import 'package:barber_app/presentation/screens/retention/cut_settings_screen.dart';

class _Adapter implements HttpClientAdapter {
  final Future<ResponseBody> Function(RequestOptions) handle;
  _Adapter(this.handle);
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) => handle(options);
  @override
  void close({bool force = false}) {}
}

ResponseBody jsonResponse(Object data, [int status = 200]) =>
    ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );

void main() {
  setUp(() async {
    await sl.reset();
  });
  tearDown(() async {
    await sl.reset();
  });
  testWidgets(
    'profile settings lets a client choose a barber and save scoped preferences',
    (tester) async {
      Map<String, dynamic>? saved;
      final dio = Dio()
        ..httpClientAdapter = _Adapter((request) async {
          if (request.path.endsWith('/retention/preferences')) {
            final searching = request.queryParameters.containsKey('search');
            return jsonResponse({
              'data': searching || saved != null
                  ? [
                      {
                        'id': 'barber-one',
                        'name': 'Jose Hernandez',
                        'preference': saved,
                      },
                    ]
                  : [],
            });
          }
          if (request.method == 'PUT')
            saved = Map<String, dynamic>.from(request.data as Map);
          return jsonResponse({
            'data':
                saved ??
                {'notes': '', 'referenceImageUrl': null, 'intervalDays': null},
          });
        });
      sl.registerSingleton<Dio>(dio);
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.darkTheme, home: const CutSettingsScreen()),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('Todavía no tienes'), findsOneWidget);
      await tester.tap(find.text('Añadir barbero'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Jose Hernandez'));
      await tester.pumpAndSettle();
      expect(find.text('Con Jose Hernandez'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, 'Conservar el largo');
      await tester.ensureVisible(find.text('Guardar preferencias'));
      await tester.tap(find.text('Guardar preferencias'));
      await tester.pumpAndSettle();
      expect(saved?['notes'], 'Conservar el largo');
      expect(
        find.text('Preferencias guardadas · Sin recordatorio'),
        findsOneWidget,
      );
    },
  );
  test(
    'confirmed appointments retain reference images and map to the upcoming state',
    () {
      final appointment = AppointmentModel.fromJson({
        'id': 'a',
        'status': 'CONFIRMED',
        'date': '2026-11-20T00:00:00.000Z',
        'time': '10:00',
        'notes': 'Conservar largo',
        'referenceImageUrl': '/uploads/ref.jpg',
      });
      expect(appointment.status, AppointmentStatus.upcoming);
      expect(appointment.notes, 'Conservar largo');
      expect(
        AppointmentModel.fromJson(appointment.toJson()).status,
        AppointmentStatus.upcoming,
      );
      expect(
        AppointmentModel.fromJson(appointment.toJson()).referenceImageUrl,
        '/uploads/ref.jpg',
      );
    },
  );

  testWidgets(
    'preferences cannot overwrite existing values after a failed load',
    (tester) async {
      var unavailable = true;
      Map<String, dynamic>? saved;
      final dio = Dio()
        ..httpClientAdapter = _Adapter((options) async {
          if (options.method == 'PUT') {
            saved = Map<String, dynamic>.from(options.data as Map);
            return jsonResponse({'data': saved});
          }
          return unavailable
              ? jsonResponse({'message': 'Sin conexión'}, 503)
              : jsonResponse({
                  'data': {
                    'notes': 'Laterales al 0,5',
                    'referenceImageUrl': null,
                    'intervalDays': 14,
                  },
                });
        });
      sl.registerSingleton<Dio>(dio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(body: CutPreferencesSheet(barberId: 'barber')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Guardar preferencias'), findsNothing);
      expect(find.text('Reintentar'), findsOneWidget);
      expect(saved, isNull);
      unavailable = false;
      await tester.tap(find.text('Reintentar'));
      await tester.pumpAndSettle();
      expect(find.text('Laterales al 0,5'), findsOneWidget);
      expect(find.text('Guardar preferencias'), findsOneWidget);
    },
  );

  testWidgets(
    'the client can save notes and explicitly disable the next-cut reminder',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      Map<String, dynamic>? saved;
      final dio = Dio()
        ..httpClientAdapter = _Adapter((options) async {
          if (options.method == 'PUT') {
            saved = Map<String, dynamic>.from(options.data as Map);
            return jsonResponse({'data': saved});
          }
          return jsonResponse({
            'data': {
              'notes': 'Corte clásico',
              'referenceImageUrl': null,
              'intervalDays': 28,
            },
          });
        });
      sl.registerSingleton<Dio>(dio);
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () => CutPreferencesSheet.show(context, 'barber'),
                child: const Text('Abrir preferencias'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Abrir preferencias'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextField),
        'Conservar el largo arriba',
      );
      await tester.tap(find.byType(Switch));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Guardar preferencias'));
      await tester.tap(find.text('Guardar preferencias'));
      await tester.pumpAndSettle();
      expect(saved?['notes'], 'Conservar el largo arriba');
      expect(saved?['intervalDays'], isNull);
      expect(find.text('Abrir preferencias'), findsOneWidget);
    },
  );

  testWidgets(
    'a scheduling conflict keeps the screen open and requires another slot',
    (tester) async {
      tester.view.physicalSize = const Size(400, 1200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      var moveAttempts = 0;
      final dio = Dio()
        ..httpClientAdapter = _Adapter((options) async {
          if (options.method == 'PUT') {
            moveAttempts++;
            return jsonResponse({
              'message':
                  'Ese horario ya no está disponible. Tu cita original sigue reservada.',
            }, 409);
          }
          return jsonResponse({
            'data': {
              'availableSlots': ['14:00', '15:00'],
            },
          });
        });
      sl.registerSingleton<Dio>(dio);
      final future = DateTime.now().add(const Duration(days: 3));
      final ymd =
          '${future.year}-${future.month.toString().padLeft(2, '0')}-${future.day.toString().padLeft(2, '0')}';
      final appointment = AppointmentEntity(
        id: 'appointment',
        barber: const BarberEntity(
          id: 'barber',
          name: 'Gabriel',
          rating: 5,
          reviews: 10,
          price: 15,
          location: 'Caracas',
          specialty: 'Clásico',
          experience: '2',
          distance: '',
        ),
        date: future,
        dateYmd: ymd,
        time: '10:00',
        status: AppointmentStatus.pending,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.darkTheme,
          home: RescheduleScreen(appointment: appointment),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('14:00'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirmar nuevo horario'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reprogramar'));
      await tester.pumpAndSettle();
      expect(moveAttempts, 1);
      expect(
        find.text(
          'Ese horario ya no está disponible. Tu cita original sigue reservada.',
        ),
        findsOneWidget,
      );
      expect(find.text('Reprogramar cita'), findsOneWidget);
      final button = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Confirmar nuevo horario'),
      );
      expect(button.onPressed, isNull);
    },
  );
}
