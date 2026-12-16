import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_text_panel.dart';

/// The selected text's settings, or the selected clip's name, part, volume and (videos) zoom. Keeps its height, so the
/// timeline doesn't jump when the selection changes.
class const EditorClipPanel({super.key, required final EditorPlayback playback}) extends ConsumerWidget {
  static const _minHeight = 84.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (selected, muted) = ref.watch(videoEditorProvider.select((state) => (state.selected, state.edit.muted)));
    final text = ref.watch(videoEditorProvider.select((state) => state.selectedText));
    final notifier = ref.read(videoEditorProvider.notifier);
    final note = context.text.label.copyWith(color: context.colors.textSecondary);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _minHeight),
      child: switch (selected) {
        null when text != null => EditorTextPanel(playback: playback, text: text),
        null => Center(
          child: Text(ToolsMessages.selectHint, textAlign: .center, style: note),
        ),
        (final lane, final clip) => Column(
          crossAxisAlignment: .stretch,
          spacing: AppSpacing.xs,
          children: [
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: Text(clip.source.title, maxLines: 1, overflow: .ellipsis, style: context.text.label),
                ),
                Text(
                  ToolsMessages.range(
                    FormatUtils.clipTime(clip.start),
                    FormatUtils.clipTime(clip.end),
                    ToolsMessages.seconds(clip.length.toStringAsFixed(1)),
                  ),
                  style: context.text.numeric.copyWith(color: context.colors.textSecondary),
                ),
              ],
            ),
            Row(
              spacing: AppSpacing.xxl,
              children: [
                Expanded(
                  child: !clip.source.hasAudio
                      ? Text(ToolsMessages.noSound, style: note)
                      : muted.contains(lane)
                      ? Text(ToolsMessages.laneOff, style: note)
                      : AppSlider(
                          label: ToolsMessages.volume,
                          valueLabel: ToolsMessages.percent((clip.volume * 100).round()),
                          value: clip.volume,
                          onChanged: notifier.setVolume,
                        ),
                ),
                if (lane == .video)
                  Expanded(
                    child: AppSlider(
                      label: ToolsMessages.zoom,
                      valueLabel: ToolsMessages.percent((clip.zoom * 100).round()),
                      value: clip.zoom,
                      min: 1,
                      max: TimelineClip.maxZoom,
                      onChanged: (zoom) => notifier.frameClip(clip.id, zoom: zoom),
                    ),
                  ),
              ],
            ),
          ],
        ),
      },
    );
  }
}
