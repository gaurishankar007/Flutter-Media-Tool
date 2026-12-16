import 'package:auto_route/auto_route.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/utils/extensions/ref_extension.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_source_tiles.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_workspace.dart';
import 'package:media_tool/ui/features/tools/widgets/editor_scaffold.dart';

/// Trim, split, merge, mute and add sound to videos on one timeline: pick
/// videos → edit → save → result. See docs/features/tools.md.
@RoutePage()
class const VideoEditorScreen({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listenMessages(videoEditorProvider, context);
    return EditorScaffold(
      tool: .editVideo,
      isEmpty: ref.watch(videoEditorProvider.select((state) => state.isEmpty && state.undo.isEmpty)),
      sourcesTitle: ToolsMessages.pickVideos,
      sources: const EditorSourceTiles(),
      workspace: const EditorWorkspace(),
      onDone: ref.read(videoEditorProvider.notifier).clear,
    );
  }
}
