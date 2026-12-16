import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/utils/format_utils.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';

/// Play / pause between the position and the video's length.
class const EditorTransport({super.key, required final EditorPlayback playback}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(videoEditorProvider.select((state) => state.edit.videoSeconds));
    final style = context.text.numeric;
    return Padding(
      padding: const .symmetric(horizontal: AppSpacing.lg),
      child: Row(
        mainAxisAlignment: .center,
        spacing: AppSpacing.md,
        children: [
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: playback.position,
              builder: (context, position, _) => Text(FormatUtils.clipTime(position), textAlign: .end, style: style),
            ),
          ),
          ListenableBuilder(
            listenable: playback,
            builder: (context, _) => AppIconButton(
              icon: playback.isPlaying ? Symbols.pause_rounded : Symbols.play_arrow_rounded,
              label: playback.isPlaying ? LibraryMessages.pause : LibraryMessages.play,
              onPressed: playback.toggle,
            ),
          ),
          Expanded(
            child: Text(FormatUtils.clipTime(total), style: style.copyWith(color: context.colors.textSecondary)),
          ),
        ],
      ),
    );
  }
}
