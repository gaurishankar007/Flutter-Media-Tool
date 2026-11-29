import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/video_quality.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/chips/chip_row.dart';
import 'package:media_tool/ui/core/ui/base/chips/select_chip.dart';

/// Best, 4K … 480p for a whole playlist / channel: a cap, since each video
/// has its own qualities (and sizes aren't known before downloading).
class const ListQualityChips({
  super.key,
  required final VideoQuality selected,
  required final ValueChanged<VideoQuality> onSelected,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final secondary = context.text.label.copyWith(color: context.colors.textSecondary);
    return Column(
      crossAxisAlignment: .start,
      spacing: AppSpacing.sm,
      children: [
        Text(DownloadMessages.quality, style: secondary),
        ChipRow(
          wrap: true,
          children: [
            for (final quality in VideoQuality.values)
              SelectChip(
                label: switch (quality.resolution) {
                  null => DownloadMessages.best,
                  final resolution => DownloadMessages.resolution(resolution),
                },
                selected: quality == selected,
                onSelected: () => onSelected(quality),
              ),
          ],
        ),
        Text(DownloadMessages.listQualityHint, style: context.text.caption.copyWith(color: context.colors.textMuted)),
      ],
    );
  }
}
