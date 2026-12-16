import 'dart:math' as math;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/convert_format.dart';
import 'package:media_tool/domain/models/crop_rect.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/tool_request.dart';
import 'package:media_tool/domain/models/video_clip.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';
import 'package:media_tool/ui/features/tools/models/crop_aspect.dart';
import 'package:media_tool/ui/features/tools/models/tool.dart';
import 'package:media_tool/ui/features/tools/providers/tool_sources/tool_sources_notifier.dart';

part 'tool_options_state.dart';

/// One [tool]'s options and the [ToolRequest] they make with its picked
/// files. Keep-alive per tool. See docs/features/tools.md#providers.
class ToolOptionsNotifier(final Tool tool) extends BaseNotifier<ToolOptionsState> {
  /// GIFs start as the first few seconds: long GIFs get very big.
  static const _gifSeconds = 5.0;
  static const _minSeconds = 0.2;

  /// Resize never makes a side longer than this.
  static const maxSide = 8000;

  List<LocalMediaInfo> _sources = const [];

  @override
  ToolOptionsState build() {
    _sources = ref.read(toolSourcesProvider(tool)).sources;
    ref.listen(toolSourcesProvider(tool).select((state) => state.sources), (previous, next) {
      final firstChanged = previous?.firstOrNull?.path != next.firstOrNull?.path;
      _sources = next;
      _emit(firstChanged ? _defaultsFor(next.firstOrNull, state) : state);
    });
    return _withRequest(_defaultsFor(_sources.firstOrNull, const ToolOptionsState()));
  }

  /// Applies a plain option change (format, fps…).
  void change(ToolOptionsState Function(ToolOptionsState state) edit) =>
      runFlow('tools.changeOption', () => _emit(edit(state)));

  /// The part of the video, kept inside it and at least a moment long.
  void setRange(double start, double end) => runFlow('tools.setRange', () {
    final duration = _duration;
    _emit(state.copyWith(start: start.clamp(0, duration), end: end.clamp(0, duration)));
  });

  /// Video to GIF: the part starts at [seconds] (Start here).
  void setRangeStart(double seconds) =>
      runFlow('tools.setRangeStart', () => _emitRange(_range.withStart(seconds, _duration, _minSeconds)));

  /// Video to GIF: the part ends at [seconds] (End here).
  void setRangeEnd(double seconds) =>
      runFlow('tools.setRangeEnd', () => _emitRange(_range.withEnd(seconds, _duration, _minSeconds)));

  void rotateImage(int quarterTurns) =>
      runFlow('tools.rotateImage', () => _emit(state.copyWith(quarterTurns: (state.quarterTurns + quarterTurns) % 4)));

  void _emit(ToolOptionsState next) => state = _withRequest(next);

  VideoClip get _range => VideoClip(start: state.start, end: state.end);

  void _emitRange(VideoClip range) => _emit(state.copyWith(start: range.start, end: range.end));

  double get _duration => _sources.firstOrNull?.durationSeconds ?? 0;

  /// Options that follow the file: the whole video (a GIF's first seconds).
  /// An image starts unedited, in its own format when it can be kept.
  ToolOptionsState _defaultsFor(LocalMediaInfo? source, ToolOptionsState options) {
    final duration = source?.durationSeconds ?? 0;
    if (tool == .editImage) {
      return ToolOptionsState(outputFormat: source?.format == 'png' ? .png : .jpg);
    }
    return options.copyWith(
      start: 0,
      end: tool == .videoToGif ? math.min(duration, _gifSeconds) : duration,
    );
  }

  ToolOptionsState _withRequest(ToolOptionsState options) {
    final sources = _sources;
    final source = sources.firstOrNull;
    if (source == null || sources.length < tool.minSources) {
      return options.withRequest(null);
    }
    final length = options.end - options.start;
    switch (tool) {
      case .videoToGif:
        if (length < _minSeconds) {
          return options.withRequest(null, problem: ToolsMessages.noLength);
        }
        return options.withRequest(
          VideoToGifRequest(
            source: source,
            startSeconds: options.start,
            endSeconds: options.end,
            fps: options.fps,
            width: options.gifWidth,
          ),
        );
      case .imagesToGif:
        return options.withRequest(
          ImagesToGifRequest(sources: sources, secondsPerImage: options.secondsPerImage, width: options.gifWidth),
        );
      case .gifToVideo:
        return options.withRequest(GifToVideoRequest(source: source));
      // The editors have their own state and requests (VideoEditorNotifier, PdfEditorNotifier).
      case .editVideo || .editPdf:
        return options.withRequest(null);
      case .editImage:
        final (width, height) = (source.width, source.height);
        final ratio = options.cropAspect.ratio;
        // The crop happens before the turn: a sideways turn swaps the shape.
        final crop = ratio == null || width == null || height == null
            ? null
            : CropRect.centered(
                aspect: options.quarterTurns.isOdd ? 1 / ratio : ratio,
                imageWidth: width,
                imageHeight: height,
              );
        final size = width == null || height == null || options.scalePercent == 100
            ? null
            : scaledSize(
                (width * (crop?.width ?? 1)).round(),
                (height * (crop?.height ?? 1)).round(),
                options.scalePercent,
              );
        final request = EditImageRequest(
          source: source,
          crop: crop,
          width: size?.width,
          height: size?.height,
          quarterTurns: options.quarterTurns,
          flipHorizontal: options.flipHorizontal,
          flipVertical: options.flipVertical,
          format: options.outputFormat,
        );
        if (request.changesNothing) {
          return options.withRequest(null, problem: ToolsMessages.noChanges);
        }
        return options.withRequest(request);
    }
  }

  /// [width] × [height] at [percent], even, with the long side at most [maxSide].
  static ({int width, int height}) scaledSize(int width, int height, int percent) {
    var scale = percent / 100;
    final longSide = math.max(width, height);
    if (longSide * scale > maxSide) {
      scale = maxSide / longSide;
    }
    return (width: math.max(2, (width * scale / 2).round() * 2), height: math.max(2, (height * scale / 2).round() * 2));
  }
}

final toolOptionsProvider = NotifierProvider.family(ToolOptionsNotifier.new);
