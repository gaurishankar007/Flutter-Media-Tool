import 'dart:async';

import 'package:media_tool/ui/core/utils/local_media.dart';
import 'package:video_player/video_player.dart';

/// One file's player in the video editor's preview. Seeks are coalesced (only
/// the latest target is sought), and nothing throws once it's disposed.
final class PlaybackTrack {
  new(String path, {void Function()? onReady}) : controller = LocalMedia.player(path, mixes: true) {
    _opened = _open(onReady);
  }

  final VideoPlayerController controller;
  late final Future<void> _opened;
  bool ready = false;

  /// This device can't play the file (or has no player: Linux).
  bool failed = false;

  bool _disposed = false;
  double? _target;
  Future<void>? _seeking;
  Duration? _lastReported;
  bool _starting = false;
  DateTime _lastCorrection = DateTime(0);

  bool get isPlaying => controller.value.isPlaying;

  Future<void> _open(void Function()? onReady) async {
    try {
      await controller.initialize();
      ready = !_disposed && controller.value.isInitialized;
      failed = !ready;
    } on Object {
      failed = true;
    }
    if (!_disposed) {
      onReady?.call();
    }
  }

  /// Goes to [seconds]; completes once the latest asked-for position is reached.
  Future<void> seek(double seconds) {
    _target = seconds;
    return _seeking ??= _seekToTarget();
  }

  Future<void> _seekToTarget() async {
    await _opened;
    while (_target != null && ready && !_disposed) {
      final target = _target!;
      _target = null;
      try {
        await controller.seekTo(Duration(milliseconds: (target * 1000).round()));
      } on Object {
        // A preview that can't seek there just stays where it is.
      }
    }
    _target = null;
    _seeking = null;
  }

  void play() {
    if (ready && !_disposed && !isPlaying) {
      unawaited(controller.play());
    }
  }

  void pause() {
    _starting = false;
    if (ready && !_disposed && isPlaying) {
      unawaited(controller.pause());
    }
  }

  void setVolume(double volume) {
    if (!_disposed && controller.value.volume != volume) {
      unawaited(controller.setVolume(volume));
    }
  }

  /// The position (seconds) the player reported since the last call, if any.
  double? takeReported() {
    final reported = controller.value.position;
    if (!ready || _disposed || reported == _lastReported) {
      return null;
    }
    _lastReported = reported;
    return reported.inMilliseconds / 1000;
  }

  /// Plays in step with [seconds]: starts when it isn't playing (unless less
  /// than a moment is [left]) and jumps when more than [drift] away.
  void follow(double seconds, {required double left, required double drift}) {
    if (!ready || _disposed || _starting) {
      return;
    }
    if (!isPlaying) {
      if (left > 0.2) {
        unawaited(_startAt(seconds));
      }
      return;
    }
    final now = DateTime.now();
    if (takeReported() case final reported?
        when (reported - seconds).abs() > drift && now.difference(_lastCorrection).inMilliseconds > 1000) {
      _lastCorrection = now;
      unawaited(seek(seconds));
    }
  }

  Future<void> _startAt(double seconds) async {
    _starting = true;
    await seek(seconds);
    // pause() clears the flag: it's no longer wanted.
    if (_starting) {
      _starting = false;
      play();
    }
  }

  void dispose() {
    _disposed = true;
    unawaited(controller.dispose());
  }
}
