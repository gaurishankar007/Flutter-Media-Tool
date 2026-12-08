import 'dart:math' as math;

import 'package:injectable/injectable.dart';
import 'package:media_tool/data/services/platform/media_engine/builders/ffmpeg_command_builder.dart';
import 'package:media_tool/data/services/platform/media_engine/engine_event.dart';
import 'package:media_tool/data/services/platform/media_engine/media_engine.dart';
import 'package:media_tool/data/services/platform/media_engine/parsers/ffmpeg_info_parser.dart';

/// Catches a video or audio file that ended early while its tool still said
/// it succeeded (iOS stops the hardware encoder when the app leaves the
/// screen, and ffmpeg then closes a shorter file cleanly).
@lazySingleton
final class OutputLengthCheck({required final MediaEngine _engine}) {
  /// Gap allowed before a file counts as short: containers round their
  /// durations and audio can be a little shorter than the video.
  static const _minGapSeconds = 3.0;
  static const _gapFraction = 0.02;

  /// Whether [path] is clearly shorter than [expectedSeconds]. Unknown
  /// lengths (unreadable file, no expected length) are never short.
  Future<bool> isShort(String jobId, String path, double? expectedSeconds) async {
    if (expectedSeconds == null || expectedSeconds <= 0) {
      return false;
    }
    final actual = await durationOf(jobId, path);
    if (actual == null) {
      return false;
    }
    final allowed = math.max(_minGapSeconds, expectedSeconds * _gapFraction);
    return actual < expectedSeconds - allowed;
  }

  /// [path]'s length in seconds from `ffmpeg -i`, or null when it can't be read.
  Future<double?> durationOf(String jobId, String path) async {
    var output = '';
    // With no output file ffmpeg prints the input summary and "fails".
    await for (final event in _engine.ffmpeg('length-$jobId', FfmpegCommandBuilder.probe(path))) {
      if (event case EngineFailed(output: final text) || EngineLine(:final text)) {
        output += '$text\n';
      }
    }
    return FfmpegInfoParser.parse(output)?.durationSeconds;
  }
}
