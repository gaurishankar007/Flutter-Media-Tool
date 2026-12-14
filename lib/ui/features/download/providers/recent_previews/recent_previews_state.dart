part of 'recent_previews_notifier.dart';

final class const RecentPreviewsState({
  final List<RecentPreview> previews = const [],

  /// Every recent preview instead of the newest [collapsedCount].
  final bool showAll = false,
  super.status,
  super.message,
}) extends BaseState {
  static const collapsedCount = 5;

  List<RecentPreview> get visible => showAll ? previews : previews.take(collapsedCount).toList();

  /// There are more than [collapsedCount], so "Show all" applies.
  bool get canExpand => previews.length > collapsedCount;

  RecentPreviewsState copyWith({
    List<RecentPreview>? previews,
    bool? showAll,
    StateStatus? status,
    StateMessage? message,
  }) => RecentPreviewsState(
    previews: previews ?? this.previews,
    showAll: showAll ?? this.showAll,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [previews, showAll, ...super.props];
}
