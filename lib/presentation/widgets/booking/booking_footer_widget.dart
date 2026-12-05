import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_colors.dart';
import '../../cubit/appointment/appointment_cubit.dart';
import '../common/app_button.dart';
import '../../../core/utils/price_display.dart';

/// Widget para el footer del proceso de reserva con botones de navegación
class BookingFooterWidget extends StatelessWidget {
  final int currentStep;
  final VoidCallback? onBack;
  final VoidCallback? onNext;
  final String? serviceName;
  final double? totalPrice;
  final String? currencySymbol;

  const BookingFooterWidget({
    super.key,
    required this.currentStep,
    this.onBack,
    this.onNext,
    this.serviceName,
    this.totalPrice,
    this.currencySymbol,
  });

  String _getButtonText(int step) {
    switch (step) {
      case 0:
        return 'Continuar';
      case 3:
        return 'Confirmar';
      default:
        return 'Siguiente';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.backgroundCard,
        border: const Border(top: BorderSide(color: AppColors.borderSubtle)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (serviceName != null && totalPrice != null) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    serviceName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    PriceDisplay.format(
                      totalPrice!,
                      currencySymbol: currencySymbol,
                    ),
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          Row(
            children: [
              if (currentStep > 0) ...[
                Expanded(
                  child: AppButton(
                    text: 'Volver',
                    onPressed:
                        context.watch<AppointmentCubit>().state
                            is AppointmentCreating
                        ? null
                        : onBack,
                    type: ButtonType.outline,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: BlocBuilder<AppointmentCubit, AppointmentState>(
                  buildWhen: (previous, current) {
                    // Solo rebuild cuando cambia el estado de creación
                    return previous is AppointmentCreating !=
                        current is AppointmentCreating;
                  },
                  builder: (context, state) {
                    final isCreating = state is AppointmentCreating;
                    return AppButton(
                      text: isCreating
                          ? 'Confirmando...'
                          : _getButtonText(currentStep),
                      onPressed: isCreating ? null : onNext,
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
