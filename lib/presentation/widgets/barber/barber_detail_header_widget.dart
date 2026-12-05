import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/barber_entity.dart';
import '../common/app_avatar.dart';
import '../common/favorite_button.dart';
import '../common/social_media_links_widget.dart';
import 'barber_qr_share_sheet.dart';

class BarberDetailHeaderWidget extends StatelessWidget {
  final BarberEntity barber;
  final String? instagramUrl;
  final String? tiktokUrl;
  final bool isLastCompetitionWinner;
  final int top1Count;
  final int top2Count;
  final int top3Count;
  const BarberDetailHeaderWidget({
    super.key,
    required this.barber,
    this.instagramUrl,
    this.tiktokUrl,
    this.isLastCompetitionWinner = false,
    this.top1Count = 0,
    this.top2Count = 0,
    this.top3Count = 0,
  });

  @override
  Widget build(BuildContext context) => SliverAppBar(
    expandedHeight:
        (barber.coverImage?.isNotEmpty == true
            ? 350
            : (instagramUrl != null || tiktokUrl != null || barber.phone != null
                  ? 280
                  : 240)) +
        (MediaQuery.textScalerOf(context).scale(16) - 16) * 8,
    pinned: true,
    backgroundColor: AppColors.backgroundDark,
    leading: IconButton(
      tooltip: 'Volver',
      style: IconButton.styleFrom(
        backgroundColor: AppColors.backgroundDark.withValues(alpha: .85),
      ),
      icon: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary),
      onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
    ),
    actions: [
      IconButton(
        tooltip: 'Código de reservas',
        onPressed: () =>
            BarberQrShareSheet.show(context, barber.id, barber.name),
        icon: const Icon(Icons.qr_code_2_rounded),
      ),
      IconButton(
        tooltip: 'Compartir perfil',
        onPressed: () => Share.share(
          'Reserva con ${barber.name} en Bartop: ${AppConstants.landingUrl}/booking/${barber.id}',
        ),
        icon: const Icon(Icons.ios_share_rounded),
      ),
      const SizedBox(width: 6),
    ],
    flexibleSpace: FlexibleSpaceBar(
      background: Stack(
        fit: StackFit.expand,
        children: [
          if (barber.coverImage?.isNotEmpty == true)
            CachedNetworkImage(
              imageUrl: AppConstants.buildImageUrl(barber.coverImage),
              fit: BoxFit.cover,
              errorWidget: (_, _, _) =>
                  const ColoredBox(color: AppColors.surfaceRaised),
            )
          else
            const ColoredBox(color: AppColors.surfaceRaised),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.0, .4, 1],
                colors: [
                  Color(0x55000000),
                  Color(0x88000000),
                  AppColors.backgroundDark,
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 22),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      AppAvatar(
                        useGeneratedFallback: false,
                        imageUrl: barber.image,
                        name: barber.name,
                        avatarSeed: barber.avatarSeed,
                        size: 64,
                        borderColor: AppColors.borderSubtle,
                      ),
                      const SizedBox(width: 14),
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
                                fontSize: 25,
                                height: 1.15,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -.6,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              barber.specialty,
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
                      FavoriteButton(
                        barberId: barber.id,
                        color: AppColors.textPrimary,
                        size: 24,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 16,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        barber.reviews > 0
                            ? '★ ${barber.rating.toStringAsFixed(1)} · ${barber.reviews} reseñas'
                            : 'Nuevo · Sin reseñas todavía',
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 13,
                        ),
                      ),
                      if (isLastCompetitionWinner)
                        const Text(
                          'Ganador de la última competencia',
                          style: TextStyle(
                            color: AppColors.primaryGold,
                            fontSize: 12,
                          ),
                        ),
                      if (top1Count + top2Count + top3Count > 0 &&
                          !isLastCompetitionWinner)
                        Text(
                          '${top1Count + top2Count + top3Count} podios en competencias',
                          style: const TextStyle(
                            color: AppColors.primaryGold,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                  if (instagramUrl != null ||
                      tiktokUrl != null ||
                      barber.phone != null) ...[
                    const SizedBox(height: 14),
                    SocialMediaLinksWidget(
                      instagramUrl: instagramUrl,
                      tiktokUrl: tiktokUrl,
                      phoneNumber: barber.phone,
                      iconSize: 18,
                      spacing: 12,
                      showLabels: false,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
