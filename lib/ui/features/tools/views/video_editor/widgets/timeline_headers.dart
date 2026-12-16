import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_lane_header.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';

/// The names of the lanes, beside them; tapping a sound lane's turns it off or on.
class const TimelineHeaders({super.key, required final TimelineMetrics metrics}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final muted = ref.watch(videoEditorProvider.select((state) => state.edit.muted));
    final notifier = ref.read(videoEditorProvider.notifier);
    return SizedBox(
      width: metrics.headerWidth,
      child: Padding(
        padding: const .only(top: TimelineMetrics.ruler),
        child: Column(
          spacing: TimelineMetrics.gap,
          children: [
            SizedBox(
              height: metrics.video,
              child: TimelineLaneHeader(
                icon: Symbols.movie_rounded,
                name: ToolsMessages.videoLane,
                label: ToolsMessages.videoLane,
                compact: metrics.compact,
              ),
            ),
            for (final (lane, name) in const [
              (TimelineLane.video, ToolsMessages.videoSoundLane),
              (TimelineLane.audio1, ToolsMessages.audio1Lane),
              (TimelineLane.audio2, ToolsMessages.audio2Lane),
            ])
              SizedBox(
                height: metrics.sound,
                child: TimelineLaneHeader(
                  icon: muted.contains(lane) ? Symbols.volume_off_rounded : Symbols.volume_up_rounded,
                  name: name,
                  label: muted.contains(lane) ? ToolsMessages.unmuteLane(name) : ToolsMessages.muteLane(name),
                  compact: metrics.compact,
                  off: muted.contains(lane),
                  onPressed: () => notifier.toggleLane(lane),
                ),
              ),
            SizedBox(
              height: metrics.text,
              child: TimelineLaneHeader(
                icon: Symbols.title_rounded,
                name: ToolsMessages.textLane,
                label: ToolsMessages.textLane,
                compact: metrics.compact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
