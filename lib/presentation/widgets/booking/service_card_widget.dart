import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/booking_utils.dart';
import '../../../core/utils/price_display.dart';
import '../../../data/models/service_model.dart';
import '../../../data/models/promotion_model.dart';

class ServiceCardWidget extends StatelessWidget {
  final ServiceModel service;
  final bool isSelected;
  final PromotionModel? activePromotion;
  final String? currencySymbol;
  final VoidCallback onTap;
  const ServiceCardWidget({
    super.key,
    required this.service,
    required this.isSelected,
    this.activePromotion,
    this.currencySymbol,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final price = BookingUtils.calculatePriceBreakdown(
      service: service,
      barberPrice: service.price,
      promotion: activePromotion,
    );
    return Semantics(
      selected: isSelected,
      button: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: isSelected
              ? AppColors.surfaceRaised
              : AppColors.backgroundCard,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isSelected
                  ? AppColors.primaryGold
                  : AppColors.borderSubtle,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          service.name,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Icon(
                        isSelected
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: isSelected
                            ? AppColors.primaryGold
                            : AppColors.textSecondary,
                        size: 24,
                      ),
                    ],
                  ),
                  if (service.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 8),
                    Text(
                      service.description!,
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                        height: 1.5,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        PriceDisplay.format(
                          price['totalPrice']!,
                          currencySymbol: currencySymbol,
                        ),
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 21,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -.4,
                        ),
                      ),
                      if (price['discountAmount']! > 0)
                        Text(
                          PriceDisplay.format(
                            service.price,
                            currencySymbol: currencySymbol,
                          ),
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 14,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      if (isSelected)
                        const Text(
                          'Seleccionado',
                          style: TextStyle(
                            color: AppColors.primaryGold,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
