import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/job_progress.dart';
import 'package:media_tool/domain/models/job_stage.dart';

/// Which part of the app owns a job.
enum ActivityKind { download, convert, tool }

/// A job's latest progress, reported to `BackgroundWorkRepository` so it can
/// keep the app awake, show the ongoing notification and tell the user how
/// it ended. See docs/features/download.md#running-in-the-background.
final class const ActivityJob({
  required final String id,
  required final ActivityKind kind,

  /// What the job works on: the video's or file's title, or the tool's name.
  required final String title,
  required final JobProgress progress,
}) extends Equatable {
  JobStage get stage => progress.stage;

  @override
  List<Object?> get props => [id, kind, title, progress];
}
