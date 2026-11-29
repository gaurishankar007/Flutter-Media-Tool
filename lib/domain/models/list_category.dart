/// The groups a YouTube playlist or channel is split into on the preview:
/// regular videos by length, then Shorts and past live streams.
enum ListCategory {
  under1Minute(60),
  upTo5Minutes(5 * 60),
  upTo30Minutes(30 * 60),
  upTo1Hour(60 * 60),
  upTo3Hours(3 * 60 * 60),
  upTo4Hours(4 * 60 * 60),
  over4Hours(null),
  unknownLength(null),
  shorts(null),
  live(null);

  new(this.maxSeconds);

  /// Length buckets: videos shorter than this many seconds (exclusive).
  final int? maxSeconds;

  /// The length buckets, shortest first.
  static const lengths = [under1Minute, upTo5Minutes, upTo30Minutes, upTo1Hour, upTo3Hours, upTo4Hours, over4Hours];

  /// A regular video's bucket by its length.
  static ListCategory byLength(int? seconds) {
    if (seconds == null) {
      return unknownLength;
    }
    return lengths.firstWhere((category) => seconds < (category.maxSeconds ?? seconds + 1));
  }

  /// A regular video (not a Short or a live stream).
  bool get isVideo => this != shorts && this != live;
}
