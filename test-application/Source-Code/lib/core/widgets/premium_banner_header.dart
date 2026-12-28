import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Rounded editorial hero banner with a studio image, warm espresso gradient
/// overlay, optional badge pill, serif headline, and subtitle.
class PremiumBannerHeader extends StatelessWidget {
  const PremiumBannerHeader({
    super.key,
    required this.imageAsset,
    required this.title,
    required this.subtitle,
    this.badgeLabel,
    this.badgeIcon,
    this.height = 160,
    this.footer,
  });

  final String imageAsset;
  final String title;
  final String subtitle;
  final String? badgeLabel;
  final IconData? badgeIcon;
  final double height;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: BoxConstraints(minHeight: height),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppColors.primaryLight.withValues(alpha: 0.14),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Image.asset(
              imageAsset,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: <Color>[
                      AppColors.primaryLight,
                      AppColors.bronze,
                      AppColors.sandal,
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Warm espresso gradient scrim for crisp contrast on left text
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[
                    const Color(0xFF23140B).withValues(alpha: 0.88),
                    const Color(0xFF3E2414).withValues(alpha: 0.62),
                    const Color(0xFF5C3A21).withValues(alpha: 0.16),
                  ],
                  stops: const <double>[0.0, 0.58, 1.0],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (badgeLabel != null) ...<Widget>[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.sandal.withValues(alpha: 0.28),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppColors.sandal.withValues(alpha: 0.55),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (badgeIcon != null) ...<Widget>[
                          Icon(
                            badgeIcon,
                            size: 13,
                            color: const Color(0xFFF6E3CA),
                          ),
                          const SizedBox(width: 5),
                        ],
                        Text(
                          badgeLabel!,
                          style: textTheme.labelSmall?.copyWith(
                            color: const Color(0xFFF9ECDA),
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.headlineSmall?.copyWith(
                    color: const Color(0xFFFFFBF6),
                    height: 1.12,
                  ),
                ),
                const SizedBox(height: 4),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: const Color(0xFFF2E3D0),
                      height: 1.35,
                    ),
                  ),
                ),
                if (footer != null) ...<Widget>[
                  const SizedBox(height: 10),
                  footer!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

