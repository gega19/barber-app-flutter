import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../domain/entities/barber_entity.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/price_display.dart';
import '../common/app_avatar.dart';

class BarberCardWidget extends StatelessWidget {
  final BarberEntity barber;
  final VoidCallback onTap;
  final VoidCallback? onBook;
  const BarberCardWidget({
    super.key,
    required this.barber,
    required this.onTap,
    this.onBook,
  });

  @override
  Widget build(BuildContext context) {
    final hasCover = barber.coverImage?.isNotEmpty == true;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: AppColors.backgroundCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: const BorderSide(color: AppColors.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasCover)
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: AppConstants.buildImageUrl(barber.coverImage),
                    fit: BoxFit.cover,
                    memCacheWidth: 900,
                    placeholder: (_, _) =>
                        const ColoredBox(color: AppColors.surfaceRaised),
                    errorWidget: (_, _, _) => const ColoredBox(
                      color: AppColors.surfaceRaised,
                      child: Icon(
                        Icons.image_outlined,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (barber.image?.isNotEmpty == true)
                          AppAvatar(
                            imageUrl: barber.image,
                            name: barber.name,
                            avatarSeed: barber.avatarSeed,
                            size: 50,
                            borderColor: AppColors.borderSubtle,
                          )
                        else
                          CircleAvatar(
                            radius: 25,
                            backgroundColor: AppColors.surfaceRaised,
                            child: Text(
                              barber.name.isEmpty
                                  ? '?'
                                  : barber.name[0].toUpperCase(),
                              style: const TextStyle(
                                color: AppColors.primaryGold,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                barber.name,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18,
                                  height: 1.2,
                                  letterSpacing: -.3,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                barber.specialty.isEmpty
                                    ? 'Barbero profesional'
                                    : barber.specialty,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (barber.isLastWinner)
                          const Padding(
                            padding: EdgeInsets.only(left: 8),
                            child: Tooltip(
                              message: 'Ganador de la última competencia',
                              child: Icon(
                                Icons.emoji_events_outlined,
                                color: AppColors.primaryGold,
                                size: 22,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 12,
                      runSpacing: 7,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (barber.reviews > 0)
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.primaryGold,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${barber.rating.toStringAsFixed(1)} · ${barber.reviews} reseñas',
                                style: const TextStyle(
                                  color: AppColors.textPrimary,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )
                        else
                          const Text(
                            'Nuevo · Sin reseñas todavía',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        if (barber.distance.isNotEmpty)
                          Text(
                            barber.distance,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    if (barber.location.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            color: AppColors.textSecondary,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              barber.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: AppColors.borderSubtle),
                    ),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 20,
                      runSpacing: 8,
                      children: [
                        Text(
                          barber.startingPrice == null
                              ? 'Consulta sus servicios'
                              : 'Desde ${PriceDisplay.format(barber.startingPrice!, currencySymbol: barber.priceCurrencySymbol)}',
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextButton(
                          onPressed: onBook ?? onTap,
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.zero,
                            minimumSize: const Size(0, 44),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                onBook == null ? 'Ver perfil' : 'Ver horarios',
                                style: const TextStyle(
                                  color: AppColors.primaryGold,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.arrow_forward_rounded,
                                color: AppColors.primaryGold,
                                size: 16,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
