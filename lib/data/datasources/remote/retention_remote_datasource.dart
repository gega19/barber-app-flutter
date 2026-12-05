import 'dart:async';
import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';

class RetentionRemoteDataSource {
  static final _changes = StreamController<void>.broadcast();
  static Stream<void> get changes => _changes.stream;
  final Dio dio;
  RetentionRemoteDataSource(this.dio);
  String get base => '${AppConstants.baseUrl}/api';
  Future<List<Map<String, dynamic>>> listPreferences({String? search}) async {
    final response = await dio.get(
      '$base/retention/preferences',
      queryParameters: {if (search != null) 'search': search},
    );
    return (response.data['data'] as List)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<Map<String, dynamic>> home() async => Map<String, dynamic>.from(
    (await dio.get('$base/retention/home')).data['data'],
  );
  Future<Map<String, dynamic>> preferences(String barberId) async =>
      Map<String, dynamic>.from(
        (await dio.get('$base/retention/preferences/$barberId')).data['data'],
      );
  Future<Map<String, dynamic>> savePreferences(
    String barberId, {
    required String notes,
    String? referenceImageUrl,
    int? intervalDays,
  }) async {
    final response = await dio.put(
      '$base/retention/preferences/$barberId',
      data: {
        'notes': notes,
        'referenceImageUrl': referenceImageUrl,
        'intervalDays': intervalDays,
      },
    );
    _changes.add(null);
    return Map<String, dynamic>.from(response.data['data']);
  }

  Future<void> reschedule(
    String appointmentId,
    String date,
    String time,
  ) async {
    await dio.put(
      '$base/appointments/$appointmentId/reschedule',
      data: {'date': date, 'time': time},
    );
    _changes.add(null);
  }

  Future<Map<String, dynamic>> agenda(String barberId, {String? date}) async =>
      Map<String, dynamic>.from(
        (await dio.get(
          '$base/retention/agenda/$barberId',
          queryParameters: {if (date != null) 'date': date},
        )).data['data'],
      );
  static String message(Object error) => error is DioException
      ? error.response?.data is Map
            ? (error.response?.data['message'] as String? ??
                  'No pudimos completar la operación')
            : 'Revisa tu conexión e intenta nuevamente'
      : 'No pudimos completar la operación';
}
