import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class StepIndicatorWidget extends StatelessWidget {
  final int currentStep;
  final List<StepData> steps;
  const StepIndicatorWidget({
    super.key,
    required this.currentStep,
    required this.steps,
  });
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Paso ${currentStep + 1} de ${steps.length} · ${steps[currentStep].label}',
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Icon(
              Icons.event_available_outlined,
              color: AppColors.textSecondary,
              size: 18,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: List.generate(
            steps.length,
            (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  right: index == steps.length - 1 ? 0 : 6,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  height: 3,
                  decoration: BoxDecoration(
                    color: index <= currentStep
                        ? AppColors.primaryGold
                        : AppColors.borderSubtle,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class StepData {
  final IconData icon;
  final String label;
  const StepData({required this.icon, required this.label});
}
