import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/core/ui/base/form/app_switch_tile.dart';
import 'package:media_tool/ui/core/ui/base/form/app_text_field.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_kind_list.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_sample.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/text_tint_picker.dart';

/// Asks what kind of text to add at the playhead, adds it and edits it.
Future<void> showAddTextSheet(BuildContext context, WidgetRef ref, {required EditorPlayback playback}) async {
  final kind = await showAppBottomSheet<TextKind>(context, child: const TextKindList());
  if (kind == null || !context.mounted) {
    return;
  }
  final id = ref.read(videoEditorProvider.notifier).addText(kind, playback.position.value);
  await showEditTextSheet(context, ref, playback: playback, textId: id, isNew: true);
}

/// Edits text [textId]; one left blank is removed when the sheet closes. A new
/// one's sample words are selected, so typing replaces them.
Future<void> showEditTextSheet(
  BuildContext context,
  WidgetRef ref, {
  required EditorPlayback playback,
  required String textId,
  bool isNew = false,
}) async {
  final notifier = ref.read(videoEditorProvider.notifier);
  final edit = ref.read(videoEditorProvider).edit;
  final text = edit.texts.where((text) => text.id == textId).firstOrNull;
  if (text == null) {
    return;
  }
  if (playback.isPlaying) {
    playback.toggle();
  }
  // Brings it into the preview.
  final (:from, :to) = edit.spanOf(text);
  if (playback.position.value < from || playback.position.value > to) {
    playback.seek(from);
  }
  await showAppBottomSheet<void>(
    context,
    child: EditorTextSheet(textId: textId, isNew: isNew),
  );
  if (context.mounted) {
    notifier.removeBlankText(textId);
  }
}

/// The words, style, animation, size and place of one text.
class const EditorTextSheet({super.key, required final String textId, required final bool isNew})
    extends ConsumerWidget {
  static const _places = [
    (value: (x: 0.5, y: 0.1), label: ToolsMessages.textTop),
    (value: (x: 0.5, y: 0.5), label: ToolsMessages.textMiddle),
    (value: (x: 0.5, y: 0.85), label: ToolsMessages.textBottom),
    (value: (x: 0.0, y: 0.0), label: ToolsMessages.textTopLeft),
    (value: (x: 1.0, y: 0.0), label: ToolsMessages.textTopRight),
    (value: (x: 0.0, y: 1.0), label: ToolsMessages.textBottomLeft),
    (value: (x: 1.0, y: 1.0), label: ToolsMessages.textBottomRight),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(
      videoEditorProvider.select((state) => state.edit.texts.where((text) => text.id == textId).firstOrNull),
    );
    if (text == null) {
      return const SizedBox.shrink();
    }
    void change(TextOverlay Function(TextOverlay text) change, {String? tag}) =>
        ref.read(videoEditorProvider.notifier).changeText(textId, change, tag: tag);

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        TextSample(text: text),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          hint: ToolsMessages.textHint,
          initialValue: text.text,
          maxLines: 4,
          keyboardType: .multiline,
          replaces: isNew,
          onChanged: (words) => change((text) => text.copyWith(text: words), tag: 'words'),
        ),
        ChoiceSection<TextLook>(
          title: ToolsMessages.textStyle,
          choices: const [
            (value: .outline, label: ToolsMessages.textOutline),
            (value: .shadow, label: ToolsMessages.textShadow),
            (value: .box, label: ToolsMessages.textBox),
            (value: .label, label: ToolsMessages.textLabel),
            (value: .neon, label: ToolsMessages.textNeon),
            (value: .faint, label: ToolsMessages.textFaint),
          ],
          selected: text.look,
          onSelected: (look) => change((text) => text.copyWith(look: look)),
        ),
        TextTintPicker(
          selected: text.tint,
          onSelected: (tint) => change((text) => text.copyWith(tint: tint)),
        ),
        ChoiceSection<TextFont>(
          title: ToolsMessages.textFont,
          choices: const [
            (value: .bold, label: ToolsMessages.textFontBold),
            (value: .clean, label: ToolsMessages.textFontClean),
            (value: .serif, label: ToolsMessages.textFontSerif),
            (value: .typewriter, label: ToolsMessages.textFontTypewriter),
          ],
          selected: text.font,
          onSelected: (font) => change((text) => text.copyWith(font: font)),
        ),
        ChoiceSection<TextMotion>(
          title: ToolsMessages.textMotion,
          choices: const [
            (value: .none, label: ToolsMessages.textMotionNone),
            (value: .fade, label: ToolsMessages.textMotionFade),
            (value: .slideUp, label: ToolsMessages.textMotionSlideUp),
            (value: .pop, label: ToolsMessages.textMotionPop),
            (value: .typewriter, label: ToolsMessages.textMotionTypewriter),
            (value: .words, label: ToolsMessages.textMotionWords),
          ],
          selected: text.motion,
          onSelected: (motion) => change((text) => text.copyWith(motion: motion)),
        ),
        ChoiceSection<({double x, double y})>(
          title: ToolsMessages.textPlace,
          choices: _places,
          selected: (x: text.x, y: text.y),
          onSelected: (place) => change((text) => text.copyWith(x: place.x, y: place.y)),
        ),
        const OptionNote(text: ToolsMessages.textPlaceNote),
        const SizedBox(height: AppSpacing.lg),
        AppSlider(
          label: ToolsMessages.size,
          valueLabel: ToolsMessages.percent((text.size * 100).round()),
          value: text.size,
          min: TextOverlay.minSize,
          max: TextOverlay.maxSize,
          onChanged: (size) => change((text) => text.copyWith(size: size), tag: 'size'),
        ),
        AppSwitchTile(
          title: ToolsMessages.textWholeVideo,
          value: text.wholeVideo,
          onChanged: (whole) => change((text) => text.copyWith(wholeVideo: whole)),
        ),
      ],
    );
  }
}
