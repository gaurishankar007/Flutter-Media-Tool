import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_transition.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_slider.dart';
import 'package:media_tool/ui/core/ui/base/sheets/app_bottom_sheet.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/choice_section.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// Picks how clip [clipId] comes in, then plays it in the preview.
Future<void> showTransitionSheet(BuildContext context, {required EditorPlayback playback, required String clipId}) =>
    showAppBottomSheet<void>(
      context,
      child: EditorTransitionSheet(playback: playback, clipId: clipId),
    );

/// The look and length of the transition into one clip.
class const EditorTransitionSheet({super.key, required final EditorPlayback playback, required final String clipId})
    extends ConsumerWidget {
  /// Shown before and after the transition (seconds).
  static const _lead = 0.6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final edit = ref.watch(videoEditorProvider.select((state) => state.edit));
    final notifier = ref.read(videoEditorProvider.notifier);
    final index = edit.video.indexWhere((clip) => clip.id == clipId);
    if (index < 1) {
      return const SizedBox.shrink();
    }
    final clip = edit.video[index];
    final overlap = edit.overlapAt(index);

    void play() {
      final edit = ref.read(videoEditorProvider).edit;
      final clip = edit.find(clipId)?.$2;
      if (clip == null) {
        return;
      }
      // Now, not with the next frame: it has to play the new edit.
      playback
        ..update(edit)
        ..playRange(clip.at - _lead, clip.at + edit.overlapAt(edit.video.indexOf(clip)) + _lead);
    }

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        ChoiceSection<VideoTransition>(
          title: ToolsMessages.transition,
          choices: const [
            (value: .none, label: ToolsMessages.transitionNone),
            (value: .crossfade, label: ToolsMessages.transitionCrossfade),
            (value: .fadeBlack, label: ToolsMessages.transitionFadeBlack),
            (value: .slide, label: ToolsMessages.transitionSlide),
            (value: .slideBack, label: ToolsMessages.transitionSlideBack),
            (value: .wipe, label: ToolsMessages.transitionWipe),
            (value: .softWipe, label: ToolsMessages.transitionSoftWipe),
            (value: .swipeUp, label: ToolsMessages.transitionSwipeUp),
            (value: .swipeDown, label: ToolsMessages.transitionSwipeDown),
            (value: .whip, label: ToolsMessages.transitionWhip),
            (value: .whipUp, label: ToolsMessages.transitionWhipUp),
            (value: .zoom, label: ToolsMessages.transitionZoom),
            (value: .flash, label: ToolsMessages.transitionFlash),
            (value: .glitch, label: ToolsMessages.transitionGlitch),
            (value: .blur, label: ToolsMessages.transitionBlur),
            (value: .circle, label: ToolsMessages.transitionCircle),
            (value: .clock, label: ToolsMessages.transitionClock),
            (value: .doors, label: ToolsMessages.transitionDoors),
            (value: .shutter, label: ToolsMessages.transitionShutter),
            (value: .iris, label: ToolsMessages.transitionIris),
            (value: .box, label: ToolsMessages.transitionBox),
            (value: .squeeze, label: ToolsMessages.transitionSqueeze),
            (value: .blinds, label: ToolsMessages.transitionBlinds),
            (value: .grey, label: ToolsMessages.transitionGrey),
          ],
          selected: clip.transition,
          onSelected: (transition) {
            notifier.setTransition(clipId, transition: transition);
            play();
          },
        ),
        if (clip.transition != .none) ...[
          const SizedBox(height: AppSpacing.lg),
          AppSlider(
            label: ToolsMessages.transitionLength,
            valueLabel: ToolsMessages.seconds(clip.transitionSeconds.toStringAsFixed(1)),
            value: clip.transitionSeconds,
            min: VideoTransition.minSeconds,
            max: VideoTransition.maxSeconds,
            divisions: 17,
            onChanged: (seconds) {
              notifier.setTransition(clipId, seconds: seconds);
              play();
            },
          ),
          if (overlap < clip.transitionSeconds - 0.05)
            OptionNote(text: ToolsMessages.transitionShortened(overlap.toStringAsFixed(1))),
          const OptionNote(text: ToolsMessages.transitionNote),
        ],
        if (edit.video.length > 2) ...[
          const SizedBox(height: AppSpacing.sm),
          GhostButton(
            label: ToolsMessages.transitionEverywhere,
            icon: Symbols.done_all_rounded,
            onPressed: () => notifier.useTransitionEverywhere(clipId),
          ),
        ],
      ],
    );
  }
}
