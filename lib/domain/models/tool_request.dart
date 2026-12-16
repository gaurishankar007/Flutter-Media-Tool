import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/convert_format.dart';
import 'package:media_tool/domain/models/crop_rect.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/domain/models/video_edit.dart';

/// One run of a tool from the Tools tab. The PDF editor runs
/// on PDFium; GIF, video and image tools run ffmpeg.
/// See docs/features/tools.md.
sealed class const ToolRequest() extends Equatable {
  /// The picked inputs, in the user's order.
  List<LocalMediaInfo> get sources;

  /// What the outputs are.
  MediaKind get outputKind;

  /// Whether the run uses ffmpeg (and so waits for the shared ffmpeg slot).
  bool get usesFfmpeg => this is MediaToolRequest;
}

sealed class const MediaToolRequest() extends ToolRequest;

/// The PDF editor's pages, saved as [export] says. Runs on PDFium (pdfrx) and
/// the `pdf` package.
final class const EditPdfRequest({required final List<PdfEditPage> pages, final PdfExport export = const PdfExport()})
    extends ToolRequest {
  /// Every file the pages come from, in order of appearance.
  @override
  List<LocalMediaInfo> get sources => {for (final page in pages) page.source.path: page.source}.values.toList();

  @override
  MediaKind get outputKind => export.output == .images ? .photo : .document;

  /// The PDF when [pages] are all of its pages, untouched: it needn't be
  /// rebuilt, so its links, forms and bookmarks survive.
  LocalMediaInfo? get untouchedPdf {
    final source = pages.first.source;
    final untouched =
        !pages.first.isImage &&
        pages.length == source.pageCount &&
        pages.indexed.every(
          (entry) => entry.$2.source.path == source.path && entry.$2.index == entry.$1 && entry.$2.quarterTurns == 0,
        );
    return untouched ? source : null;
  }

  @override
  List<Object?> get props => [pages, export];
}

/// A part of a video ([startSeconds]–[endSeconds]) → an animated GIF.
final class const VideoToGifRequest({
  required final LocalMediaInfo source,
  required final double startSeconds,
  required final double endSeconds,
  final int fps = 12,
  final int width = 480,
}) extends MediaToolRequest {
  @override
  List<LocalMediaInfo> get sources => [source];

  @override
  MediaKind get outputKind => .photo;

  double get durationSeconds => endSeconds - startSeconds;

  @override
  List<Object?> get props => [source, startSeconds, endSeconds, fps, width];
}

/// Images → an animated GIF, [secondsPerImage] each, on a canvas [width]
/// wide shaped like the first image.
final class const ImagesToGifRequest({
  @override required final List<LocalMediaInfo> sources,
  final double secondsPerImage = 1,
  final int width = 480,
}) extends MediaToolRequest {
  @override
  MediaKind get outputKind => .photo;

  @override
  List<Object?> get props => [sources, secondsPerImage, width];
}

/// An animated GIF → an MP4 that plays everywhere.
final class const GifToVideoRequest({required final LocalMediaInfo source}) extends MediaToolRequest {
  @override
  List<LocalMediaInfo> get sources => [source];

  @override
  MediaKind get outputKind => .video;

  @override
  List<Object?> get props => [source];
}

/// The video editor's timeline → one MP4: clips cut and joined, their own
/// sound kept, lowered or removed, and up to two lanes of added sound mixed
/// in. Streams are copied when nothing needs re-encoding.
final class const EditVideoRequest({required final VideoEdit edit}) extends MediaToolRequest {
  @override
  List<LocalMediaInfo> get sources => edit.sources;

  @override
  MediaKind get outputKind => .video;

  List<TimelineClip> get clips => separate ? edit.video : edit.joinedVideo;

  List<TimelineClip> get sounds => edit.heardSounds;

  List<TextOverlay> get texts => edit.shownTexts;

  double volumeOf(TimelineClip clip) => edit.volumeOf(.video, clip);

  /// One file per clip. Added sound runs across clips, so it needs one video.
  bool get separate => edit.savesSeparately;

  bool get canSeparate => edit.canSeparate;

  /// Clips from several files: all are fitted to the first one's shape.
  bool get mixesSources => clips.any((clip) => clip.source.path != clips.first.source.path);

  /// Clips that don't all have the first one's shape: other files, or parts of
  /// one file turned differently.
  bool get mixesShapes =>
      mixesSources || clips.any((clip) => clip.quarterTurns.isOdd != clips.first.quarterTurns.isOdd);

  /// A clip is turned, zoomed, filtered or put in another shape, so its picture is redrawn.
  bool get redraws => clips.any((clip) => clip.filter != .none || edit.reframes(clip));

  /// Each file is one clip with its sound as it is or gone, so the streams can
  /// be copied (cuts then land on keyframes) unless exact is asked for.
  bool get canCopy =>
      (separate || clips.length == 1) &&
      sounds.isEmpty &&
      texts.isEmpty &&
      !redraws &&
      clips.every((clip) => volumeOf(clip) == 1 || volumeOf(clip) == 0);

  bool get copies => canCopy && !(edit.exact && cuts);

  /// Anything shorter than its source: only then does an exact cut differ.
  bool get cuts => clips.any((clip) => !clip.isWhole);

  /// Only the sound changes on one whole video: its picture is copied.
  bool get copiesPicture =>
      !copies &&
      !redraws &&
      texts.isEmpty &&
      clips.length == 1 &&
      clips.single.isWhole &&
      clips.single.source.hasIphoneVideo;

  /// The output would be the source as it is.
  bool get changesNothing =>
      clips.length == 1 &&
      sounds.isEmpty &&
      texts.isEmpty &&
      !redraws &&
      clips.single.isWhole &&
      (volumeOf(clips.single) == 1 || !clips.single.source.hasAudio);

  @override
  List<Object?> get props => [edit];
}

/// One image, edited in one go: cropped to [crop], scaled to exactly [width] ×
/// [height] (the cropped picture before the turn; null keeps its size), turned
/// [quarterTurns] clockwise and flipped, saved as [format].
final class const EditImageRequest({
  required final LocalMediaInfo source,
  final CropRect? crop,
  final int? width,
  final int? height,
  final int quarterTurns = 0,
  final bool flipHorizontal = false,
  final bool flipVertical = false,
  final ConvertFormat format = .jpg,
}) extends MediaToolRequest {
  @override
  List<LocalMediaInfo> get sources => [source];

  @override
  MediaKind get outputKind => .photo;

  bool get changesNothing =>
      crop == null &&
      width == null &&
      quarterTurns == 0 &&
      !flipHorizontal &&
      !flipVertical &&
      (source.format == 'jpeg' ? 'jpg' : source.format) == format.extension;

  /// The picture left after the crop, before any resize; null when the
  /// image's size isn't known.
  ({int width, int height})? get croppedSize => switch ((source.width, source.height)) {
    (final width?, final height?) => (
      width: (width * (crop?.width ?? 1)).round(),
      height: (height * (crop?.height ?? 1)).round(),
    ),
    _ => null,
  };

  /// The saved image's size, after the turn.
  ({int width, int height})? get outputSize {
    final size = switch ((width, height)) {
      (final width?, final height?) => (width: width, height: height),
      _ => croppedSize,
    };
    return size == null || quarterTurns.isEven ? size : (width: size.height, height: size.width);
  }

  bool get upscales => (width ?? 0) > (croppedSize?.width ?? width ?? 0);

  @override
  List<Object?> get props => [source, crop, width, height, quarterTurns, flipHorizontal, flipVertical, format];
}
