import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/features/tools/hooks/playback_track.dart';
import 'package:video_player/video_player.dart';

/// Plays a [VideoEdit] without rendering it: one player per video and per
/// added sound, started, sought and silenced as the [position] passes their
/// clips. The video on screen leads; the clock and the sounds follow it.
class EditorPlayback(final TickerProvider _vsync) extends ChangeNotifier {
  /// Video players kept open: phones only have a few hardware decoders.
  static const _maxVideos = 3;

  /// How far (seconds) the clock or a sound may drift before it's corrected.
  static const _clockDrift = 0.15;
  static const _soundDrift = 0.25;

  /// Seconds into the edited video.
  final ValueNotifier<double> position = ValueNotifier(0);

  final Map<String, PlaybackTrack> _videos = {};
  final Map<(TimelineLane, String), PlaybackTrack> _sounds = {};

  VideoEdit _edit = const VideoEdit();
  Ticker? _ticker;
  Duration _lastTick = .zero;
  TimelineClip? _active;
  bool _activating = false;
  int _activation = 0;

  /// Ignores positions the player reported before a seek landed.
  double _settling = 0;
  bool _playing = false;
  bool _disposed = false;

  bool get isPlaying => _playing;

  VideoEdit get edit => _edit;

  double get duration => _edit.videoSeconds;

  /// The video clip under the playhead.
  TimelineClip? get clip => _active;

  /// The player showing [clip]; null while it loads or when it can't play.
  VideoPlayerController? get controller => switch (_videos[_active?.source.path]) {
    PlaybackTrack(ready: true, :final controller) => controller,
    _ => null,
  };

  bool get failed => _videos[_active?.source.path]?.failed ?? false;

  /// Follows a changed timeline, keeping the position.
  void update(VideoEdit edit) {
    if (_disposed) {
      return;
    }
    _edit = edit;
    final used = {
      for (final lane in TimelineLane.audioLanes)
        for (final clip in edit.lane(lane)) (lane, clip.source.path),
    };
    for (final key in [..._sounds.keys]) {
      if (!used.contains(key)) {
        _sounds.remove(key)!.dispose();
      }
    }
    for (final key in used) {
      _sounds.putIfAbsent(key, () => PlaybackTrack(key.$2));
    }
    final usedVideos = {for (final clip in edit.video) clip.source.path};
    for (final path in [..._videos.keys]) {
      if (!usedVideos.contains(path)) {
        _videos.remove(path)!.dispose();
      }
    }
    position.value = position.value.clamp(0, duration);
    final current = _clipAt(position.value);
    final before = _active;
    if (current != null &&
        before != null &&
        current.copyWith(volume: before.volume, zoom: before.zoom, panX: before.panX, panY: before.panY) == before) {
      // Only volumes, framing or other clips changed.
      _active = current;
      _videos[current.source.path]?.setVolume(edit.volumeOf(.video, current));
      _syncSounds();
      notifyListeners();
      return;
    }
    if (current == null) {
      pause();
    }
    _activate(current);
  }

  void toggle() => _playing ? pause() : play();

  void play() {
    if (_playing || _edit.video.isEmpty) {
      return;
    }
    if (position.value >= duration - 0.1) {
      position.value = 0;
    }
    _playing = true;
    _lastTick = .zero;
    (_ticker ??= _vsync.createTicker(_onTick)).start();
    _activate(_clipAt(position.value));
  }

  void pause() {
    _playing = false;
    _ticker?.stop();
    for (final track in [..._videos.values, ..._sounds.values]) {
      track.pause();
    }
    notifyListeners();
  }

  void seek(double seconds) {
    position.value = seconds.clamp(0, duration);
    _pauseSounds();
    _activate(_clipAt(position.value));
  }

  /// Shows the frame [seconds] into [clip]'s source while its edge is dragged.
  void previewFrame(TimelineClip clip, double seconds) {
    if (_playing) {
      pause();
    }
    _activation++;
    _activating = false;
    _active = clip;
    _video(clip.source.path).seek(seconds);
    notifyListeners();
  }

  void _onTick(Duration elapsed) {
    final passed = (elapsed - _lastTick).inMicroseconds / Duration.microsecondsPerSecond;
    _lastTick = elapsed;
    final clip = _active;
    if (clip == null) {
      pause();
      return;
    }
    final track = _videos[clip.source.path];
    if (_activating || track == null || !(track.ready || track.failed)) {
      _pauseSounds();
      return;
    }
    var next = position.value + passed;
    _settling = math.max(0, _settling - passed);
    if (track.takeReported() case final reported? when _settling == 0) {
      final actual = (clip.at + reported - clip.start).clamp(clip.at, clip.endsAt);
      if ((actual - next).abs() > _clockDrift) {
        next = actual;
      }
    }
    if (next < clip.endsAt - 0.001) {
      position.value = next;
      _syncSounds();
      return;
    }
    final index = _edit.video.indexWhere((other) => other.id == clip.id);
    final following = index < 0 ? null : _edit.video.elementAtOrNull(index + 1);
    if (following == null) {
      position.value = duration;
      pause();
      return;
    }
    position.value = following.at;
    final goesOn =
        following.source.path == clip.source.path && (following.start - clip.end).abs() < 0.05 && track.isPlaying;
    _activate(following, seamless: goesOn);
  }

  /// Puts [clip]'s player at the position, and plays it when playing.
  /// [seamless] when it's already there (a split with nothing removed).
  Future<void> _activate(TimelineClip? clip, {bool seamless = false}) async {
    final activation = ++_activation;
    _active = clip;
    if (clip == null) {
      _activating = false;
      notifyListeners();
      return;
    }
    final track = _video(clip.source.path);
    for (final other in _videos.values) {
      if (other != track) {
        other.pause();
      }
    }
    track.setVolume(_edit.volumeOf(.video, clip));
    if (!seamless) {
      _activating = true;
      if (!_playing) {
        track.pause();
      }
      notifyListeners();
      // The very end of a file has no frame to show.
      final offset = math.min(position.value - clip.at, math.max(0, clip.length - 0.05));
      await track.seek(clip.start + offset);
      if (_disposed || activation != _activation) {
        return;
      }
      _activating = false;
      _settling = 0.3;
    }
    if (_playing) {
      track.play();
      _prepareAfter(clip);
    }
    notifyListeners();
  }

  /// Opens the next clip's player early, so a cut to another file is quick.
  void _prepareAfter(TimelineClip clip) {
    final index = _edit.video.indexWhere((other) => other.id == clip.id);
    final next = index < 0 ? null : _edit.video.elementAtOrNull(index + 1);
    if (next != null && next.source.path != clip.source.path) {
      _video(next.source.path, keep: clip.source.path).seek(next.start);
    }
  }

  void _syncSounds() {
    final now = position.value;
    for (final lane in TimelineLane.audioLanes) {
      final clip = _edit.lane(lane).where((clip) => clip.contains(now)).firstOrNull;
      for (final MapEntry(:key, value: track) in _sounds.entries) {
        if (key.$1 != lane) {
          continue;
        }
        if (clip == null || key.$2 != clip.source.path || !_playing) {
          track.pause();
          continue;
        }
        track
          ..setVolume(_edit.volumeOf(lane, clip))
          ..follow(clip.start + now - clip.at, left: clip.endsAt - now, drift: _soundDrift);
      }
    }
  }

  void _pauseSounds() {
    for (final track in _sounds.values) {
      track.pause();
    }
  }

  TimelineClip? _clipAt(double seconds) =>
      _edit.video.where((clip) => clip.contains(seconds)).firstOrNull ?? _edit.video.lastOrNull;

  /// The player for [path], the most recently used last. Closes the oldest
  /// ones over the limit (never [keep]).
  PlaybackTrack _video(String path, {String? keep}) {
    final track = _videos.remove(path) ?? PlaybackTrack(path, onReady: _onReady);
    _videos[path] = track;
    for (final old in [..._videos.keys]) {
      if (_videos.length > _maxVideos && old != path && old != keep) {
        _videos.remove(old)!.dispose();
      }
    }
    return track;
  }

  void _onReady() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _activation++;
    _ticker?.dispose();
    for (final track in [..._videos.values, ..._sounds.values]) {
      track.dispose();
    }
    position.dispose();
    super.dispose();
  }
}
