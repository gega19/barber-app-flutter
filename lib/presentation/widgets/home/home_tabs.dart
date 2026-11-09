import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class HomeTabs extends StatelessWidget {
  final TabController tabController;
  const HomeTabs({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(4),
    decoration: BoxDecoration(
      color: AppColors.backgroundCardDark,
      borderRadius: BorderRadius.circular(16),
    ),
    child: TabBar(
      controller: tabController,
      dividerColor: Colors.transparent,
      indicatorSize: TabBarIndicatorSize.tab,
      labelColor: AppColors.textPrimary,
      unselectedLabelColor: AppColors.textSecondary,
      labelStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      indicator: BoxDecoration(
        color: AppColors.surfaceRaised,
        borderRadius: BorderRadius.circular(12),
      ),
      tabs: const [
        Tab(text: 'Barberos'),
        Tab(text: 'Barberías'),
      ],
    ),
  );
}
