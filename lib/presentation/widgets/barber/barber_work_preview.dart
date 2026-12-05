import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/barber_media_model.dart';
import '../media/media_viewer_screen.dart';

class BarberWorkPreview extends StatelessWidget {
  final List<BarberMediaModel> portfolio;
  const BarberWorkPreview({super.key, required this.portfolio});
  @override
  Widget build(BuildContext context) {
    final images = portfolio
        .where((item) => item.type.toUpperCase() == 'IMAGE')
        .take(3)
        .toList();
    if (images.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'El trabajo habla.',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 21,
              fontWeight: FontWeight.w700,
              letterSpacing: -.4,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Explora sus últimos cortes',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
          const SizedBox(height: 14),
          Row(
            children: images
                .asMap()
                .entries
                .map(
                  (entry) => Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        right: entry.key < images.length - 1 ? 10 : 0,
                      ),
                      child: Semantics(
                        button: true,
                        label: 'Ver trabajo ${entry.key + 1}',
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MediaViewerScreen(
                                mediaList: images,
                                initialIndex: entry.key,
                              ),
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: AspectRatio(
                              aspectRatio: .82,
                              child: CachedNetworkImage(
                                imageUrl: AppConstants.buildImageUrl(
                                  entry.value.url,
                                ),
                                fit: BoxFit.cover,
                                errorWidget: (_, _, _) => const ColoredBox(
                                  color: AppColors.surfaceRaised,
                                  child: Icon(
                                    Icons.image_outlined,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
