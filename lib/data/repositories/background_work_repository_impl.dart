import 'package:injectable/injectable.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/errors/error_handler.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/data/services/platform/background_work/background_work_service.dart';
import 'package:media_tool/data/services/platform/notifications/job_notification_service.dart';
import 'package:media_tool/data/services/platform/screen_awake_service.dart';
import 'package:media_tool/domain/models/activity_job.dart';
import 'package:media_tool/domain/models/job_progress.dart';
import 'package:media_tool/domain/repositories/background_work_repository.dart';

@LazySingleton(as: BackgroundWorkRepository)
final class BackgroundWorkRepositoryImpl({
  required final BackgroundWorkService _service,
  required final JobNotificationService _notifications,
  required final ScreenAwakeService _screen,
  required final ErrorHandler _errorHandler,
}) implements BackgroundWorkRepository {
  /// Running and waiting jobs, oldest first.
  final _active = <String, ActivityJob>{};
  OngoingWork? _shown;
  bool _awake = false;
  bool _askedPermission = false;

  @override
  Stream<String> get cancelRequests => _service.cancelRequests;

  @override
  FutureVoid requestNotificationPermission() =>
      _errorHandler.execute(action: 'backgroundWork.requestPermission', () async {
        if (!_askedPermission) {
          _askedPermission = true;
          // Denied is fine: jobs still run, only the notifications are hidden.
          await _notifications.requestPermission();
        }
        return const SuccessState.nil();
      });

  @override
  FutureVoid report(ActivityJob job) => _errorHandler.execute(action: 'backgroundWork.report', () async {
    final wasActive = _active.containsKey(job.id);
    if (job.stage.isFinished) {
      _active.remove(job.id);
      // Only jobs seen running notify: not old finished jobs loaded at launch.
      if (wasActive) {
        await _notifyResult(job);
      }
    } else {
      _active[job.id] = job;
    }
    await _keepAwake(_active.isNotEmpty);
    await _showOngoing(_ongoingOf(_active.values.toList()));
    return const SuccessState.nil();
  });

  Future<void> _keepAwake(bool awake) async {
    if (awake != _awake) {
      _awake = awake;
      await _screen.keepAwake(awake: awake);
    }
  }

  Future<void> _showOngoing(OngoingWork? work) async {
    // Progress arrives many times a second; only real changes reach the platform.
    if (work == _shown) {
      return;
    }
    final wasShown = _shown != null;
    _shown = work;
    if (work != null) {
      await _service.show(work);
    } else if (wasShown) {
      await _service.stop();
    }
  }

  Future<void> _notifyResult(ActivityJob job) async {
    // Cancels were the user's own doing; on screen, the app's toasts say it.
    if (job.stage == .cancelled || _notifications.appVisible) {
      return;
    }
    final done = job.stage == .done;
    final title = switch (job.kind) {
      .download => done ? NotificationMessages.downloadDone : NotificationMessages.downloadFailed,
      .convert => done ? NotificationMessages.convertDone : NotificationMessages.convertFailed,
      .tool => done ? NotificationMessages.toolDone(job.title) : NotificationMessages.toolFailed(job.title),
    };
    final reason = job.progress.errorMessage;
    final body = switch (job.kind) {
      .tool when done => ToolsMessages.addedToLibrary,
      .tool => reason ?? CommonMessages.genericError,
      _ when done || reason == null => job.title,
      _ => NotificationMessages.failedBody(job.title, reason),
    };
    await _notifications.show(jobId: job.id, title: title, body: body);
  }

  /// The oldest running job, else the oldest waiting one.
  static OngoingWork? _ongoingOf(List<ActivityJob> jobs) {
    if (jobs.isEmpty) {
      return null;
    }
    final job = jobs.firstWhere((job) => job.stage != .queued, orElse: () => jobs.first);
    final fraction = job.progress.fraction;
    return (
      jobId: job.id,
      title: job.title,
      status: _statusOf(job),
      percent: fraction == null || job.stage == .queued ? null : (fraction * 100).round(),
      activeCount: jobs.length,
      hasDownload: jobs.any((job) => job.kind == .download),
    );
  }

  static String _statusOf(ActivityJob job) => switch (job.progress) {
    JobProgress(stage: .queued) => NotificationMessages.waiting,
    JobProgress(stage: .downloading) => NotificationMessages.downloading,
    JobProgress(stage: .saving) => NotificationMessages.saving,
    JobProgress(step: final step?) => switch (step) {
      .merging => DownloadMessages.merging,
      .extractingAudio => DownloadMessages.extractingAudio,
      .convertingForIphone => DownloadMessages.convertingForIphone,
      .convertingPhotos => DownloadMessages.convertingPhotos,
      .makingSlideshow => DownloadMessages.makingSlideshow,
      .finishing => DownloadMessages.finishing,
    },
    _ => switch (job.kind) {
      .download => NotificationMessages.downloading,
      .convert => NotificationMessages.converting,
      .tool => NotificationMessages.working,
    },
  };
}
