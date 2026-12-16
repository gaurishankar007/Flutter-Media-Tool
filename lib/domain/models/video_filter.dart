import 'dart:math' as math;

/// The video editor's colour looks. Each is one colour matrix, used as it is
/// by both the preview and the export, so they match.
enum VideoFilter {
  none(),
  vivid(saturation: 1.4, contrast: 1.1),
  bright(saturation: 1.1, contrast: 1.05, brightness: 0.06),
  warm(gain: (1.1, 1.02, 0.86)),
  cool(gain: (0.88, 1, 1.14)),
  golden(saturation: 1.15, gain: (1.15, 1.03, 0.72)),
  yellow(gain: (1.08, 1.05, 0.6)),
  green(gain: (0.8, 1.1, 0.8)),
  teal(gain: (0.74, 1.06, 1.06)),
  blue(gain: (0.75, 0.92, 1.22)),
  purple(gain: (1, 0.8, 1.18)),
  pink(gain: (1.12, 0.88, 1.05)),
  red(gain: (1.2, 0.78, 0.78)),
  cinema(contrast: 1.12, gain: (1.1, 1, 0.9), lift: (0, 0.03, 0.08)),
  moody(saturation: 0.7, contrast: 1.15, brightness: -0.05),
  neon(saturation: 1.4, contrast: 1.15, gain: (1.08, 0.88, 1.2)),
  faded(saturation: 0.75, contrast: 0.9, lift: (0.1, 0.1, 0.1)),
  vintage(saturation: 0.65, gain: (1.1, 1, 0.78), lift: (0.08, 0.05, 0.03)),
  sepia(saturation: 0, gain: (1.12, 0.95, 0.72)),
  mono(saturation: 0),
  noir(saturation: 0, contrast: 1.4, brightness: -0.03),
  negative(contrast: -1);

  new({this._saturation = 1, this._contrast = 1, this._brightness = 0, this._gain = (1, 1, 1), this._lift = (0, 0, 0)});

  final double _saturation;
  final double _contrast;
  final double _brightness;

  /// Red, green and blue multiplied by this…
  final (double, double, double) _gain;

  /// …and their darkest tone raised to this.
  final (double, double, double) _lift;

  static const minAmount = 0.1;

  /// How much red, green and blue weigh in a colour's brightness.
  static const _luma = [0.2126, 0.7152, 0.0722];

  /// ffmpeg's `colorchannelmixer` takes nothing further from 0.
  static const _limit = 2.0;

  /// The rows for red, green and blue: how much of each input channel goes in,
  /// then what's added (0 to 1), at [amount] (0: unchanged, 1: the full look).
  List<List<double>> matrix(double amount) {
    final gains = [_gain.$1, _gain.$2, _gain.$3];
    final lifts = [_lift.$1, _lift.$2, _lift.$3];
    double mix(double from, double to) => (from + (to - from) * amount).clamp(-_limit, _limit);
    return [
      for (var row = 0; row < 3; row++)
        [
          for (var column = 0; column < 3; column++)
            mix(
              row == column ? 1 : 0,
              gains[row] *
                  _contrast *
                  (1 - lifts[row]) *
                  ((1 - _saturation) * _luma[column] + (row == column ? _saturation : 0)),
            ),
          mix(0, gains[row] * (1 - _contrast) / 2 * (1 - lifts[row]) + lifts[row] + _brightness),
        ],
    ];
  }

  static double clampAmount(double amount) => math.min(1, math.max(minAmount, amount));
}
