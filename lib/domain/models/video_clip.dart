import 'dart:math' as math;

import 'package:equatable/equatable.dart';

/// A part of a video, in seconds from its start.
final class const VideoClip({required final double start, required final double end}) extends Equatable {
  double get length => end - start;

  /// Starts at [at] (inside `0`–[duration]), at least [minLength] long.
  /// Past the end, the clip moves there keeping its length.
  VideoClip withStart(double at, double duration, double minLength) {
    final start = at.clamp(0, duration).toDouble();
    final newEnd = start > end - minLength ? math.min(duration, start + length) : end;
    return VideoClip(start: math.max(0, math.min(start, newEnd - minLength)), end: newEnd);
  }

  /// Ends at [at] (inside `0`–[duration]), at least [minLength] long.
  /// Before the start, the clip moves there keeping its length.
  VideoClip withEnd(double at, double duration, double minLength) {
    final newEnd = at.clamp(0, duration).toDouble();
    final double newStart = newEnd < start + minLength ? math.max(0, newEnd - length) : start;
    return VideoClip(start: newStart, end: math.min(duration, math.max(newEnd, newStart + minLength)));
  }

  @override
  List<Object?> get props => [start, end];
}
