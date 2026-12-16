import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_transition.dart';

/// [before] going into [after], [progress] (0–1) of the way. Follows the maths
/// of the ffmpeg filters the export uses (`FfmpegCommandBuilder`), so the
/// preview looks like the saved video; glitch and blurs are close, not exact.
class const TransitionPicture({
  super.key,
  required final VideoTransition transition,
  required final double progress,
  required final Widget before,
  required final Widget after,
}) extends StatelessWidget {
  /// How far through the glitch each colour shift lasts, and its direction.
  static const _glitches = [(0.0, 0.2, 1), (0.25, 0.4, -1), (0.45, 0.65, 1), (0.75, 0.95, -1)];

  @override
  Widget build(BuildContext context) =>
      ClipRect(child: LayoutBuilder(builder: (context, constraints) => _picture(constraints.biggest)));

  Widget _picture(Size size) {
    final left = 1 - progress;
    return switch (transition) {
      .none || .crossfade => _stack([before, _faded(after, progress)]),
      .fadeBlack => _through(Colors.black, left),
      .flash => _through(Colors.white, left),
      .slide => _pushed(Offset(size.width, 0)),
      .slideBack => _pushed(Offset(-size.width, 0)),
      .swipeUp => _pushed(Offset(0, size.height)),
      .swipeDown => _pushed(Offset(0, -size.height)),
      .whip => _blurred(_pushed(Offset(size.width, 0)), size.width * _whipBlur),
      .whipUp => _blurred(_pushed(Offset(0, size.height)), size.width * _whipBlur, upright: true),
      .softWipe => _stack([before, _masked((_) => _soft(2 * left - 1))]),
      .wipe => _stack([
        before,
        ClipPath(
          clipper: _PathClipper((size) => Path()..addRect(.fromLTRB(size.width * left, 0, size.width, size.height))),
          child: after,
        ),
      ]),
      .zoom => _stack([
        Transform.scale(scale: 1 / math.max(0.02, _smooth(0.5, 1, left)), child: before),
        _faded(after, 1 - _smooth(0, 0.5, left)),
      ]),
      .blur => _blurred(_stack([before, _faded(after, progress)]), size.width * 0.15 * (1 - (2 * progress - 1).abs())),
      .glitch => _glitched(_stack([before, _faded(after, progress)]), size.width * 0.03),
      .circle => _stack([before, _masked((size) => _circle(size, (left - 0.5) * 3))]),
      .clock => _stack([before, ClipPath(clipper: _PathClipper((size) => _wedge(size, left)), child: after)]),
      .doors => _stack([before, _masked((_) => _doors(2 * left - 1))]),
      .shutter => _stack([before, _masked((_) => _doors(2 * left - 1, upright: true))]),
      .iris => _cropped(
        Path()..addOval(
          .fromCircle(
            center: size.center(.zero),
            radius: math.pow((2 * left - 1).abs(), 3) * size.center(.zero).distance,
          ),
        ),
      ),
      .box => _cropped(
        Path()..addRect(
          .fromCenter(
            center: size.center(.zero),
            width: size.width * (2 * left - 1).abs(),
            height: size.height * (2 * left - 1).abs(),
          ),
        ),
      ),
      .squeeze => _stack([after, if (left > 0.001) Transform.scale(scaleY: left, child: before)]),
      .blinds => _stack([before, ClipPath(clipper: _PathClipper((size) => _slats(size, left)), child: after)]),
      .grey => _stack([
        _grey(before, 1 - _smooth(0.8, 1, left)),
        _faded(_grey(after, _smooth(0.2, 1, left)), progress),
      ]),
    };
  }

  double get _whipBlur => switch (progress) {
    > 0.25 && < 0.75 => 0.025,
    > 0.1 && < 0.9 => 0.017,
    _ => 0,
  };

  Widget _stack(List<Widget> children) => Stack(fit: .expand, children: children);

  Widget _faded(Widget child, double opacity) => Opacity(opacity: opacity.clamp(0, 1), child: child);

  /// Out to [color] and in from it.
  Widget _through(Color color, double left) => _stack([
    ColoredBox(color: color),
    if (_smooth(0.8, 1, left) * left case final opacity when opacity > 0) _faded(before, opacity),
    _faded(after, (1 - _smooth(0.2, 1, left)) * progress),
  ]);

  /// [after] comes in from [from] and pushes [before] out.
  Widget _pushed(Offset from) => _stack([
    Transform.translate(offset: -from * progress, child: before),
    Transform.translate(offset: from * (1 - progress), child: after),
  ]);

  /// [before] shrinks into black as [path], then [after] grows out of it.
  Widget _cropped(Path path) => _stack([
    const ColoredBox(color: Colors.black),
    ClipPath(clipper: _PathClipper((_) => path), child: progress < 0.5 ? before : after),
  ]);

  /// [child] with [amount] (0–1) of its colour taken out.
  static Widget _grey(Widget child, double amount) => ColorFiltered(colorFilter: .saturation(1 - amount), child: child);

  Widget _blurred(Widget child, double sigma, {bool upright = false}) => ImageFiltered(
    enabled: sigma > 0.5,
    imageFilter: ui.ImageFilter.blur(
      sigmaX: upright ? 0 : math.max(0.5, sigma),
      sigmaY: upright ? math.max(0.5, sigma) : 0,
      tileMode: .clamp,
    ),
    child: child,
  );

  /// Red and cyan copies beside the picture, jumping from side to side.
  Widget _glitched(Widget child, double shift) {
    final side = _glitches.where((part) => progress >= part.$1 && progress < part.$2).firstOrNull?.$3;
    Widget ghost(Color color, double dx) => Transform.translate(
      offset: Offset(dx, 0),
      child: Opacity(
        opacity: 0.4,
        child: ColorFiltered(colorFilter: .mode(color, .modulate), child: child),
      ),
    );
    return _stack([
      child,
      if (side != null) ...[ghost(Colors.redAccent, -shift * side), ghost(Colors.cyanAccent, shift * side)],
    ]);
  }

  Widget _masked(Gradient Function(Size size) gradient) => ShaderMask(
    blendMode: .dstIn,
    shaderCallback: (bounds) => gradient(bounds.size).createShader(bounds),
    child: after,
  );

  /// Opens from the middle; distances are in half diagonals.
  static Gradient _circle(Size size, double edge) {
    final ramp = _ramp(edge);
    return RadialGradient(
      radius: size.center(.zero).distance / size.shortestSide,
      colors: [for (final (_, color) in ramp) color],
      stops: [for (final (distance, _) in ramp) distance],
    );
  }

  /// Comes in from the right; distances are in widths, from there.
  static Gradient _soft(double edge) {
    final ramp = _ramp(edge);
    return LinearGradient(
      begin: .centerRight,
      end: .centerLeft,
      colors: [for (final (_, color) in ramp) color],
      stops: [for (final (distance, _) in ramp) distance],
    );
  }

  /// Opens from the middle to both sides ([upright]: up and down); distances
  /// are in half widths.
  static Gradient _doors(double edge, {bool upright = false}) {
    final ramp = _ramp(edge);
    return LinearGradient(
      begin: upright ? .topCenter : .centerLeft,
      end: upright ? .bottomCenter : .centerRight,
      colors: [for (final (_, color) in ramp.reversed) color, for (final (_, color) in ramp) color],
      stops: [
        for (final (distance, _) in ramp.reversed) 0.5 - distance / 2,
        for (final (distance, _) in ramp) 0.5 + distance / 2,
      ],
    );
  }

  /// Distances from the middle (0–1) and how opaque [after] is there: fully up
  /// to -[edge], then fading out until 1 - [edge].
  static List<(double, Color)> _ramp(double edge) => [
    for (final distance in [0.0, (-edge).clamp(0.0, 1.0), (1 - edge).clamp(0.0, 1.0), 1.0])
      (distance, Colors.black.withValues(alpha: (1 - distance - edge).clamp(0, 1))),
  ];

  /// The part of a pie from 12 o'clock, clockwise, that [after] has taken.
  static Path _wedge(Size size, double left) {
    final sweep = (math.pi - (left - 0.5) * math.pi * 2.5 - 0.5).clamp(0.0, math.pi * 2);
    if (sweep >= math.pi * 2 - 0.001) {
      return Path()..addRect(Offset.zero & size);
    }
    final circle = Rect.fromCircle(center: size.center(.zero), radius: size.longestSide);
    return Path()
      ..moveTo(size.width / 2, size.height / 2)
      ..arcTo(circle, -math.pi / 2, sweep, false)
      ..close();
  }

  /// Ten slats that open one after the other, from the right.
  static Path _slats(Size size, double left) {
    const count = 10;
    const steps = 8;
    final path = Path();
    for (var slat = 0; slat < count; slat++) {
      for (var step = 0; step < steps; step++) {
        final part = (step + 0.5) / steps;
        final x = (slat + part) / count;
        if (_smooth(-0.5, 0, x - left * 1.5) > part) {
          final width = size.width / count / steps;
          path.addRect(.fromLTWH((slat * steps + step) * width, 0, width + 0.5, size.height));
        }
      }
    }
    return path;
  }

  static double _smooth(double from, double to, double value) {
    final x = ((value - from) / (to - from)).clamp(0.0, 1.0);
    return x * x * (3 - 2 * x);
  }
}

final class _PathClipper(final Path Function(Size size) _path) extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _path(size);

  @override
  bool shouldReclip(_PathClipper old) => true;
}
