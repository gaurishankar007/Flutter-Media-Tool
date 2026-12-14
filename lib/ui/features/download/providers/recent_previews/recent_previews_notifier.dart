import 'package:get_it/get_it.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/domain/models/recent_preview.dart';
import 'package:media_tool/domain/repositories/recent_preview_repository.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';

part 'recent_previews_state.dart';

/// Links whose preview loaded (newest first), to open them again from the
/// Download screen. MediaPreviewNotifier records them; this only lists and
/// removes. Keep-alive. See docs/features/download.md.
class RecentPreviewsNotifier extends BaseNotifier<RecentPreviewsState> {
  late final RecentPreviewRepository _repository;

  @override
  RecentPreviewsState build() {
    _repository = GetIt.I<RecentPreviewRepository>();
    final subscription = _repository.watch().listen(_onPreviews);
    ref.onDispose(subscription.cancel);
    return const RecentPreviewsState(status: .loading);
  }

  void toggleShowAll() => state = state.copyWith(showAll: !state.showAll);

  Future<void> remove(String url) => runFlow('recentPreviews.remove', () async {
    final result = await _repository.remove(url);
    if (ref.mounted && result is FailureState) {
      state = state.copyWith(message: trackFailure(result));
    }
  });

  Future<void> clear() => runFlow('recentPreviews.clear', () async {
    final result = await _repository.clear();
    if (!ref.mounted) {
      return;
    }
    state = switch (result) {
      FailureState() => state.copyWith(message: trackFailure(result)),
      _ => state.copyWith(showAll: false),
    };
  });

  void _onPreviews(DataState<List<RecentPreview>> result) => runFlow('recentPreviews.watch', () {
    if (!ref.mounted) {
      return;
    }
    state = switch (result) {
      SuccessState(:final data?) => state.copyWith(previews: data, status: .loaded),
      _ => state.copyWith(status: .error, message: trackFailure(result)),
    };
  });
}

final recentPreviewsProvider = NotifierProvider(RecentPreviewsNotifier.new);
