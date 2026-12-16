import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/utils/text_overlay_art.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/text/section_header.dart';

/// The colours a text can have, as round swatches.
class const TextTintPicker({
  super.key,
  required final TextTint selected,
  required final ValueChanged<TextTint> onSelected,
}) extends StatelessWidget {
  static const _size = 44.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        const SectionHeader(title: ToolsMessages.textColour),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final tint in TextTint.values)
              Semantics(
                button: true,
                selected: tint == selected,
                label: ToolsMessages.textTint(tint),
                child: InkWell(
                  onTap: () => onSelected(tint),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: _size,
                    height: _size,
                    padding: const .all(AppSpacing.xs),
                    decoration: BoxDecoration(
                      shape: .circle,
                      border: .all(color: tint == selected ? colors.primaryText : Colors.transparent, width: 2),
                    ),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: .circle,
                        color: TextOverlayArt.colorOf(tint),
                        border: .all(color: colors.outline),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
