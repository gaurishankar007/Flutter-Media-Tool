/// How the video editor goes from one clip to the next. All but [none] show
/// both clips at once, so they overlap for as long as it takes.
enum VideoTransition {
  none,
  crossfade,
  fadeBlack,
  slide,
  slideBack,
  wipe,
  softWipe,
  swipeUp,
  swipeDown,
  whip,
  whipUp,
  zoom,
  flash,
  glitch,
  blur,
  circle,
  clock,
  doors,
  shutter,
  iris,
  box,
  squeeze,
  blinds,
  grey;

  static const minSeconds = 0.3;
  static const maxSeconds = 2.0;
  static const defaultSeconds = 0.5;
}
