import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/domain/models/tool_input.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/ui/base/sheets/action_sheet.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/library/widgets/library_picker_sheet.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';

/// Picks Library videos and adds them to the end of the timeline.
Future<void> pickEditorLibraryVideos(BuildContext context, WidgetRef ref) async {
  final ids = await _pickFromLibrary(context, kind: .video, input: .video, multiple: true);
  if (ids.isNotEmpty && context.mounted) {
    await ref.read(videoEditorProvider.notifier).addLibraryVideos(ids);
  }
}

/// Asks where to get more videos from.
Future<void> showAddVideoSheet(BuildContext context, WidgetRef ref) {
  final notifier = ref.read(videoEditorProvider.notifier);
  return showActionSheet(
    context,
    title: ToolsMessages.addVideo,
    actions: [
      (
        icon: Symbols.video_library_rounded,
        label: ToolsMessages.fromLibrary,
        onTap: () => pickEditorLibraryVideos(context, ref),
        destructive: false,
      ),
      (
        icon: Symbols.photo_library_rounded,
        label: ToolsMessages.fromPhotos,
        onTap: () => notifier.pickVideos(.photos),
        destructive: false,
      ),
      (
        icon: Symbols.folder_rounded,
        label: ToolsMessages.fromFiles,
        onTap: () => notifier.pickVideos(.files),
        destructive: false,
      ),
    ],
  );
}

/// Asks where to get a sound for [lane] from; it lands at [at] seconds.
Future<void> showAddAudioSheet(BuildContext context, WidgetRef ref, {required TimelineLane lane, required double at}) {
  final notifier = ref.read(videoEditorProvider.notifier);
  return showActionSheet(
    context,
    title: ToolsMessages.addAudioTo(lane == .audio2 ? ToolsMessages.audio2Lane : ToolsMessages.audio1Lane),
    actions: [
      (
        icon: Symbols.library_music_rounded,
        label: ToolsMessages.fromLibrary,
        onTap: () async {
          final ids = await _pickFromLibrary(context, kind: .audio, input: .audio, multiple: false);
          if (ids.isNotEmpty) {
            await notifier.addLibraryAudio(lane, ids, at);
          }
        },
        destructive: false,
      ),
      (
        icon: Symbols.folder_rounded,
        label: ToolsMessages.fromFiles,
        onTap: () => notifier.pickAudio(lane, at),
        destructive: false,
      ),
    ],
  );
}

Future<List<String>> _pickFromLibrary(
  BuildContext context, {
  required MediaKind kind,
  required ToolInput input,
  required bool multiple,
}) async =>
    await showAppBottomSheet<List<String>>(
      context,
      child: LibraryPickerSheet(
        kinds: {kind},
        formats: input.extensions,
        multiple: multiple,
        emptyText: ToolsMessages.libraryNothingFits,
      ),
    ) ??
    const [];
