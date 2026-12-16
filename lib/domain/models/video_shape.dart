/// The video editor's frame. [original] keeps the first video's shape.
enum VideoShape {
  original(null),
  wide(16 / 9),
  cinema(21 / 9),
  vertical(9 / 16),
  portrait(4 / 5),
  square(1);

  new(this.ratio);

  /// Width / height.
  final double? ratio;

  /// Long side / short side of the biggest frame made from a video (16:9).
  static const _longest = 16 / 9;

  /// The frame in pixels for a video [width] × [height]: as sharp as it, e.g.
  /// 1080 × 1920 for a 1080p video made vertical. Sides are even.
  ({int width, int height}) sizeFor(int width, int height) {
    int even(double side) => (side / 2).round() * 2;
    final ratio = this.ratio;
    if (ratio == null) {
      return (width: even(width.toDouble()), height: even(height.toDouble()));
    }
    final side = (width < height ? width : height).toDouble();
    // Wider than 16:9 keeps the width and gets lower.
    final frameWidth = ratio > _longest ? side * _longest : (ratio >= 1 ? side * ratio : side);
    return (width: even(frameWidth), height: even(frameWidth / ratio));
  }
}
