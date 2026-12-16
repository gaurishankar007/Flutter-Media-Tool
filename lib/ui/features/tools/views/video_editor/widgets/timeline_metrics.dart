import 'package:media_tool/domain/models/video_edit.dart';

/// Where the timeline's rows sit. [compact] (phones) keeps them low but still
/// easy to touch.
final class const TimelineMetrics({required final bool compact}) {
  /// Room before 0:00, so the first clip's start handle can be grabbed.
  static const inset = 24.0;

  static const ruler = 32.0;
  static const gap = 4.0;

  double get video => compact ? 52 : 64;

  double get sound => compact ? 40 : 44;

  double get headerWidth => compact ? 48 : 140;

  double get soundTop => ruler + video + gap;

  /// Between the videos and their sound, where the transition buttons sit.
  double get joinCenter => soundTop - gap / 2;

  double top(TimelineLane lane) => switch (lane) {
    .video => ruler,
    .audio1 => soundTop + sound + gap,
    .audio2 => soundTop + (sound + gap) * 2,
  };

  double height(TimelineLane lane) => lane.isAudio ? sound : video;

  double get total => soundTop + (sound + gap) * 3;
}
