import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/utils/local_media.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';

/// One page: its picture with its turn, its [number] in the new PDF and, with
/// several files, which one it's from ([caption]). [highlighted] while another
/// page is dragged over it.
class const PdfPageTile({
  super.key,
  required final PdfEditPage page,
  required final int number,
  required final bool selected,
  required final VoidCallback onTap,
  final String? caption,
  final bool highlighted = false,
}) extends ConsumerWidget {
  /// Photos are decoded at this width, not at full size.
  static const _decodeWidth = 480;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final picture = ref.watch(pdfEditorProvider.select((state) => state.thumbnailOf(page)));
    final icon = Icon(page.isImage ? Symbols.image_rounded : Symbols.description_rounded, color: colors.textMuted);
    return Semantics(
      button: true,
      selected: selected,
      label: ToolsMessages.page(number),
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.mdAll,
          side: BorderSide(
            color: selected || highlighted ? colors.primaryText : colors.outline,
            width: selected || highlighted ? 2 : 1,
          ),
        ),
        clipBehavior: .antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const .all(AppSpacing.sm),
            child: Column(
              spacing: AppSpacing.xs,
              children: [
                Expanded(
                  child: Stack(
                    fit: .expand,
                    children: [
                      if (picture == null)
                        icon
                      else
                        RotatedBox(
                          quarterTurns: page.quarterTurns,
                          child: Image(
                            image: ResizeImage.resizeIfNeeded(_decodeWidth, null, LocalMedia.image(picture)),
                            fit: .contain,
                            gaplessPlayback: true,
                            errorBuilder: (_, _, _) => icon,
                          ),
                        ),
                      if (selected)
                        Align(
                          alignment: .topRight,
                          child: DecoratedBox(
                            decoration: BoxDecoration(color: colors.background, shape: .circle),
                            child: Icon(Symbols.check_circle_rounded, fill: 1, color: colors.primaryText),
                          ),
                        ),
                    ],
                  ),
                ),
                Text('$number', style: context.text.label),
                if (caption case final caption?)
                  Text(
                    caption,
                    maxLines: 1,
                    overflow: .ellipsis,
                    style: context.text.caption.copyWith(color: colors.textSecondary),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
