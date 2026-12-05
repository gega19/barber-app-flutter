import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../common/app_card.dart';
import 'profile_settings_row_widget.dart';

class ProfileAssistantCardWidget extends StatelessWidget {
  const ProfileAssistantCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Asistente',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
                .animate()
                .fadeIn(duration: 300.ms)
                .slideX(begin: -0.1, end: 0, duration: 300.ms),
            AppCard(
              padding: const EdgeInsets.all(16),
              child:
                  ProfileSettingsRowWidget(
                        key: const ValueKey('assistant'),
                        icon: Icons.smart_toy_outlined,
                        title: 'Reservas, pagos y avisos',
                        subtitle:
                            'Mira qué está activo y solicita lo que falte',
                        onTap: () => context.push('/assistant'),
                      )
                      .animate()
                      .fadeIn(duration: 300.ms, delay: 50.ms)
                      .slideX(
                        begin: -0.05,
                        end: 0,
                        duration: 300.ms,
                        delay: 50.ms,
                      ),
            ),
          ],
        ),
      ),
    );
  }
}
