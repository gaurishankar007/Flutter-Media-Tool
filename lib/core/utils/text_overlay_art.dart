import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:media_tool/domain/models/text_overlay.dart';

/// Draws a [TextOverlay] in a [frame], showing for [length] seconds. The video
/// editor's preview and its export both use it, so they look the same.
final class TextOverlayArt {
  new(this.overlay, {required this.frame, required this.length}) {
    _measure = _painter(const TextStyle(), _count);
    final padding = switch (overlay.look) {
      .box || .label => EdgeInsets.symmetric(horizontal: _em * 0.4, vertical: _em * 0.2),
      _ => EdgeInsets.zero,
    };
    final size = padding.inflateSize(_measure.size);
    final margin = frame.shortestSide * _margin;
    double inside(double wanted, double half, double side) =>
        half + margin > side / 2 ? side / 2 : wanted.clamp(half + margin, side - half - margin);
    rect = Rect.fromCenter(
      center: Offset(
        inside(overlay.x * frame.width, size.width / 2, frame.width),
        inside(overlay.y * frame.height, size.height / 2, frame.height),
      ),
      width: size.width,
      height: size.height,
    );
    _textAt = padding.deflateRect(rect).topLeft;
  }

  final TextOverlay overlay;
  final Size frame;
  final double length;

  /// Where the settled text sits in the frame.
  late final Rect rect;

  late final TextPainter _measure;
  late final Offset _textAt;

  static const _margin = 0.03;
  static const _lineWidth = 0.9;
  static const _moveSeconds = 0.35;

  /// Typed letters or words come in at most this many steps.
  static const _maxSteps = 60;

  static Color colorOf(TextTint tint) => switch (tint) {
    .white => const Color(0xFFFFFFFF),
    .black => const Color(0xFF000000),
    .yellow => const Color(0xFFFFE600),
    .orange => const Color(0xFFFF8A00),
    .red => const Color(0xFFFF2D46),
    .pink => const Color(0xFFFF4FB4),
    .purple => const Color(0xFF8B5CF6),
    .blue => const Color(0xFF2E7BFF),
    .cyan => const Color(0xFF25F4EE),
    .green => const Color(0xFF2BE36B),
  };

  double get _em => math.max(1, overlay.size * frame.shortestSide);

  /// Everything it can cover, with room for glow and movement.
  Rect get bounds => rect.inflate(_em).intersect(Offset.zero & frame);

  /// The letters or words that come in one by one; 1 for other motions.
  int get _count => switch (overlay.motion) {
    .typewriter => overlay.text.characters.length,
    .words => RegExp(r'\S+').allMatches(overlay.text).length,
    _ => 1,
  };

  int get _steps => _count.clamp(1, _maxSteps);

  bool get _isTyped => overlay.motion == .typewriter || overlay.motion == .words;

  double get _stepSeconds => switch (overlay.motion) {
    .words => math.min(0.35, length * 0.7 / _steps),
    _ => math.min(0.07, length * 0.7 / _steps),
  };

  /// How long it takes to settle, and the pictures a second that takes.
  double get introSeconds => switch (overlay.motion) {
    .none => 0,
    .typewriter || .words => _stepSeconds * (_steps - 1),
    _ => math.min(_moveSeconds, length / 3),
  };

  double get introRate => _isTyped ? 1 / _stepSeconds : 30;

  /// How long it fades out at the end.
  double get outroSeconds => _isTyped || overlay.motion == .none ? 0 : math.min(0.25, length / 3);

  /// Draws it [seconds] after it came in; null draws it settled.
  void paint(Canvas canvas, {double? seconds}) {
    final now = seconds ?? introSeconds;
    final intro = introSeconds == 0 ? 1.0 : (now / introSeconds).clamp(0.0, 1.0);
    final left = seconds == null || outroSeconds == 0 ? 1.0 : ((length - now) / outroSeconds).clamp(0.0, 1.0);
    final opacity = (_isTyped ? 1.0 : intro) * left;
    if (opacity <= 0) {
      return;
    }
    if (opacity < 1) {
      canvas.saveLayer(bounds, Paint()..color = Color.fromRGBO(0, 0, 0, opacity));
    } else {
      canvas.save();
    }
    switch (overlay.motion) {
      case .slideUp:
        canvas.translate(0, _em * 0.8 * (1 - Curves.easeOutCubic.transform(intro)));
      case .pop:
        final scale = 0.4 + 0.6 * Curves.easeOutBack.transform(intro);
        canvas
          ..translate(rect.center.dx, rect.center.dy)
          ..scale(scale)
          ..translate(-rect.center.dx, -rect.center.dy);
      case _:
        break;
    }
    // A hair over the step, so rounding never shows one too few.
    final step = _isTyped && seconds != null ? math.min(_steps, (now / _stepSeconds + 0.01).floor() + 1) : _steps;
    _draw(canvas, (_count * step / _steps).ceil());
    canvas.restore();
  }

  void _draw(Canvas canvas, int shown) {
    final color = colorOf(overlay.tint);
    final isDark = color.computeLuminance() < 0.2;
    const black = Color(0xFF000000);
    const white = Color(0xFFFFFFFF);
    Shadow shadow(double opacity) => Shadow(
      color: (isDark ? white : black).withValues(alpha: opacity),
      blurRadius: _em * 0.12,
      offset: Offset(0, _em * 0.04),
    );
    void background(Color color) =>
        canvas.drawRRect(.fromRectAndRadius(rect, .circular(_em * 0.22)), Paint()..color = color);
    void text(TextStyle style) {
      _painter(style, shown)
        ..paint(canvas, _textAt)
        ..dispose();
    }

    switch (overlay.look) {
      case .shadow:
        text(TextStyle(color: color, shadows: [shadow(0.7)]));
      case .outline:
        final stroke = Paint()
          ..style = .stroke
          ..strokeWidth = _em * 0.16
          ..strokeJoin = .round
          ..color = isDark ? white : black;
        text(TextStyle(foreground: stroke));
        text(TextStyle(color: color));
      case .box:
        background((isDark ? white : black).withValues(alpha: 0.65));
        text(TextStyle(color: color));
      case .label:
        background(color);
        text(TextStyle(color: color.computeLuminance() > 0.4 ? black : white));
      case .neon:
        text(
          TextStyle(
            color: Color.lerp(color, white, 0.75),
            shadows: [
              for (final blur in [0.1, 0.25, 0.5]) Shadow(color: color, blurRadius: _em * blur),
            ],
          ),
        );
      case .faint:
        text(TextStyle(color: color.withValues(alpha: 0.6), shadows: [shadow(0.3)]));
    }
  }

  /// The whole text laid out, with only its first [shown] letters or words
  /// visible, so nothing moves while it's typed.
  TextPainter _painter(TextStyle style, int shown) {
    final (family, fallback, weight) = switch (overlay.font) {
      .bold => ('PlusJakartaSans', const <String>[], FontWeight.w800),
      .clean => ('Inter', const <String>[], FontWeight.w600),
      .serif => ('Georgia', const ['Times New Roman', 'Noto Serif', 'DejaVu Serif', 'serif'], FontWeight.w700),
      .typewriter => ('Courier New', const ['Courier', 'DejaVu Sans Mono', 'monospace'], FontWeight.w700),
    };
    final base = TextStyle(
      fontFamily: family,
      fontFamilyFallback: fallback,
      fontWeight: weight,
      fontSize: _em,
      height: 1.2,
    );
    final end = switch (overlay.motion) {
      .typewriter => overlay.text.characters.take(shown).toString().length,
      .words => RegExp(r'\S+').allMatches(overlay.text).take(shown).lastOrNull?.end ?? 0,
      _ => overlay.text.length,
    };
    return TextPainter(
      text: TextSpan(
        style: base,
        children: [
          TextSpan(text: overlay.text.substring(0, end), style: style),
          if (end < overlay.text.length)
            TextSpan(
              text: overlay.text.substring(end),
              style: const TextStyle(color: Color(0x00000000)),
            ),
        ],
      ),
      textAlign: .center,
      textDirection: .ltr,
    )..layout(maxWidth: frame.width * _lineWidth);
  }

  void dispose() => _measure.dispose();
}
