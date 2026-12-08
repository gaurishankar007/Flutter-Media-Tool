import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:media_tool/config/injector/platform_env.dart';
import 'package:media_tool/core/clients/platform/background_work_api.g.dart';
import 'package:media_tool/data/services/platform/background_work/background_work_service.dart';

/// `DownloadService` (a foreground service) through Pigeon (Kotlin: `background/`).
@LazySingleton(as: BackgroundWorkService, env: [PlatformEnv.android])
final class AndroidBackgroundWorkService implements BackgroundWorkService, BackgroundWorkFlutterApi {
  new() {
    BackgroundWorkFlutterApi.setUp(this);
  }

  final _api = BackgroundWorkHostApi();
  final _cancelRequests = StreamController<String>.broadcast();

  @override
  Stream<String> get cancelRequests => _cancelRequests.stream;

  @override
  void cancelRequested(String jobId) => _cancelRequests.add(jobId);

  @override
  Future<void> show(OngoingWork work) => _api.update(
    BackgroundWorkMsg(
      jobId: work.jobId,
      title: work.title,
      status: work.status,
      percent: work.percent,
      activeCount: work.activeCount,
      hasDownload: work.hasDownload,
    ),
  );

  @override
  Future<void> stop() => _api.stop();
}
