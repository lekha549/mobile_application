import 'package:flutter/material.dart';

/// Semantic status palette for stock health indicators in light and dark modes.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.ok,
    required this.okContainer,
    required this.warning,
    required this.warningContainer,
    required this.danger,
    required this.dangerContainer,
  });

  final Color ok;
  final Color okContainer;
  final Color warning;
  final Color warningContainer;
  final Color danger;
  final Color dangerContainer;

  static const StatusColors light = StatusColors(
    ok: Color(0xFF15803D),
    okContainer: Color(0xFFDCFCE7),
    warning: Color(0xFFB45309),
    warningContainer: Color(0xFFFEF3C7),
    danger: Color(0xFFB91C1C),
    dangerContainer: Color(0xFFFEE2E2),
  );

  static const StatusColors dark = StatusColors(
    ok: Color(0xFF4ADE80),
    okContainer: Color(0xFF14532D),
    warning: Color(0xFFFBBF24),
    warningContainer: Color(0xFF78350F),
    danger: Color(0xFFF87171),
    dangerContainer: Color(0xFF7F1D1D),
  );

  static StatusColors of(BuildContext context) {
    return Theme.of(context).extension<StatusColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  StatusColors copyWith({
    Color? ok,
    Color? okContainer,
    Color? warning,
    Color? warningContainer,
    Color? danger,
    Color? dangerContainer,
  }) {
    return StatusColors(
      ok: ok ?? this.ok,
      okContainer: okContainer ?? this.okContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
    );
  }

  @override
  StatusColors lerp(ThemeExtension<StatusColors>? other, double t) {
    if (other is! StatusColors) return this;
    return StatusColors(
      ok: Color.lerp(ok, other.ok, t) ?? ok,
      okContainer: Color.lerp(okContainer, other.okContainer, t) ?? okContainer,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningContainer:
          Color.lerp(warningContainer, other.warningContainer, t) ??
              warningContainer,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      dangerContainer:
          Color.lerp(dangerContainer, other.dangerContainer, t) ??
              dangerContainer,
    );
  }
}
