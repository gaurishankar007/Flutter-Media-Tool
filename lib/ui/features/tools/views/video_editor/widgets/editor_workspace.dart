import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/providers/screen_type/screen_type.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/progress/gradient_progress_bar.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/hooks/use_editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_clip_panel.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_preview.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_save_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_stack.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_timeline.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_toolbar.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_top_bar.dart';

/// The editor itself: preview, timeline and tools.
///
/// Phones and small tablets stack them, with the tools always in a thumb-reach
/// strip at the bottom; wide windows put the clip's settings and tools in a
/// side panel and give the timeline the full width. A phone on its side shows
/// the preview next to the timeline. Where the timeline doesn't fit, it
/// scrolls, never the preview or the tools.
class const EditorWorkspace({super.key}) extends HookConsumerWidget {
  static const _panelWidth = 320.0;
  static const _minWideHeight = 560.0;
  static const _sidePreviewShare = 2 / 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(videoEditorProvider.select((state) => state.edit));
    final reading = ref.watch(videoEditorProvider.select((state) => state.isReading));
    final (canUndo, canRedo, isEmpty) = ref.watch(
      videoEditorProvider.select((state) => (state.undo.isNotEmpty, state.redo.isNotEmpty, state.isEmpty)),
    );
    final notifier = ref.read(videoEditorProvider.notifier);
    final playback = useEditorPlayback(edit);

    void step(double seconds) => playback.seek(playback.position.value + seconds);

    void save() {
      playback.pause();
      showAppBottomSheet<void>(context, ownLayout: true, child: const EditorSaveSheet());
    }

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.space): playback.toggle,
        const SingleActivator(LogicalKeyboardKey.keyS): () => notifier.split(playback.position.value),
        const SingleActivator(LogicalKeyboardKey.delete): notifier.removeSelected,
        const SingleActivator(LogicalKeyboardKey.backspace): notifier.removeSelected,
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => step(-0.1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => step(0.1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft, shift: true): () => step(-1),
        const SingleActivator(LogicalKeyboardKey.arrowRight, shift: true): () => step(1),
        for (final (meta, control) in [(true, false), (false, true)]) ...{
          SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: control): notifier.undo,
          SingleActivator(LogicalKeyboardKey.keyZ, meta: meta, control: control, shift: true): notifier.redo,
        },
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final type = ScreenType.fromWidth(constraints.maxWidth);
            final wide = type == .desktop;
            final low = constraints.maxHeight < _minWideHeight;
            final preview = EditorPreview(playback: playback);
            final timeline = EditorTimeline(playback: playback, compact: type == .phone || low);
            final top = [
              EditorTopBar(
                onUndo: canUndo ? notifier.undo : null,
                onRedo: canRedo ? notifier.redo : null,
                onDiscard: notifier.clear,
                onSave: isEmpty ? null : save,
              ),
              if (reading) const GradientProgressBar(),
            ];

            if (wide && !low) {
              return Column(
                children: [
                  ...top,
                  Expanded(
                    child: Row(
                      crossAxisAlignment: .stretch,
                      children: [
                        Expanded(child: preview),
                        VerticalDivider(width: 1, color: context.colors.outline),
                        SizedBox(
                          width: _panelWidth,
                          child: SingleChildScrollView(
                            padding: const .all(AppSpacing.lg),
                            child: Column(
                              crossAxisAlignment: .stretch,
                              spacing: AppSpacing.lg,
                              children: [
                                EditorClipPanel(playback: playback),
                                EditorToolbar(playback: playback, wraps: true),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  timeline,
                  const SizedBox(height: AppSpacing.md),
                ],
              );
            }
            final settings = Padding(
              padding: const .fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, 0),
              child: EditorClipPanel(playback: playback),
            );
            final editing = SingleChildScrollView(child: Column(children: [timeline, settings]));
            return Column(
              children: [
                ...top,
                Expanded(
                  child: low && constraints.maxWidth > constraints.maxHeight
                      ? Row(
                          crossAxisAlignment: .stretch,
                          children: [
                            SizedBox(width: constraints.maxWidth * _sidePreviewShare, child: preview),
                            Expanded(child: editing),
                          ],
                        )
                      : EditorStack(preview: preview, editing: editing),
                ),
                EditorToolbar(playback: playback),
              ],
            );
          },
        ),
      ),
    );
  }
}
