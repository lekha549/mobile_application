import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = AppSpacing.cardPadding,
    this.onTap,
    this.color,
    this.borderColor,
    this.borderRadius = AppSpacing.radiusLg,
    this.elevated = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double borderRadius;
  final bool elevated;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color bg =
        color ?? (isDark ? AppColors.cardDark : AppColors.cardLight);
    final Color sideColor = borderColor ??
        (isDark ? AppColors.borderDark : AppColors.borderLight)
            .withValues(alpha: isDark ? 0.85 : 0.9);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: !elevated
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: (isDark ? Colors.black : AppColors.primaryLight)
                      .withValues(alpha: isDark ? 0.28 : 0.06),
                  blurRadius: isDark ? 12 : 16,
                  offset: const Offset(0, 5),
                ),
              ],
      ),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadius),
          side: BorderSide(color: sideColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? Padding(padding: padding, child: child)
            : InkWell(
                onTap: onTap,
                splashColor: AppColors.sandal.withValues(alpha: 0.16),
                highlightColor: AppColors.sandal.withValues(alpha: 0.08),
                child: Padding(padding: padding, child: child),
              ),
      ),
    );
  }
}
