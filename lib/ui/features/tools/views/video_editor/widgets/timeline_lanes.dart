import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/buttons/ghost_button.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_pick.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_transition_sheet.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_clip_tile.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_handle.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_playhead.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_ruler.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_sound_clip.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_texts.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_transition_button.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_trim_handle.dart';

/// The ruler, every clip on its lane, the selected clip's handles and the
/// playhead. Drags show a draft and become one edit when they end.
class const TimelineLanes({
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
    final selectedId = state.selectedId;
    final draft = useState<TimelineClip?>(null);
    final rowColor = context.colors.surface;

    TimelineClip shown(TimelineClip clip) => draft.value?.id == clip.id ? draft.value! : clip;
    double x(double seconds) => TimelineMetrics.inset + seconds * pixelsPerSecond;
    double width(TimelineClip clip) => math.max(2, shown(clip).length * pixelsPerSecond);

    void select(TimelineClip clip, double dx) {
      notifier.select(clip.id);
      playback.seek(clip.at + dx / pixelsPerSecond);
    }

    // The selected clip last, so a draft that grows covers its neighbours.
    List<TimelineClip> ordered(TimelineLane lane) => [
      ...edit.lane(lane).where((clip) => clip.id != selectedId),
      ...edit.lane(lane).where((clip) => clip.id == selectedId),
    ];

    return GestureDetector(
      behavior: .opaque,
      onTapUp: (details) {
        notifier.select(null);
        playback.seek((details.localPosition.dx - TimelineMetrics.inset) / pixelsPerSecond);
      },
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: TimelineMetrics.ruler,
            child: TimelineRuler(pixelsPerSecond: pixelsPerSecond, onSeek: playback.seek),
          ),
          for (final (top, height) in [
            (metrics.top(.video), metrics.video),
            (metrics.soundTop, metrics.sound),
            (metrics.top(.audio1), metrics.sound),
            (metrics.top(.audio2), metrics.sound),
            (metrics.textTop, metrics.text),
          ])
            Positioned(
              left: 0,
              right: 0,
              top: top,
              height: height,
              child: ColoredBox(color: rowColor),
            ),
          for (final clip in ordered(.video))
            Positioned(
              key: ValueKey('picture-${clip.id}'),
              left: x(shown(clip).at),
              width: width(clip),
              top: metrics.top(.video),
              height: metrics.video,
              child: TimelineClipTile(
                clip: shown(clip),
                artPath: state.art[clip.source.path]?.filmstripPath,
                showsSound: false,
                selected: clip.id == selectedId,
                silent: false,
                color: context.colors.primary,
                onTap: (dx) => select(clip, dx),
              ),
            ),
          for (final lane in TimelineLane.values)
            for (final clip in ordered(lane))
              if (clip.source.hasAudio)
                Positioned(
                  key: ValueKey('sound-${clip.id}'),
                  left: x(shown(clip).at),
                  width: width(clip),
                  top: lane == .video ? metrics.soundTop : metrics.top(lane),
                  height: metrics.sound,
                  child: TimelineSoundClip(
                    playback: playback,
                    lane: lane,
                    clip: clip,
                    draft: draft,
                    pixelsPerSecond: pixelsPerSecond,
                    onTap: (dx) => select(clip, dx),
                  ),
                ),
          for (final lane in TimelineLane.audioLanes)
            if (edit.lane(lane).isEmpty)
              Positioned(
                left: TimelineMetrics.inset - AppSpacing.md,
                top: metrics.top(lane),
                height: metrics.sound,
                child: GhostButton(
                  label: ToolsMessages.addAudio,
                  icon: Symbols.add_rounded,
                  onPressed: state.isReading || state.isEmpty
                      ? null
                      : () => showAddAudioSheet(context, ref, lane: lane, at: playback.position.value),
                ),
              ),
          Positioned(
            left: 0,
            right: 0,
            top: metrics.textTop,
            height: metrics.text,
            child: TimelineTexts(playback: playback, metrics: metrics, pixelsPerSecond: pixelsPerSecond),
          ),
          if (state.selected case (final lane, final clip))
            for (final atStart in [true, false])
              Positioned(
                key: ValueKey('handle-$atStart'),
                left: atStart ? x(shown(clip).at) - TimelineHandle.width : x(shown(clip).endsAt),
                width: TimelineHandle.width,
                top: metrics.top(lane),
                height: metrics.height(lane),
                child: TimelineTrimHandle(
                  playback: playback,
                  lane: lane,
                  clip: clip,
                  atStart: atStart,
                  draft: draft,
                  pixelsPerSecond: pixelsPerSecond,
                ),
              ),
          for (final (index, clip) in edit.video.indexed)
            if (index > 0)
              Positioned(
                key: ValueKey('transition-${clip.id}'),
                left: x(clip.at + edit.overlapAt(index) / 2) - TimelineTransitionButton.size / 2,
                top: metrics.joinCenter - TimelineTransitionButton.size / 2,
                child: TimelineTransitionButton(
                  active: clip.transition != .none,
                  onPressed: () => showTransitionSheet(context, playback: playback, clipId: clip.id),
                ),
              ),
          Positioned.fill(
            child: TimelinePlayhead(position: playback.position, pixelsPerSecond: pixelsPerSecond),
          ),
        ],
      ),
    );
  }
}
