import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_filter.dart';
import 'package:media_tool/ui/core/providers/screen_type/screen_type.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/filter_list.dart';

/// Picks the colours of clip [clipId], with the video still in view.
Future<void> showFilterSheet(BuildContext context, {required String clipId}) =>
    showAppBottomSheet<void>(context, dims: false, child: EditorFilterSheet(clipId: clipId));

/// A clip's filter and how strong it is.
class const EditorFilterSheet({super.key, required final String clipId}) extends ConsumerWidget {
  static const _lowHeight = 600.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(videoEditorProvider.select((state) => state.edit));
    final notifier = ref.read(videoEditorProvider.notifier);
    final clip = edit.find(clipId)?.$2;
    if (clip == null) {
      return const SizedBox.shrink();
    }
    final screen = MediaQuery.sizeOf(context);
    final compact = ScreenType.fromWidth(screen.width) == .phone || screen.height < _lowHeight;
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        AppSlider(
          label: ToolsMessages.filterAmount(clip.filter),
          valueLabel: ToolsMessages.percent((clip.filterAmount * 100).round()),
          value: clip.filterAmount,
          min: VideoFilter.minAmount,
          onChanged: clip.filter == .none ? null : (amount) => notifier.setFilter(clipId, amount: amount),
        ),
        if (edit.video.length > 1)
          GhostButton(
            label: ToolsMessages.filterEverywhere,
            icon: Symbols.done_all_rounded,
            onPressed: () => notifier.useFilterEverywhere(clipId),
          ),
        const SizedBox(height: AppSpacing.sm),
        FilterList(
          clip: clip,
          compact: compact,
          onSelected: (filter) => notifier.setFilter(clipId, filter: filter),
        ),
      ],
    );
  }
}
