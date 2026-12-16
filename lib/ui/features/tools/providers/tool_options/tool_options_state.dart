part of 'tool_options_notifier.dart';

/// Every tool's options (each tool reads its own) and the request they make
/// with the picked files, or why there's none yet ([problem]).
final class const ToolOptionsState({
  // Video to GIF: the part, in seconds.
  final double start = 0,
  final double end = 0,
  final int fps = 12,
  final int gifWidth = 480,
  // Images to GIF.
  final double secondsPerImage = 1,
  // Image editor. Size: percent of the (cropped) original.
  final int scalePercent = 100,
  final int quarterTurns = 0,
  final bool flipHorizontal = false,
  final bool flipVertical = false,
  final CropAspect cropAspect = .original,
  final ConvertFormat outputFormat = .jpg,

  /// What the start button runs; null until the picks and options make sense.
  final ToolRequest? request,

  /// Why there's no [request] when the user can fix it (shown under the options).
  final String? problem,
  super.status,
  super.message,
}) extends BaseState {
  ToolOptionsState copyWith({
    double? start,
    double? end,
    int? fps,
    int? gifWidth,
    double? secondsPerImage,
    int? scalePercent,
    int? quarterTurns,
    bool? flipHorizontal,
    bool? flipVertical,
    CropAspect? cropAspect,
    ConvertFormat? outputFormat,
    StateMessage? message,
  }) => ToolOptionsState(
    start: start ?? this.start,
    end: end ?? this.end,
    fps: fps ?? this.fps,
    gifWidth: gifWidth ?? this.gifWidth,
    secondsPerImage: secondsPerImage ?? this.secondsPerImage,
    scalePercent: scalePercent ?? this.scalePercent,
    quarterTurns: quarterTurns ?? this.quarterTurns,
    flipHorizontal: flipHorizontal ?? this.flipHorizontal,
    flipVertical: flipVertical ?? this.flipVertical,
    cropAspect: cropAspect ?? this.cropAspect,
    outputFormat: outputFormat ?? this.outputFormat,
    request: request,
    problem: problem,
    status: status,
    message: message,
  );

  /// The same options with a new [request] and [problem].
  ToolOptionsState withRequest(ToolRequest? request, {String? problem}) => ToolOptionsState(
    start: start,
    end: end,
    fps: fps,
    gifWidth: gifWidth,
    secondsPerImage: secondsPerImage,
    scalePercent: scalePercent,
    quarterTurns: quarterTurns,
    flipHorizontal: flipHorizontal,
    flipVertical: flipVertical,
    cropAspect: cropAspect,
    outputFormat: outputFormat,
    request: request,
    problem: problem,
    status: status,
    message: message,
  );

  @override
  List<Object?> get props => [
    start,
    end,
    fps,
    gifWidth,
    secondsPerImage,
    scalePercent,
    quarterTurns,
    flipHorizontal,
    flipVertical,
    cropAspect,
    outputFormat,
    request,
    problem,
    ...super.props,
  ];
}
