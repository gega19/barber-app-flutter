import 'package:equatable/equatable.dart';
import 'barber_entity.dart';
import 'user_entity.dart';

/// Estados de una cita
enum AppointmentStatus { upcoming, completed, cancelled, pending }

/// Entidad de cita del dominio
class AppointmentEntity extends Equatable {
  final String id;
  final BarberEntity? barber;
  final UserEntity? client;
  final String? serviceId;
  final String? serviceName;
  final DateTime date;

  /// Día civil en la barbería (YYYY-MM-DD), alineado con backend.
  final String dateYmd;
  final String time;

  /// Si no hay [barber], p. ej. vista barbero sin nido anidado.
  final String? barberTimezone;
  final double? price;
  final AppointmentStatus status;
  final String? paymentMethod; // ID del método de pago
  final String?
  barberPaymentOptionId; // ID del método de pago propio del barbero
  final String? paymentMethodName; // Nombre del método de pago
  final String? paymentStatus; // 'PENDING', 'VERIFIED', 'REJECTED', 'PARTIAL', 'NOT_REQUIRED'
  final double? balanceDue;
  final String? paymentProof; // URL del comprobante de pago
  final String? notes;
  final String? referenceImageUrl;
  final int? rating;

  const AppointmentEntity({
    required this.id,
    this.barber,
    this.client,
    this.serviceId,
    this.serviceName,
    required this.date,
    required this.dateYmd,
    required this.time,
    this.barberTimezone,
    this.price,
    required this.status,
    this.paymentMethod,
    this.barberPaymentOptionId,
    this.paymentMethodName,
    this.paymentStatus,
    this.balanceDue,
    this.paymentProof,
    this.notes,
    this.referenceImageUrl,
    this.rating,
  });

  @override
  List<Object?> get props => [
    id,
    barber,
    client,
    serviceId,
    serviceName,
    date,
    dateYmd,
    time,
    barberTimezone,
    price,
    status,
    paymentMethod,
    barberPaymentOptionId,
    paymentMethodName,
    paymentStatus,
    balanceDue,
    paymentProof,
    notes,
    referenceImageUrl,
    rating,
  ];
}
