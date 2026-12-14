import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/errors/error_handler.dart';
import 'package:media_tool/core/types/types.dart';

/// Asks GitHub for the latest stable yt-dlp release. An anonymous request
/// that sends nothing about the user. See docs/engine/media_engine.md#updates.
abstract interface class EngineReleaseService {
  /// The latest release tag, e.g. `2026.11.23`.
  FutureData<String> latestYtDlpVersion();
}

@LazySingleton(as: EngineReleaseService)
final class EngineReleaseServiceImpl({required final ErrorHandler _errorHandler}) implements EngineReleaseService {
  /// Redirects to `/releases/tag/<version>`. Unlike api.github.com it has no
  /// 60-an-hour limit per IP, which shared mobile IPs hit easily.
  static const _latestRelease = 'https://github.com/yt-dlp/yt-dlp/releases/latest';

  final _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      followRedirects: false,
      validateStatus: (status) => status != null && status < 400,
    ),
  );

  @override
  FutureData<String> latestYtDlpVersion() => _errorHandler.execute(action: 'engine.latestVersion', () async {
    final response = await _dio.head<void>(_latestRelease);
    final location = response.headers.value('location');
    final tag = location == null ? null : Uri.tryParse(location)?.pathSegments.lastOrNull;
    return tag == null || tag == 'latest' ? const FailureState() : SuccessState(data: tag);
  });
}
