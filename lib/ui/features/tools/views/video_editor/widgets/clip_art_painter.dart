import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/timeline_art.dart';

/// Draws the part of a source's filmstrip or waveform that a clip shows.
/// `from` and `to` are fractions of the source.
final class ClipArtPainter({
  required final ui.Image _image,
  required final double _from,
  required final double _to,

  /// Waveform: tinted and stretched. Null: a filmstrip, its stills repeated
  /// at their own shape.
  final Color? _tint,

  /// Filmstrip: how each still is turned (clockwise), then mirrored.
  final int _quarterTurns = 0,
  final bool _mirrored = false,
}) extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final visible = canvas.getLocalClipBounds().intersect(Offset.zero & size);
    if (visible.isEmpty) {
      return;
    }
    final width = _image.width.toDouble();
    final height = _image.height.toDouble();
    if (_tint case final tint?) {
      canvas.drawImageRect(
        _image,
        Rect.fromLTRB(_from * width, 0, _to * width, height),
        Offset.zero & size,
        Paint()..colorFilter = ColorFilter.mode(tint, .srcIn),
      );
      return;
    }
    final frameWidth = width / TimelineArt.frames;
    // A still before it's turned: sideways, its width fills the lane's height.
    final scale = size.height / (_quarterTurns.isOdd ? frameWidth : height);
    final still = Rect.fromCenter(center: .zero, width: frameWidth * scale, height: height * scale);
    final tileWidth = _quarterTurns.isOdd ? still.height : still.width;
    final paint = Paint()..filterQuality = .medium;
    for (var x = (visible.left / tileWidth).floor() * tileWidth; x < visible.right; x += tileWidth) {
      final at = _from + (_to - _from) * ((x + tileWidth / 2) / size.width).clamp(0, 1);
      final frame = (at * TimelineArt.frames).floor().clamp(0, TimelineArt.frames - 1);
      canvas
        ..save()
        ..translate(x + tileWidth / 2, size.height / 2)
        ..scale(_mirrored ? -1 : 1, 1)
        ..rotate(_quarterTurns * math.pi / 2)
        ..drawImageRect(_image, Rect.fromLTWH(frame * frameWidth, 0, frameWidth, height), still, paint)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(ClipArtPainter old) =>
      old._image != _image ||
      old._from != _from ||
      old._to != _to ||
      old._tint != _tint ||
      old._quarterTurns != _quarterTurns ||
      old._mirrored != _mirrored;
}
