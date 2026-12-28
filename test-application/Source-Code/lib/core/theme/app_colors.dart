import 'package:flutter/material.dart';

/// Premium Espresso Brown & Warm Sandalwood color tokens.
class AppColors {
  AppColors._();

  // Brand core
  static const Color seed = Color(0xFF5C3A21);
  static const Color primaryLight = Color(0xFF5C3A21); // Rich Espresso
  static const Color primaryDark = Color(0xFFDFB484); // Luminous Sandal Gold

  static const Color sandal = Color(0xFFC69C6D); // Signature Sandalwood
  static const Color sandalSoftLight = Color(0xFFEFE1CF); // Soft Sandal Wash
  static const Color sandalSoftDark = Color(0xFF3E2A1B); // Roasted Cocoa Wash
  static const Color bronze = Color(0xFF8D5B3C); // Terracotta Bronze
  static const Color caramel = Color(0xFFB08252);

  // Neutral warm surfaces
  static const Color scaffoldLight = Color(0xFFF9F4EE); // Creamy Sandal Ivory
  static const Color cardLight = Color(0xFFFFFDF9); // Warm Pearl
  static const Color surfaceTintLight = Color(0xFFF3E9DC); // Toasted Cream
  static const Color borderLight = Color(0xFFE5D7C6); // Soft Sandstone
  static const Color textPrimaryLight = Color(0xFF2A1A10); // Deep Espresso Ink
  static const Color textMutedLight = Color(0xFF6E5644); // Muted Cocoa

  static const Color scaffoldDark = Color(0xFF160F0A); // Midnight Espresso
  static const Color cardDark = Color(0xFF221811); // Rich Mahogany
  static const Color surfaceTintDark = Color(0xFF2E2117); // Dark Walnut
  static const Color borderDark = Color(0xFF433124); // Warm Umber
  static const Color textPrimaryDark = Color(0xFFF5ECE1); // Warm Linen
  static const Color textMutedDark = Color(0xFFBFA993); // Soft Sand

  // Harmonized semantic status tokens
  static const Color success = Color(0xFF2E6F40); // Forest Sage
  static const Color successContainerLight = Color(0xFFE0F0E4);
  static const Color successContainerDark = Color(0xFF1C3A24);

  static const Color warning = Color(0xFFB46212); // Spiced Amber
  static const Color warningContainerLight = Color(0xFFFAEBD6);
  static const Color warningContainerDark = Color(0xFF4A2B0C);

  static const Color danger = Color(0xFFA62E2A); // Oxblood Rust
  static const Color dangerContainerLight = Color(0xFFF8E1DF);
  static const Color dangerContainerDark = Color(0xFF4B1917);

  static const Color info = Color(0xFF7A5335); // Antique Bronze
  static const Color infoContainerLight = Color(0xFFF1E4D5);
  static const Color infoContainerDark = Color(0xFF3E291A);

  // Backward-compatible alias used in KPI cards
  static const Color accent = sandal;
}
