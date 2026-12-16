import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_text_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_handle.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_text_tile.dart';

/// The text lane: a row for each text that overlaps others. The selected one
/// can be dragged along it and trimmed with its handles.
class const TimelineTexts({
  super.key,
  required final EditorPlayback playback,
  required final TimelineMetrics metrics,
  required final double pixelsPerSecond,
}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(videoEditorProvider);
    final notifier = ref.read(videoEditorProvider.notifier);
    final edit = state.edit;
    // What a drag makes of the selected text; one edit once it ends.
    final draft = useState<TextOverlay?>(null);
    // Where the finger wants the text or its edge, in seconds.
    final wanted = useRef<double>(0);
    final selected = state.selectedText;
    final rows = edit.textRows();

    if (rows.isEmpty) {
      return Stack(
        children: [
          Positioned(
            left: TimelineMetrics.inset - AppSpacing.md,
            top: 0,
            height: metrics.textRow,
            child: GhostButton(
              label: ToolsMessages.addText,
              icon: Symbols.add_rounded,
              onPressed: state.isEmpty ? null : () => showAddTextSheet(context, ref, playback: playback),
            ),
          ),
        ],
      );
    }

    TextOverlay shown(TextOverlay text) => draft.value?.id == text.id ? draft.value! : text;
    double start(TextOverlay text) => TimelineMetrics.inset + (text.wholeVideo ? 0 : shown(text).at) * pixelsPerSecond;
    double width(TextOverlay text) =>
        ((text.wholeVideo ? edit.videoSeconds : shown(text).length) * pixelsPerSecond).clamp(2, double.infinity);

    void commit() {
      final result = draft.value;
      draft.value = null;
      if (result != null) {
        notifier.changeText(result.id, (text) => text.copyWith(at: result.at, length: result.length));
      }
    }

    return Stack(
      clipBehavior: .none,
      children: [
        for (final (row, texts) in rows.indexed)
          for (final text in texts) ...[
            Positioned(
              key: ValueKey('text-${text.id}'),
              left: start(text),
              width: width(text),
              top: row * metrics.textRow + 1,
              height: metrics.textRow - 2,
              child: TimelineTextTile(
                text: text,
                selected: text.id == selected?.id,
                onTap: (dx) {
                  notifier.select(text.id);
                  playback.seek((text.wholeVideo ? 0 : text.at) + dx / pixelsPerSecond);
                },
                onDragStart: text.id == selected?.id && !text.wholeVideo ? () => wanted.value = text.at : null,
                onDrag: (dx) {
                  wanted.value += dx / pixelsPerSecond;
                  draft.value = text.copyWith(at: wanted.value.clamp(0, double.infinity));
                },
                onDragEnd: commit,
              ),
            ),
            if (text.id == selected?.id && !text.wholeVideo)
              for (final atStart in [true, false])
                Positioned(
                  key: ValueKey('text-handle-$atStart'),
                  left: atStart ? start(text) - TimelineHandle.width : start(text) + width(text),
                  width: TimelineHandle.width,
                  top: row * metrics.textRow + 1,
                  height: metrics.textRow - 2,
                  child: TimelineHandle(
                    atStart: atStart,
                    onDragStart: () => wanted.value = atStart ? text.at : text.endsAt,
                    onDrag: (dx) {
                      wanted.value += dx / pixelsPerSecond;
                      if (atStart) {
                        final at = wanted.value.clamp(0.0, text.endsAt - TextOverlay.minSeconds);
                        draft.value = text.copyWith(at: at, length: text.endsAt - at);
                      } else {
                        final end = wanted.value.clamp(text.at + TextOverlay.minSeconds, double.infinity);
                        draft.value = text.copyWith(length: end - text.at);
                      }
                    },
                    onDragEnd: commit,
                  ),
                ),
          ],
      ],
    );
  }
}
