import 'dart:async';
import 'dart:io';

import 'package:injectable/injectable.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/data/services/local/settings_local_service.dart';
import 'package:media_tool/domain/models/app_settings.dart';
import 'package:media_tool/domain/repositories/settings_repository.dart';

@LazySingleton(as: SettingsRepository)
final class SettingsRepositoryImpl({required final SettingsLocalService _localService}) implements SettingsRepository {
  /// Marks settings stored after iPhone-compatible got a per-platform default.
  static const _perPlatformKey = 'iphonePerPlatform';

  final _changes = StreamController<AppSettings>.broadcast();
  late AppSettings _current = AppSettings(iphoneCompatible: iphoneByDefault);

  @override
  AppSettings get current => _current;

  @override
  final bool iphoneByDefault = Platform.isIOS || Platform.isMacOS;

  @override
  FutureData<AppSettings> load() async {
    final result = await _localService.readSettings();
    switch (result) {
      case SuccessState(data: final json?) when json[_perPlatformKey] != true:
        // Stored before the per-platform default: reset the switch once.
        _current = AppSettings.fromJson(json).copyWith(iphoneCompatible: iphoneByDefault);
        await update((settings) => settings);
        return SuccessState(data: _current);
      case SuccessState(data: final json?):
        return SuccessState(data: _current = .fromJson(json));
      case SuccessState():
        return SuccessState(data: _current);
      case final FailureState<JsonMap?> failure:
        return failure.retype();
      case LoadingState():
        return const LoadingState();
    }
  }

  @override
  Stream<AppSettings> watch() => _changes.stream;

  @override
  FutureData<AppSettings> update(AppSettings Function(AppSettings settings) change) async {
    final next = change(_current);
    final result = await _localService.writeSettings({...next.toJson(), _perPlatformKey: true});
    return switch (result) {
      SuccessState() => SuccessState(data: _publish(next)),
      final FailureState<void> failure => failure.retype(),
      LoadingState() => const LoadingState(),
    };
  }

  AppSettings _publish(AppSettings settings) {
    _current = settings;
    _changes.add(settings);
    return settings;
  }
}
