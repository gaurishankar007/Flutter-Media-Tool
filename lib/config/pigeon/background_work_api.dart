// Pigeon input: keeps classic field + constructor syntax (see CLAUDE.md).
// Regenerate: dart run pigeon --input lib/config/pigeon/background_work_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/clients/platform/background_work_api.g.dart',
    dartPackageName: 'media_tool',
    kotlinOut: 'android/app/src/main/kotlin/com/gss/mediatool/background/BackgroundWorkApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gss.mediatool.background'),
  ),
)
/// What the ongoing notification shows: the first running job.
class BackgroundWorkMsg {
  BackgroundWorkMsg({
    required this.jobId,
    required this.title,
    required this.status,
    required this.activeCount,
    required this.hasDownload,
    this.percent,
  });

  /// The job the notification's Cancel action stops.
  String jobId;
  String title;

  /// What the job is doing ("Downloading", "Converting for iPhone", "Making GIF").
  String status;

  /// A download is among the jobs (dataSync service type), else only
  /// conversions and tools (mediaProcessing on Android 15+).
  bool hasDownload;

  /// Null while the percentage is unknown (indeterminate bar).
  int? percent;

  /// Jobs running or waiting.
  int activeCount;
}

/// Android's foreground service that keeps downloads, conversions and tools
/// running in the background. See docs/engine/android_engine.md#running-in-the-background.
@HostApi()
abstract class BackgroundWorkHostApi {
  /// Starts the service, or updates its notification when it's running.
  void update(BackgroundWorkMsg work);

  /// Stops the service and removes the notification.
  void stop();
}

/// Calls from the notification back into Dart.
@FlutterApi()
abstract class BackgroundWorkFlutterApi {
  /// The notification's Cancel action was tapped.
  void cancelRequested(String jobId);
}
