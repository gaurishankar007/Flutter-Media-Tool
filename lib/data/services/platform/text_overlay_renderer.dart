import 'dart:io';
import 'dart:ui' as ui;

import 'package:injectable/injectable.dart';
import 'package:media_tool/core/utils/text_overlay_art.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:path/path.dart' as p;

/// Numbered PNGs (`pattern`, for ffmpeg) laid over the video at `x`, `y` from
/// `from` to `to` (seconds), `rate` a second; the last one stays.
typedef TextPictures = ({String pattern, double rate, double from, double to, int x, int y});

/// Draws the video editor's texts for the export. Drawn by Flutter and not by
/// ffmpeg's `drawtext`, so every script and emoji works and the saved video
/// matches the preview. Throws; runners call it inside `attempt`.
@lazySingleton
final class TextOverlayRenderer() {
  static const _outroRate = 30.0;

  /// The pictures of [text], on screen [from]–[to] in a frame of [width] ×
  /// [height], written to [dir] as `<name>-…png`.
  Future<List<TextPictures>> render(
    TextOverlay text, {
    required double from,
    required double to,
    required int width,
    required int height,
    required String dir,
    required String name,
  }) async {
    final length = to - from;
    final art = TextOverlayArt(text, frame: ui.Size(width.toDouble(), height.toDouble()), length: length);
    try {
      final area = ui.Rect.fromLTRB(
        art.bounds.left.floorToDouble(),
        art.bounds.top.floorToDouble(),
        art.bounds.right.ceilToDouble(),
        art.bounds.bottom.ceilToDouble(),
      );
      if (area.width < 1 || area.height < 1) {
        return const [];
      }
      Future<TextPictures> series(String part, List<double?> moments, double rate, double from, double to) async {
        for (final (index, seconds) in moments.indexed) {
          await _write(art, area, seconds, p.join(dir, '$name-$part-${index.toString().padLeft(3, '0')}.png'));
        }
        return (
          pattern: p.join(dir, '$name-$part-%03d.png'),
          rate: rate,
          from: from,
          to: to,
          x: area.left.toInt(),
          y: area.top.toInt(),
        );
      }

      final intro = (art.introSeconds * art.introRate).round();
      final outro = (art.outroSeconds * _outroRate).round();
      final outroFrom = to - outro / _outroRate;
      return [
        await series(
          'in',
          [for (var index = 0; index < intro; index++) index / art.introRate, null],
          art.introRate,
          from,
          outroFrom,
        ),
        if (outro > 0)
          await series(
            'out',
            [for (var index = 0; index < outro; index++) length - (outro - index) / _outroRate],
            _outroRate,
            outroFrom,
            to,
          ),
      ];
    } finally {
      art.dispose();
    }
  }

  Future<void> _write(TextOverlayArt art, ui.Rect area, double? seconds, String path) async {
    final recorder = ui.PictureRecorder();
    art.paint(ui.Canvas(recorder)..translate(-area.left, -area.top), seconds: seconds);
    final picture = recorder.endRecording();
    final image = await picture.toImage(area.width.toInt(), area.height.toInt());
    picture.dispose();
    final bytes = await image.toByteData(format: .png);
    image.dispose();
    await File(path).writeAsBytes(bytes!.buffer.asUint8List());
  }
}
