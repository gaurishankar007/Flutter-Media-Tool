import 'dart:math' as math;

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/hooks/editor_playback.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/editor_transport.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_headers.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_lanes.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_zoom_buttons.dart';

/// The transport over the timeline: the videos, their own sound, two lanes for added sound, and the texts.
/// Scrolls sideways once zoomed in, and follows the playhead while playing.
class const EditorTimeline({super.key, required final EditorPlayback playback, required final bool compact})
    extends HookConsumerWidget {
  static const _maxPixelsPerSecond = 240.0;
  static const _zoomStep = 1.6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(videoEditorProvider.select((state) => math.max<double>(state.edit.totalSeconds, 1)));
    final rows = ref.watch(videoEditorProvider.select((state) => state.edit.textRows().length));
    final metrics = TimelineMetrics(compact: compact, textRows: math.max(1, rows));
    final scroll = useScrollController();
    final zoom = useState<double>(1);
    final scale = useRef<double>(1);

    useEffect(() {
      void follow() {
        if (!playback.isPlaying || !scroll.hasClients) {
          return;
        }
        final x = TimelineMetrics.inset + playback.position.value * scale.value;
        final view = scroll.position;
        if (x < view.pixels || x > view.pixels + view.viewportDimension - TimelineMetrics.inset) {
          scroll.jumpTo((x - TimelineMetrics.inset).clamp(0, view.maxScrollExtent));
        }
      }

      playback.position.addListener(follow);
      return () => playback.position.removeListener(follow);
    }, [playback, scroll]);

    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = constraints.maxWidth - metrics.headerWidth;
        final fit = (viewport - TimelineMetrics.inset * 2) / total;
        final most = math.max<double>(1, _maxPixelsPerSecond / fit);
        final current = zoom.value.clamp(1, most).toDouble();
        final pixels = scale.value = fit * current;
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: EditorTransport(playback: playback)),
                TimelineZoomButtons(
                  onZoomOut: current <= 1 ? null : () => zoom.value = math.max(1, current / _zoomStep),
                  onZoomIn: current >= most ? null : () => zoom.value = math.min(most, current * _zoomStep),
                ),
              ],
            ),
            SizedBox(
              height: metrics.total + AppSpacing.sm,
              child: Row(
                crossAxisAlignment: .start,
                children: [
                  TimelineHeaders(metrics: metrics),
                  Expanded(
                    child: Scrollbar(
                      controller: scroll,
                      child: SingleChildScrollView(
                        controller: scroll,
                        scrollDirection: .horizontal,
                        child: SizedBox(
                          width: math.max(viewport, total * pixels + TimelineMetrics.inset * 2),
                          height: metrics.total + AppSpacing.sm,
                          child: TimelineLanes(playback: playback, metrics: metrics, pixelsPerSecond: pixels),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
