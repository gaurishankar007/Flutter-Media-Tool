import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/domain/models/activity_job.dart';

/// Everything the app does while jobs run: keeps the screen awake, keeps
/// Android's foreground service and its ongoing notification in step, and
/// posts a notification when a job ends while the app isn't on screen.
/// Downloads, conversions and tools all report here.
abstract interface class BackgroundWorkRepository {
  /// Job ids whose Cancel was tapped in the ongoing notification.
  Stream<String> get cancelRequests;

  /// Asks for the notification permission where one exists, once per run.
  FutureVoid requestNotificationPermission();

  /// [job]'s latest progress. A finished stage ends it (and may notify).
  FutureVoid report(ActivityJob job);
}
