/// The ongoing notification's content: the first running job and how many
/// are running or waiting.
typedef OngoingWork = ({
  String jobId,
  String title,
  String status,
  int? percent,
  int activeCount,
  bool hasDownload,
});

/// Keeps jobs running while the app is in the background (Android's
/// foreground service + its ongoing notification). Methods throw;
/// repositories call them inside `ErrorHandler`.
/// See docs/engine/android_engine.md#running-in-the-background.
abstract interface class BackgroundWorkService {
  /// Job ids whose Cancel was tapped in the notification.
  Stream<String> get cancelRequests;

  /// Starts the service or updates its notification.
  Future<void> show(OngoingWork work);

  Future<void> stop();
}
