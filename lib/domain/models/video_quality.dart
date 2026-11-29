/// The default video quality in Settings: the preview preselects the highest
/// option at or below it. [resolution] is `null` for Best.
enum VideoQuality {
  best(null, 3500),
  p2160(2160, 16000),
  p1440(1440, 8000),
  p1080(1080, 3500),
  p720(720, 2000),
  p480(480, 1000);

  new(this.resolution, this.typicalKbps);

  final int? resolution;

  /// A typical YouTube video + audio bitrate at this quality, for size
  /// estimates before the formats are known. Best counts as 1080p, the most
  /// common top quality.
  final int typicalKbps;
}
