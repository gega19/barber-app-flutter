import '../../domain/entities/appointment_entity.dart';
import '../../domain/entities/barber_entity.dart';
import '../../domain/entities/user_entity.dart';
import 'barber_model.dart';
import 'user_model.dart';

String _calendarYmdUtcFallback(DateTime d) {
  final u = d.toUtc();
  final m = u.month.toString().padLeft(2, '0');
  final day = u.day.toString().padLeft(2, '0');
  return '${u.year}-$m-$day';
}

class AppointmentModel extends AppointmentEntity {
  const AppointmentModel({
    required super.id,
    super.barber,
    super.client,
    super.serviceId,
    super.serviceName,
    required super.date,
    required super.dateYmd,
    required super.time,
    super.barberTimezone,
    super.price,
    required super.status,
    super.paymentMethod,
    super.barberPaymentOptionId,
    super.paymentMethodName,
    super.paymentStatus,
    super.balanceDue,
    super.paymentProof,
    super.notes,
    super.referenceImageUrl,
    super.rating,
  });

  factory AppointmentModel.fromJson(Map<String, dynamic> json) {
    BarberEntity? barber;
    UserEntity? client;

    if (json['barber'] != null) {
      barber = BarberModel.fromJson(json['barber'] as Map<String, dynamic>);
    }

    if (json['client'] != null) {
      client = UserModel.fromJson(json['client'] as Map<String, dynamic>);
    }

    AppointmentStatus status = AppointmentStatus.pending;
    final rawStatus = json['status'];
    final statusStr = rawStatus != null
        ? (rawStatus.toString().split('.').last.toUpperCase().trim())
        : 'PENDING';

    switch (statusStr) {
      case 'COMPLETED':
        status = AppointmentStatus.completed;
        break;
      case 'CANCELLED':
        status = AppointmentStatus.cancelled;
        break;
      case 'CONFIRMED':
      case 'UPCOMING':
        status = AppointmentStatus.upcoming;
        break;
      case 'PENDING':
        status = AppointmentStatus.pending;
        break;
      default:
        // Si el status no coincide con ninguno conocido, mantener como pending
        // pero loguear para debug
        print(
          '⚠️ Unknown appointment status: "$statusStr" (raw: $rawStatus), defaulting to pending',
        );
        status = AppointmentStatus.pending;
        break;
    }

    final dateStr = json['date'] as String?;
    final date = dateStr != null ? DateTime.parse(dateStr) : DateTime.now();

    final timeStr = json['time'] as String?;
    final time = timeStr ?? '00:00';
    final apiYmd = json['dateYmd'] as String?;
    final dateYmd = (apiYmd != null && apiYmd.isNotEmpty)
        ? apiYmd
        : _calendarYmdUtcFallback(date);

    return AppointmentModel(
      id: json['id'] as String? ?? '',
      barber: barber,
      client: client,
      serviceId: json['serviceId'] as String?,
      serviceName: json['service'] != null
          ? json['service']['name'] as String?
          : null,
      date: date,
      dateYmd: dateYmd,
      time: time,
      barberTimezone: json['barberTimezone'] as String?,
      price: json['price'] != null
          ? (json['price'] as num).toDouble()
          : (json['service'] != null && json['service']['price'] != null
                ? (json['service']['price'] as num).toDouble()
                : null),
      status: status,
      paymentMethod: json['paymentMethod'] as String?,
      barberPaymentOptionId: json['barberPaymentOptionId'] as String?,
      paymentMethodName: json['paymentMethodName'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      balanceDue: json['balanceDue'] != null ? (json['balanceDue'] as num).toDouble() : null,
      paymentProof: json['paymentProof'] as String?,
      notes: json['notes'] as String?,
      referenceImageUrl: json['referenceImageUrl'] as String?,
      rating: json['rating'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'barber': barber != null ? (barber as BarberModel).toJson() : null,
      'client': client != null ? (client as UserModel).toJson() : null,
      'serviceId': serviceId,
      'serviceName': serviceName,
      'date': date.toIso8601String(),
      'dateYmd': dateYmd,
      'barberTimezone': barberTimezone,
      'time': time,
      'price': price,
      'status': status.name.toUpperCase(),
      'paymentMethod': paymentMethod,
      'barberPaymentOptionId': barberPaymentOptionId,
      'paymentMethodName': paymentMethodName,
      'paymentStatus': paymentStatus,
      'balanceDue': balanceDue,
      'paymentProof': paymentProof,
      'notes': notes,
      'referenceImageUrl': referenceImageUrl,
      'rating': rating,
    };
  }

  factory AppointmentModel.fromEntity(AppointmentEntity entity) {
    return AppointmentModel(
      id: entity.id,
      barber: entity.barber,
      client: entity.client,
      serviceId: entity.serviceId,
      serviceName: entity.serviceName,
      date: entity.date,
      dateYmd: entity.dateYmd,
      time: entity.time,
      barberTimezone: entity.barberTimezone,
      price: entity.price,
      status: entity.status,
      paymentMethod: entity.paymentMethod,
      barberPaymentOptionId: entity.barberPaymentOptionId,
      paymentMethodName: entity.paymentMethodName,
      paymentStatus: entity.paymentStatus,
      balanceDue: entity.balanceDue,
      paymentProof: entity.paymentProof,
      notes: entity.notes,
      rating: entity.rating,
    );
  }
}
