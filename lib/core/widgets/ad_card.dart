import 'package:flutter/material.dart';
import '../models/ad.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class AdCard extends StatelessWidget {
  final Ad ad;
  final VoidCallback onTap;

  const AdCard({
    super.key,
    required this.ad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Row(
          children: [
            // Image on left
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.horizontal(left: Radius.circular(8)),
                  child: SizedBox(
                    width: 130,
                    height: 120,
                    child: ad.images.isNotEmpty
                        ? Image.network(
                            ad.images.first,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => _buildPlaceholder(),
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return _buildPlaceholder(showLoader: true);
                            },
                          )
                        : _buildPlaceholder(),
                  ),
                ),
                // Image count badge
                if (ad.images.length > 1)
                  Positioned(
                    bottom: 6,
                    left: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library, color: Colors.white, size: 10),
                          const SizedBox(width: 3),
                          Text(
                            '${ad.images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            // Content on right
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Title
                    Text(
                      ad.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Details row (bedrooms, bathrooms, size)
                    if (ad.bedrooms != null || ad.bathrooms != null || ad.size != null)
                      Row(
                        children: [
                          if (ad.bedrooms != null) ...[
                            _buildInfoChip(Icons.bed_outlined, '${ad.bedrooms}'),
                            const SizedBox(width: 10),
                          ],
                          if (ad.bathrooms != null) ...[
                            _buildInfoChip(Icons.bathtub_outlined, '${ad.bathrooms}'),
                            const SizedBox(width: 10),
                          ],
                          if (ad.size != null)
                            _buildInfoChip(Icons.square_foot, '${ad.size} sqft'),
                        ],
                      ),
                    // Location row
                    Row(
                      children: [
                        // Category badge
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: _getCategoryColor(ad.propertyType).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ad.propertyTypeBn,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: _getCategoryColor(ad.propertyType),
                              fontWeight: FontWeight.w600,
                              fontSize: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.location_on_outlined, size: 12, color: AppColors.textHint),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            ad.location.shortText,
                            style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    // Price and time row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '৳ ${_formatPrice(ad.price)}/মাস',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          ad.timeAgo,
                          style: AppTextStyles.bodySmall.copyWith(
                            fontSize: 10,
                            color: AppColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder({bool showLoader = false}) {
    return Container(
      color: AppColors.background,
      child: Center(
        child: showLoader
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(
                Icons.home_outlined,
                size: 32,
                color: AppColors.border,
              ),
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 12, color: AppColors.textSecondary),
        const SizedBox(width: 2),
        Text(
          text,
          style: AppTextStyles.bodySmall.copyWith(fontSize: 11),
        ),
      ],
    );
  }

  Color _getCategoryColor(String type) {
    switch (type) {
      case 'family':
        return const Color(0xFF4CAF50);
      case 'bachelor':
        return const Color(0xFF2196F3);
      case 'sublet':
        return const Color(0xFFFF9800);
      case 'hostel':
        return const Color(0xFF9C27B0);
      case 'shop':
        return const Color(0xFFE91E63);
      case 'office':
        return const Color(0xFF607D8B);
      default:
        return AppColors.primary;
    }
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
  }
}
