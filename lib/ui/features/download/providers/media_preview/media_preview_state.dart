part of 'media_preview_notifier.dart';

/// A playlist / channel group and its videos (indexes into `info.entries`).
typedef ListGroup = ({ListCategory category, List<int> indexes});

/// `idle`: no preview open.
enum PreviewStatus { idle, waitingForEngine, loading, loaded, failed }

final class const MediaPreviewState({
  final PreviewStatus previewStatus = .idle,

  /// The link being previewed, as passed to `start`.
  final String? url,

  /// The link is a YouTube playlist or channel (the loading text says so).
  final bool isListLink = false,
  final MediaInfo? info,
  final MediaKind kind = .video,

  /// Index into `info.videoOptions`.
  final int optionIndex = 0,
  final AudioQuality audioQuality = .kbps320,
  final bool iphoneCompatible = true,
  final String? errorText,

  /// Photos: indexes into `info.postMedia` that will be downloaded.
  final Set<int> selectedImages = const {},
  final bool slideshowVideo = false,

  /// Playlist / channel: the videos of each group (indexes into
  /// `info.entries`), in display order; empty groups are left out.
  final List<ListGroup> listGroups = const [],

  /// Playlist / channel: indexes into `info.entries` that will be downloaded.
  final Set<int> selectedEntries = const {},

  /// Playlist / channel: the quality cap for every chosen video.
  final VideoQuality listQuality = .p1080,
  super.status,
  super.message,
}) extends BaseState {
  bool get isOpen => previewStatus != .idle;

  VideoOption? get selectedOption {
    final options = info?.videoOptions ?? const <VideoOption>[];
    return optionIndex < options.length ? options[optionIndex] : null;
  }

  /// TikTok slideshows can become one MP4 with their music.
  bool get canMakeSlideshow => (info?.musicUrl != null) && (info?.hasPhotos ?? false);

  /// Every chosen item is a photo (button reads "photos", not "items").
  bool get selectedAllPhotos =>
      [for (final index in selectedImages) ?info?.postMedia.elementAtOrNull(index)]
          .every((media) => media.kind == .photo);

  /// iPhone-compatible output for this quality means a slow re-encode.
  bool get needsReencode => kind == .video && iphoneCompatible && !(selectedOption?.hasH264 ?? true);

  /// Playlist / channel: above 1080p YouTube rarely has H.264, so some videos
  /// may be re-encoded for iPhone after downloading.
  bool get mayReencodeList =>
      kind == .video && iphoneCompatible && (listQuality.resolution ?? _maxH264Resolution + 1) > _maxH264Resolution;

  static const _maxH264Resolution = 1080;

  /// Total length of the chosen playlist / channel videos (unknown lengths count as 0).
  int get selectedSeconds {
    final entries = info?.entries ?? const <ListEntry>[];
    return selectedEntries.fold(0, (sum, index) => sum + (entries.elementAtOrNull(index)?.durationSeconds ?? 0));
  }

  /// Playlist / channel: estimated size of the chosen videos from their
  /// lengths and the quality (typical bitrates, so roughly ±30 %). Videos with
  /// an unknown length (most Shorts) aren't counted; see [listSizeIsPartial].
  int get estimatedListBytes {
    final kbps = kind == .audio ? audioQuality.kbps : listQuality.typicalKbps;
    return selectedSeconds * kbps * 1000 ~/ 8;
  }

  /// Some chosen videos have no known length, so [estimatedListBytes] is a minimum.
  bool get listSizeIsPartial {
    final entries = info?.entries ?? const <ListEntry>[];
    return selectedEntries.any((index) => entries.elementAtOrNull(index)?.durationSeconds == null);
  }

  /// Estimated download size of the current choice.
  int? get estimatedBytes => switch (kind) {
    .audio when info?.durationSeconds != null => info!.durationSeconds! * audioQuality.kbps * 1000 ~/ 8,
    .audio => null,
    _ => selectedOption?.sizeFor(iphoneCompatible: iphoneCompatible),
  };

  MediaPreviewState copyWith({
    PreviewStatus? previewStatus,
    MediaInfo? info,
    MediaKind? kind,
    int? optionIndex,
    AudioQuality? audioQuality,
    bool? iphoneCompatible,
    String? errorText,
    Set<int>? selectedImages,
    bool? slideshowVideo,
    List<ListGroup>? listGroups,
    Set<int>? selectedEntries,
    VideoQuality? listQuality,
    StateStatus? status,
    StateMessage? message,
  }) => MediaPreviewState(
    previewStatus: previewStatus ?? this.previewStatus,
    url: url,
    isListLink: isListLink,
    info: info ?? this.info,
    kind: kind ?? this.kind,
    optionIndex: optionIndex ?? this.optionIndex,
    audioQuality: audioQuality ?? this.audioQuality,
    iphoneCompatible: iphoneCompatible ?? this.iphoneCompatible,
    errorText: errorText,
    selectedImages: selectedImages ?? this.selectedImages,
    slideshowVideo: slideshowVideo ?? this.slideshowVideo,
    listGroups: listGroups ?? this.listGroups,
    selectedEntries: selectedEntries ?? this.selectedEntries,
    listQuality: listQuality ?? this.listQuality,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [
    previewStatus,
    url,
    isListLink,
    info,
    kind,
    optionIndex,
    audioQuality,
    iphoneCompatible,
    errorText,
    selectedImages,
    slideshowVideo,
    listGroups,
    selectedEntries,
    listQuality,
    ...super.props,
  ];
}
