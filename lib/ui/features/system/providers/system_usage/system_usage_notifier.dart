import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/domain/models/system_metric.dart';
import 'package:media_tool/domain/models/system_sample.dart';
import 'package:media_tool/domain/repositories/system_monitor_repository.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';

part 'system_usage_state.dart';

/// CPU, GPU and RAM load once a second while a tool's screen watches it;
/// autoDispose stops the timer. The System page has its own, fuller monitor.
/// Failures stay in the error log only.
class SystemUsageNotifier extends BaseNotifier<SystemUsageState> {
  static const _interval = Duration(seconds: 1);

  /// Consecutive failed readings after which polling stops.
  static const _maxFailures = 3;

  static const _loads = [SystemMetric.cpu, SystemMetric.gpu, SystemMetric.memory];

  late final SystemMonitorRepository _repository;
  Timer? _timer;
  bool _sampling = false;
  int _failures = 0;

  @override
  SystemUsageState build() {
    _repository = GetIt.I<SystemMonitorRepository>();
    ref.onDispose(() => _timer?.cancel());
    Future.microtask(_start);
    return SystemUsageState(metrics: _live(_repository.knownProfile?.liveMetrics));
  }

  static List<SystemMetric> _live(Set<SystemMetric>? metrics) => [
    for (final load in _loads)
      if (metrics?.contains(load) ?? false) load,
  ];

  Future<void> _start() => runFlow('systemUsage.start', () async {
    final result = await _repository.profile();
    if (!ref.mounted) {
      return;
    }
    if (result case SuccessState(:final data?)) {
      state = state.copyWith(metrics: _live(data.liveMetrics));
    }
    if (state.metrics.isNotEmpty) {
      _timer = Timer.periodic(_interval, (_) => _sample());
      await _sample();
    }
  });

  Future<void> _sample() => runFlow('systemUsage.sample', () async {
    if (_sampling) {
      return;
    }
    _sampling = true;
    final result = await _repository.sample();
    _sampling = false;
    if (!ref.mounted) {
      return;
    }
    if (result case SuccessState(:final data?)) {
      _failures = 0;
      state = state.copyWith(latest: data);
    } else if (++_failures >= _maxFailures) {
      _timer?.cancel();
    }
  });
}

final systemUsageProvider = NotifierProvider.autoDispose(SystemUsageNotifier.new);
