import 'package:equatable/equatable.dart';

/// Pictures of a source for the video editor's timeline (absolute paths);
/// null when ffmpeg couldn't make one.
final class const TimelineArt({
  /// [frames] stills side by side in one JPG, spread evenly over the video.
  final String? filmstripPath,

  /// The whole sound as a white waveform PNG.
  final String? waveformPath,
}) extends Equatable {
  static const frames = 20;

  @override
  List<Object?> get props => [filmstripPath, waveformPath];
}
