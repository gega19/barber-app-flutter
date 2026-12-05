import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/workplace_entity.dart';

class WorkplaceCardWidget extends StatelessWidget {
  final WorkplaceEntity workplace;
  final VoidCallback onTap;
  const WorkplaceCardWidget({
    super.key,
    required this.workplace,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) {
    final photo = workplace.banner?.isNotEmpty == true
        ? workplace.banner
        : workplace.image;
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
              if (photo?.isNotEmpty == true)
                SizedBox(
                  height: 150,
                  width: double.infinity,
                  child: CachedNetworkImage(
                    imageUrl: AppConstants.buildImageUrl(photo),
                    fit: BoxFit.cover,
                    memCacheWidth: 900,
                    placeholder: (_, _) =>
                        const ColoredBox(color: AppColors.surfaceRaised),
                    errorWidget: (_, _, _) => const ColoredBox(
                      color: AppColors.surfaceRaised,
                      child: Icon(
                        Icons.storefront_outlined,
                        color: AppColors.textSecondary,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workplace.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -.3,
                      ),
                    ),
                    if (workplace.address?.isNotEmpty == true ||
                        workplace.city?.isNotEmpty == true) ...[
                      const SizedBox(height: 9),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 16,
                            color: AppColors.textSecondary,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              [workplace.address, workplace.city]
                                  .whereType<String>()
                                  .where((s) => s.isNotEmpty)
                                  .join(' · '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 12),
                    Text(
                      workplace.reviews > 0
                          ? '★ ${workplace.rating.toStringAsFixed(1)} · ${workplace.reviews} reseñas'
                          : 'Conoce a sus profesionales',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(height: 1, color: AppColors.borderSubtle),
                    ),
                    const Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 18,
                      runSpacing: 8,
                      children: [
                        Text(
                          'Encuentra a tu barbero',
                          style: TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          'Ver equipo →',
                          style: TextStyle(
                            color: AppColors.primaryGold,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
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
