import 'package:material_ui/material_ui.dart';

/// Gradients. The brand gradient (Royal: royal blue into purple) marks the one
/// primary action on a screen, progress and the active tab, never a full
/// background. See docs/design/design_system.md#brand-gradient-royal.
abstract final class AppGradients {
  static const brandColors = [Color(0xFF2563EB), Color(0xFF5B4CEC), Color(0xFF7C3AED)];

  static const brand = LinearGradient(begin: .topLeft, end: .bottomRight, colors: brandColors);

  static const instagram = LinearGradient(
    begin: .bottomLeft,
    end: .topRight,
    colors: [Color(0xFFFEDA75), Color(0xFFD62976), Color(0xFF4F5BD5)],
  );
}
