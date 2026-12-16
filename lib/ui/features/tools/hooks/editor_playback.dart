import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/features/tools/hooks/playback_track.dart';
import 'package:video_player/video_player.dart';

/// A video file and which of its players.
typedef _VideoKey = (String path, int slot);

/// Plays a [VideoEdit] without rendering it: one player per video and per
/// added sound, started, sought and silenced as the [position] passes their
/// clips. The video on screen leads; the clock and the sounds follow it. During
/// a transition the clip that leaves leads, and the one that comes in follows.
class EditorPlayback(final TickerProvider _vsync) extends ChangeNotifier {
  /// Video players kept open: phones only have a few hardware decoders.
  static const _maxVideos = 3;

  /// How far (seconds) the clock or a sound may drift before it's corrected.
  static const _clockDrift = 0.15;
  static const _soundDrift = 0.25;

  /// Seconds into the edited video.
  final ValueNotifier<double> position = ValueNotifier(0);

  /// A file has a second player (slot 1) when two of its clips show
  /// at once in a transition.
  final Map<_VideoKey, PlaybackTrack> _videos = {};
  Map<String, _VideoKey> _keys = const {};
  final Map<(TimelineLane, String), PlaybackTrack> _sounds = {};

  VideoEdit _edit = const VideoEdit();
  Ticker? _ticker;
  Duration _lastTick = .zero;
  TimelineClip? _active;
  TimelineClip? _entering;

  /// Where [playRange] stops.
  double? _stopAt;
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

  /// The clip coming in over [clip] while the playhead is in their transition.
  TimelineClip? get entering => _entering;

  /// The player showing [entering], like [controller].
  VideoPlayerController? get enteringController => switch (_videos[_keyOf(_entering)]) {
    PlaybackTrack(ready: true, :final controller) => controller,
    _ => null,
  };

  /// How far the transition to [entering] is, 0 to 1.
  double get transitionProgress => switch ((_active, _entering)) {
    (final active?, final entering?) when active.endsAt > entering.at =>
      ((position.value - entering.at) / (active.endsAt - entering.at)).clamp(0, 1),
    _ => 0,
  };

  /// The player showing [clip]; null while it loads or when it can't play.
  VideoPlayerController? get controller => switch (_videos[_keyOf(_active)]) {
    PlaybackTrack(ready: true, :final controller) => controller,
    _ => null,
  };

  bool get failed => _videos[_keyOf(_active)]?.failed ?? false;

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
    final keyBefore = _keyOf(_active);
    _keys = _keysFor(edit);
    final usedVideos = {..._keys.values};
    for (final key in [..._videos.keys]) {
      if (!usedVideos.contains(key)) {
        _videos.remove(key)!.dispose();
      }
    }
    position.value = position.value.clamp(0, duration);
    final current = _clipAt(position.value);
    final before = _active;
    if (current != null &&
        before != null &&
        keyBefore == _keyOf(current) &&
        current.copyWith(
              volume: before.volume,
              zoom: before.zoom,
              panX: before.panX,
              panY: before.panY,
              quarterTurns: before.quarterTurns,
              mirrored: before.mirrored,
              transition: before.transition,
              transitionSeconds: before.transitionSeconds,
              filter: before.filter,
              filterAmount: before.filterAmount,
            ) ==
            before) {
      // Only volumes, framing, colours or other clips changed.
      _active = current;
      _syncEntering(seeks: true);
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

  /// Plays [from]–[to] only, to show a transition.
  void playRange(double from, double to) {
    pause();
    position.value = from.clamp(0, duration);
    play();
    _stopAt = to;
  }

  void pause() {
    _playing = false;
    _stopAt = null;
    _ticker?.stop();
    for (final track in [..._videos.values, ..._sounds.values]) {
      track.pause();
    }
    notifyListeners();
  }

  void seek(double seconds) {
    _stopAt = null;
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
    _entering = null;
    _video(_keyOf(clip)!).seek(seconds);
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
    final track = _videos[_keyOf(clip)];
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
      if (_stopAt case final stopAt? when next >= stopAt) {
        pause();
        return;
      }
      _syncEntering();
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
    if (_entering?.id == following.id) {
      // Already on screen and playing: it just takes the lead.
      position.value = clip.endsAt;
      _activate(following, seamless: _videos[_keyOf(following)]?.isPlaying ?? false);
      return;
    }
    position.value = following.at;
    final goesOn = _keyOf(following) == _keyOf(clip) && (following.start - clip.end).abs() < 0.05 && track.isPlaying;
    _activate(following, seamless: goesOn);
  }

  /// Puts [clip]'s player at the position, and plays it when playing.
  /// [seamless] when it's already there (a split with nothing removed).
  Future<void> _activate(TimelineClip? clip, {bool seamless = false}) async {
    final activation = ++_activation;
    _active = clip;
    _entering = _enteringAt(position.value);
    if (clip == null) {
      _activating = false;
      notifyListeners();
      return;
    }
    final track = _video(_keyOf(clip)!);
    for (final MapEntry(:key, value: other) in _videos.entries) {
      if (other != track && key != _keyOf(_entering)) {
        other.pause();
      }
    }
    if (!seamless) {
      _activating = true;
    }
    _syncEntering(seeks: true);
    if (!seamless) {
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
      _syncEntering();
      _prepareAfter(clip);
    }
    notifyListeners();
  }

  /// Opens the next clip's player early, so a cut to another file is quick.
  void _prepareAfter(TimelineClip clip) {
    final index = _edit.video.indexWhere((other) => other.id == clip.id);
    final next = index < 0 ? null : _edit.video.elementAtOrNull(index + 1);
    // Already in their transition: it's on its way.
    if (next != null && next.id != _entering?.id && _keyOf(next) != _keyOf(clip)) {
      _video(_keyOf(next)!, keep: _keyOf(clip)).seek(next.start);
    }
  }

  /// Starts, follows and mixes the clip that comes in during a transition.
  /// [seeks] puts a paused one at the position.
  void _syncEntering({bool seeks = false}) {
    final active = _active;
    final entering = _enteringAt(position.value);
    final changed = entering?.id != _entering?.id;
    _entering = entering;
    if (active != null) {
      // Equal power, like the export's acrossfade.
      _videos[_keyOf(active)]?.setVolume(_edit.volumeOf(.video, active) * math.cos(transitionProgress * math.pi / 2));
    }
    if (active != null && entering != null) {
      final now = entering.start + position.value - entering.at;
      final track = _video(_keyOf(entering)!, keep: _keyOf(active))
        ..setVolume(_edit.volumeOf(.video, entering) * math.sin(transitionProgress * math.pi / 2));
      if (!_playing) {
        if (changed || seeks) {
          track
            ..pause()
            ..seek(now);
        }
      } else if (!_activating) {
        // Waits at its first frame since [_prepareAfter], so it can start at once.
        if (changed && !seeks && position.value - entering.at < 0.1) {
          track.play();
        }
        track.follow(now, left: entering.endsAt - position.value, drift: _soundDrift);
      }
    }
    if (changed) {
      notifyListeners();
    }
  }

  /// The clip after [_active] when their transition covers [seconds].
  TimelineClip? _enteringAt(double seconds) {
    final active = _active;
    final index = active == null ? -1 : _edit.video.indexWhere((other) => other.id == active.id);
    final next = index < 0 ? null : _edit.video.elementAtOrNull(index + 1);
    return next != null && _edit.overlapAt(index + 1) > 0 && seconds >= next.at && seconds <= active!.endsAt
        ? next
        : null;
  }

  _VideoKey? _keyOf(TimelineClip? clip) => clip == null ? null : _keys[clip.id] ?? (clip.source.path, 0);

  /// Each clip's player: the first of its file, or the other one when the clip
  /// it comes in over uses that.
  static Map<String, _VideoKey> _keysFor(VideoEdit edit) {
    final keys = <String, _VideoKey>{};
    _VideoKey? last;
    for (final (index, clip) in edit.video.indexed) {
      final path = clip.source.path;
      final slot = last?.$1 != path ? 0 : (edit.overlapAt(index) > 0 ? 1 - last!.$2 : last!.$2);
      keys[clip.id] = last = (path, slot);
    }
    return keys;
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

  /// The player for [key], the most recently used last. Closes the oldest
  /// ones over the limit (never [keep]).
  PlaybackTrack _video(_VideoKey key, {_VideoKey? keep}) {
    final track = _videos.remove(key) ?? PlaybackTrack(key.$1, onReady: _onReady);
    _videos[key] = track;
    for (final old in [..._videos.keys]) {
      if (_videos.length > _maxVideos && old != key && old != keep) {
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
