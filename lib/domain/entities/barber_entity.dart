import 'package:equatable/equatable.dart';

/// Entidad de barbero del dominio
class BarberEntity extends Equatable {
  final String id;
  final String name;
  final double rating;
  final int reviews;
  final double price;
  final String location;
  final String? image;
  final String? coverImage;
  final double? startingPrice;
  final String? avatarSeed;
  final String specialty;
  final String experience;
  final String distance;
  final String? workplaceId;
  final String? slug;
  final double? latitude;
  final double? longitude;
  final String? instagramUrl;
  final String? tiktokUrl;
  final String? phone;
  final String? country;
  final String? timezone;

  /// Moneda de los precios del barbero (ISO 4217, ej. COP).
  final String? priceCurrencyCode;

  /// Símbolo para UI (ej. COP$, MX$).
  final String? priceCurrencySymbol;
  final bool isLastWinner;
  final int top1Count;
  final int top2Count;
  final int top3Count;

  const BarberEntity({
    required this.id,
    required this.name,
    required this.rating,
    required this.reviews,
    required this.price,
    required this.location,
    this.image,
    this.coverImage,
    this.startingPrice,
    this.avatarSeed,
    required this.specialty,
    required this.experience,
    required this.distance,
    this.workplaceId,
    this.slug,
    this.latitude,
    this.longitude,
    this.instagramUrl,
    this.tiktokUrl,
    this.phone,
    this.country,
    this.timezone,
    this.priceCurrencyCode,
    this.priceCurrencySymbol,
    this.isLastWinner = false,
    this.top1Count = 0,
    this.top2Count = 0,
    this.top3Count = 0,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    rating,
    reviews,
    price,
    location,
    image,
    coverImage,
    startingPrice,
    avatarSeed,
    specialty,
    experience,
    distance,
    workplaceId,
    slug,
    latitude,
    longitude,
    instagramUrl,
    tiktokUrl,
    phone,
    country,
    timezone,
    priceCurrencyCode,
    priceCurrencySymbol,
    isLastWinner,
    top1Count,
    top2Count,
    top3Count,
  ];
}
