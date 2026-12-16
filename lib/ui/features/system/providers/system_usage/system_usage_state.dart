part of 'system_usage_notifier.dart';

final class const SystemUsageState({
  /// The loads this device reports, in display order; the rest aren't shown.
  final List<SystemMetric> metrics = const [],
  final SystemSample? latest,
  super.status,
  super.message,
}) extends BaseState {
  SystemUsageState copyWith({
    List<SystemMetric>? metrics,
    SystemSample? latest,
    StateStatus? status,
    StateMessage? message,
  }) => SystemUsageState(
    metrics: metrics ?? this.metrics,
    latest: latest ?? this.latest,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [metrics, latest, ...super.props];
}
