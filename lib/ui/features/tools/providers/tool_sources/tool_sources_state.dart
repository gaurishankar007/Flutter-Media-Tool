part of 'tool_sources_notifier.dart';

final class const ToolSourcesState({
  /// The picked files, in the user's order.
  final List<LocalMediaInfo> sources = const [],
  super.status,
  super.message,
}) extends BaseState {
  bool get isReading => status == .loading;

  LocalMediaInfo? get first => sources.firstOrNull;

  ToolSourcesState copyWith({
    List<LocalMediaInfo>? sources,
    StateStatus? status,
    StateMessage? message,
  }) => ToolSourcesState(
    sources: sources ?? this.sources,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [sources, ...super.props];
}
