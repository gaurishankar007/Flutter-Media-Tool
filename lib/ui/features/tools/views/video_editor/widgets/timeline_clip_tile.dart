import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/tools/hooks/use_ui_image.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/clip_art_painter.dart';
import 'package:media_tool/ui/features/tools/views/video_editor/widgets/filtered_picture.dart';

/// One clip on a lane: its filmstrip, or its sound's waveform when
/// [showsSound]. A [silent] sound is drawn faded and flat.
class const TimelineClipTile({
  super.key,
  required final TimelineClip clip,
  required final String? artPath,
  required final bool showsSound,
  required final bool selected,
  required final bool silent,
  required final Color color,

  /// Tapped, this many pixels from its left edge.
  required final ValueChanged<double> onTap,
  final String? title,
}) extends HookWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final image = useUiImage(artPath);
    final total = clip.sourceSeconds;
    return Semantics(
      button: true,
      selected: selected,
      label: clip.source.title,
      excludeSemantics: true,
      child: GestureDetector(
        onTapUp: (details) => onTap(details.localPosition.dx),
        child: Container(
          foregroundDecoration: BoxDecoration(
            borderRadius: AppRadius.smAll,
            border: .all(color: selected ? colors.textPrimary : colors.background, width: selected ? 2 : 1),
          ),
          clipBehavior: .antiAlias,
          decoration: BoxDecoration(
            borderRadius: AppRadius.smAll,
            color: showsSound ? color.withValues(alpha: silent ? 0.08 : 0.24) : colors.surfaceRaised,
          ),
          child: Stack(
            fit: .expand,
            children: [
              if (image != null && total > 0 && !(showsSound && silent))
                FilteredPicture(
                  filter: showsSound ? .none : clip.filter,
                  amount: clip.filterAmount,
                  child: CustomPaint(
                    painter: ClipArtPainter(
                      image: image,
                      from: clip.start / total,
                      to: clip.end / total,
                      quarterTurns: clip.quarterTurns,
                      mirrored: clip.mirrored,
                      tint: showsSound ? color.withValues(alpha: 0.3 + 0.7 * clip.volume) : null,
                    ),
                  ),
                ),
              if (title case final title?)
                Padding(
                  padding: const .symmetric(horizontal: AppSpacing.sm, vertical: 2),
                  child: Text(title, maxLines: 1, overflow: .clip, softWrap: false, style: context.text.caption),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
