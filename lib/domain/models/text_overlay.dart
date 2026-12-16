import 'package:equatable/equatable.dart';

/// What a new text starts as; everything can be changed afterwards.
enum TextKind { title, subtitle, caption, watermark }

/// How a text is drawn. See `TextOverlayArt`.
enum TextLook { shadow, outline, box, label, neon, faint }

enum TextFont { bold, clean, serif, typewriter }

enum TextTint { white, black, yellow, orange, red, pink, purple, blue, cyan, green }

/// How a text comes in (and, except for typed ones, fades out).
enum TextMotion { none, fade, slideUp, pop, typewriter, words }

/// Text on top of the edited video, [at] seconds in for [length] seconds.
final class const TextOverlay({
  required final String id,
  required final String text,
  final double at = 0,
  final double length = 3,

  /// Shows from start to end, however long the video gets (watermarks).
  final bool wholeVideo = false,
  final TextLook look = .outline,
  final TextFont font = .bold,
  final TextTint tint = .white,
  final TextMotion motion = .fade,

  /// The letters' size, as a part of the frame's short side.
  final double size = 0.08,

  /// The middle of the text as parts of the frame (0–1); it's kept inside.
  final double x = 0.5,
  final double y = 0.5,
}) extends Equatable {
  factory of(TextKind kind, {required String id, required String text, required double at}) => switch (kind) {
    .title => TextOverlay(id: id, text: text, at: at, motion: .pop, size: 0.12),
    .subtitle => TextOverlay(id: id, text: text, at: at, look: .box, font: .clean, size: 0.055, y: 0.85),
    .caption => TextOverlay(id: id, text: text, at: at, tint: .yellow, motion: .words, size: 0.085, y: 0.7),
    .watermark => TextOverlay(
      id: id,
      text: text,
      wholeVideo: true,
      look: .faint,
      font: .clean,
      motion: .none,
      size: 0.04,
      x: 1,
      y: 1,
    ),
  };

  static const minSize = 0.02;
  static const maxSize = 0.3;
  static const minSeconds = 0.3;

  bool get isBlank => text.trim().isEmpty;

  double get endsAt => at + length;

  TextOverlay copyWith({
    String? text,
    double? at,
    double? length,
    bool? wholeVideo,
    TextLook? look,
    TextFont? font,
    TextTint? tint,
    TextMotion? motion,
    double? size,
    double? x,
    double? y,
  }) => TextOverlay(
    id: id,
    text: text ?? this.text,
    at: at ?? this.at,
    length: length ?? this.length,
    wholeVideo: wholeVideo ?? this.wholeVideo,
    look: look ?? this.look,
    font: font ?? this.font,
    tint: tint ?? this.tint,
    motion: motion ?? this.motion,
    size: size ?? this.size,
    x: x ?? this.x,
    y: y ?? this.y,
  );

  @override
  List<Object?> get props => [id, text, at, length, wholeVideo, look, font, tint, motion, size, x, y];
}
