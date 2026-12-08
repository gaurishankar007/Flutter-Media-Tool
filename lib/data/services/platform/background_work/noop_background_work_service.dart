import 'package:injectable/injectable.dart';
import 'package:media_tool/config/injector/platform_env.dart';
import 'package:media_tool/data/services/platform/background_work/background_work_service.dart';

/// iOS and the desktops: the desktops keep running in the background anyway;
/// iOS asks for background time per job in the engine (`IosMediaEngine`).
@LazySingleton(as: BackgroundWorkService, env: [PlatformEnv.ios, ...PlatformEnv.desktop])
final class NoopBackgroundWorkService implements BackgroundWorkService {
  @override
  Stream<String> get cancelRequests => const Stream.empty();

  @override
  Future<void> show(OngoingWork work) async {}

  @override
  Future<void> stop() async {}
}
