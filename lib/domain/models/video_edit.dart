import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/video_shape.dart';

/// The video editor's lanes. The video lane's clips carry their own sound;
/// the two audio lanes add more on top.
enum TimelineLane {
  video,
  audio1,
  audio2;

  bool get isAudio => this != video;

  static const audioLanes = [audio1, audio2];
}

/// A part of [source] ([start]–[end], seconds into it) placed [at] seconds
/// into the edited video.
final class const TimelineClip({
  required final String id,
  required final LocalMediaInfo source,
  required final double start,
  required final double end,
  final double at = 0,

  /// 0 (no sound) to 1.
  final double volume = 1,

  /// Video: how much closer than fitting the frame, 1 to [maxZoom].
  final double zoom = 1,

  /// Video: which part shows where the picture is bigger than the frame, from
  /// -1 (left, top) to 1 (right, bottom).
  final double panX = 0,
  final double panY = 0,
}) extends Equatable {
  static const maxZoom = 4.0;

  double get length => end - start;

  double get endsAt => at + length;

  double get sourceSeconds => source.durationSeconds ?? 0;

  bool contains(double seconds) => seconds >= at && seconds < endsAt;

  /// The whole source, give or take a frame.
  bool get isWhole => start < 0.05 && end > sourceSeconds - 0.05;

  TimelineClip copyWith({
    String? id,
    double? start,
    double? end,
    double? at,
    double? volume,
    double? zoom,
    double? panX,
    double? panY,
  }) => TimelineClip(
    id: id ?? this.id,
    source: source,
    start: start ?? this.start,
    end: end ?? this.end,
    at: at ?? this.at,
    volume: volume ?? this.volume,
    zoom: zoom ?? this.zoom,
    panX: panX ?? this.panX,
    panY: panY ?? this.panY,
  );

  /// Shows the same part of the picture as [other].
  bool isFramedLike(TimelineClip other) => zoom == other.zoom && panX == other.panX && panY == other.panY;

  @override
  List<Object?> get props => [id, source, start, end, at, volume, zoom, panX, panY];
}

/// Everything on the video editor's timeline. Video clips always follow each
/// other without gaps; sounds sit anywhere but never overlap inside a lane.
/// See docs/features/tools.md.
final class const VideoEdit({
  final List<TimelineClip> video = const [],
  final List<TimelineClip> audio1 = const [],
  final List<TimelineClip> audio2 = const [],

  /// Lanes whose sound is switched off ([TimelineLane.video]: the videos' own sound).
  final Set<TimelineLane> muted = const {},

  /// The shape of the saved video.
  final VideoShape shape = .original,

  /// A new [shape] is filled, cutting off what sticks out; otherwise the whole
  /// picture fits, with black bars.
  final bool fills = true,

  /// Save each video clip as its own file (only without added sound).
  final bool separate = false,

  /// Re-encode even when the streams could be copied.
  final bool exact = false,
}) extends Equatable {
  /// The shortest a clip can get.
  static const minSeconds = 0.2;

  List<TimelineClip> lane(TimelineLane lane) => switch (lane) {
    .video => video,
    .audio1 => audio1,
    .audio2 => audio2,
  };

  double get videoSeconds => video.lastOrNull?.endsAt ?? 0;

  /// The video, or further when a sound goes on after it.
  double get totalSeconds =>
      [...audio1, ...audio2].fold(videoSeconds, (longest, clip) => math.max(longest, clip.endsAt));

  (TimelineLane, TimelineClip)? find(String? id) {
    for (final name in TimelineLane.values) {
      for (final clip in lane(name)) {
        if (clip.id == id) {
          return (name, clip);
        }
      }
    }
    return null;
  }

  /// How loud [clip] plays: 0 when it has no sound or its lane is muted.
  double volumeOf(TimelineLane lane, TimelineClip clip) =>
      muted.contains(lane) || !clip.source.hasAudio ? 0 : clip.volume;

  /// Added sounds that are heard: not silent, and starting before the video ends.
  List<TimelineClip> get heardSounds => [
    for (final name in TimelineLane.audioLanes)
      for (final clip in lane(name))
        if (volumeOf(name, clip) > 0 && clip.at < videoSeconds - 0.01) clip,
  ];

  /// [separate], and possible: added sound runs across clips, so it needs one video.
  bool get savesSeparately => separate && canSeparate;

  bool get canSeparate => video.length > 1 && heardSounds.isEmpty;

  /// The video whose size the frame of [clip] follows.
  LocalMediaInfo frameSourceOf(TimelineClip clip) => savesSeparately ? clip.source : video.first.source;

  /// The size of [clip]'s whole picture in a frame of [frameRatio], as parts of
  /// the frame's sides: over 1 is cut off (see [TimelineClip.panX]), under 1
  /// leaves bars. The preview and the export both use it.
  ({double width, double height}) pictureOf(
    TimelineClip clip, {
    required double frameRatio,
    required double sourceRatio,
  }) {
    final relative = sourceRatio / frameRatio;
    final covers = fills && shape != .original;
    final (width, height) = (relative > 1) == covers ? (relative, 1.0) : (1.0, 1 / relative);
    return (width: width * clip.zoom, height: height * clip.zoom);
  }

  /// Whether [clip]'s picture is zoomed or put in another shape than its own.
  bool reframes(TimelineClip clip) {
    if (clip.zoom > 1.001) {
      return true;
    }
    final ratio = shape.ratio;
    final own = clip.source.ratio;
    return ratio != null && (own == null || (own / ratio - 1).abs() > 0.01);
  }

  /// This edit with [clips] in [lane]: video clips are laid end to end, sounds
  /// sorted by when they start.
  VideoEdit withLane(TimelineLane lane, List<TimelineClip> clips) {
    switch (lane) {
      case .video:
        var at = 0.0;
        final packed = <TimelineClip>[];
        for (final clip in clips) {
          packed.add(clip.copyWith(at: at));
          at += clip.length;
        }
        return copyWith(video: packed);
      case .audio1:
        return copyWith(audio1: _sorted(clips));
      case .audio2:
        return copyWith(audio2: _sorted(clips));
    }
  }

  /// This edit with the clip of the same id replaced by [clip].
  VideoEdit replacing(TimelineLane lane, TimelineClip clip) => withLane(lane, [
    for (final other in this.lane(lane))
      if (other.id == clip.id) clip else other,
  ]);

  /// [clip] showing [start]–[end] of its source, kept inside the source and
  /// (sounds) clear of its neighbours. The edge that didn't move stays put on
  /// the timeline; video clips close the gap once they're put back.
  TimelineClip trimmed(TimelineLane lane, TimelineClip clip, {double? start, double? end}) {
    var first = 0.0;
    var last = clip.sourceSeconds;
    if (lane.isAudio) {
      for (final other in this.lane(lane)) {
        if (other.id == clip.id) {
          continue;
        }
        if (other.at < clip.at) {
          first = math.max(first, clip.start - (clip.at - other.endsAt));
        } else {
          last = math.min(last, clip.end + (other.at - clip.endsAt));
        }
      }
      first = math.max(first, clip.start - clip.at);
    }
    final newStart = math.min(math.max(start ?? clip.start, first), clip.end - minSeconds);
    final newEnd = math.max(math.min(end ?? clip.end, last), newStart + minSeconds);
    return clip.copyWith(start: newStart, end: newEnd, at: clip.at + newStart - clip.start);
  }

  /// [clip] as close to [at] as the other sounds in [lane] leave room for.
  TimelineClip placed(TimelineLane lane, TimelineClip clip, double at) {
    final others = [
      for (final other in this.lane(lane))
        if (other.id != clip.id) other,
    ];
    final wanted = math.max<double>(0, at);
    bool fits(double at) =>
        at >= 0 && others.every((other) => at >= other.endsAt - 0.001 || at + clip.length <= other.at + 0.001);
    final spots = <double>[
      wanted,
      0,
      for (final other in others) ...[other.endsAt, other.at - clip.length],
    ].where(fits);
    final best = spots.reduce((a, b) => (a - wanted).abs() <= (b - wanted).abs() ? a : b);
    return clip.copyWith(at: best);
  }

  /// The video clips as they're exported: neighbours that go on where the one
  /// before stopped (a split with nothing removed) become one again.
  List<TimelineClip> get joinedVideo {
    final result = <TimelineClip>[];
    for (final clip in video) {
      if (result.lastOrNull case final last?
          when last.source.path == clip.source.path &&
              (last.end - clip.start).abs() < 0.001 &&
              last.isFramedLike(clip) &&
              volumeOf(.video, last) == volumeOf(.video, clip)) {
        result.last = last.copyWith(end: clip.end);
      } else {
        result.add(clip);
      }
    }
    return result;
  }

  /// Every source used, videos first, each once.
  List<LocalMediaInfo> get sources => [
    ...{
      for (final clip in [...video, ...audio1, ...audio2]) clip.source.path: clip.source,
    }.values,
  ];

  VideoEdit copyWith({
    List<TimelineClip>? video,
    List<TimelineClip>? audio1,
    List<TimelineClip>? audio2,
    Set<TimelineLane>? muted,
    VideoShape? shape,
    bool? fills,
    bool? separate,
    bool? exact,
  }) => VideoEdit(
    video: video ?? this.video,
    audio1: audio1 ?? this.audio1,
    audio2: audio2 ?? this.audio2,
    muted: muted ?? this.muted,
    shape: shape ?? this.shape,
    fills: fills ?? this.fills,
    separate: separate ?? this.separate,
    exact: exact ?? this.exact,
  );

  static List<TimelineClip> _sorted(List<TimelineClip> clips) => [...clips]..sort((a, b) => a.at.compareTo(b.at));

  @override
  List<Object?> get props => [video, audio1, audio2, muted, shape, fills, separate, exact];
}
