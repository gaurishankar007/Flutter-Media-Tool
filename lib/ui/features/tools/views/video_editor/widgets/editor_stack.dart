import 'dart:math' as math;

import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/features/tools/providers/video_editor/video_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/timeline_metrics.dart';

/// The [preview] over the timeline and settings ([editing]). The preview gets
/// what they leave, but always its share; they scroll in the rest.
class const EditorStack({super.key, required final Widget preview, required final Widget editing})
    extends ConsumerWidget {
  static const _previewShare = 0.36;

  /// The transport row and the taller (text) settings.
  static const _aroundLanes = 192.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rows = ref.watch(videoEditorProvider.select((state) => state.edit.textRows().length));
    final lanes = TimelineMetrics(compact: true, textRows: math.max(1, rows)).total;
    return LayoutBuilder(
      builder: (context, constraints) {
        final height = constraints.maxHeight;
        return Column(
          children: [
            SizedBox(height: math.max(height * _previewShare, height - lanes - _aroundLanes), child: preview),
            Expanded(child: editing),
          ],
        );
      },
    );
  }
}
