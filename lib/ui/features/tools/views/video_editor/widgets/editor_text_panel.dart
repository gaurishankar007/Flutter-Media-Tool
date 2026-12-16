import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_text_sheet.dart';

/// The selected [text]'s size, and the way to its other settings.
class const EditorTextPanel({super.key, required final EditorPlayback playback, required final TextOverlay text})
    extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(text.text.replaceAll('\n', ' '), maxLines: 1, overflow: .ellipsis, style: context.text.label),
            ),
            const SizedBox(width: AppSpacing.sm),
            GhostButton(
              label: ToolsMessages.editText,
              icon: Symbols.edit_rounded,
              onPressed: () => showEditTextSheet(context, ref, playback: playback, textId: text.id),
            ),
          ],
        ),
        AppSlider(
          label: ToolsMessages.size,
          valueLabel: ToolsMessages.percent((text.size * 100).round()),
          value: text.size,
          min: TextOverlay.minSize,
          max: TextOverlay.maxSize,
          onChanged: (size) => ref
              .read(videoEditorProvider.notifier)
              .changeText(text.id, (text) => text.copyWith(size: size), tag: 'size'),
        ),
      ],
    );
  }
}
