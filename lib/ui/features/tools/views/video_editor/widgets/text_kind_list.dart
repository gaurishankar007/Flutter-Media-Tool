import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/text_overlay.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/icons/gradient_icon_tile.dart';

/// The kinds of text to add; closes its sheet with the tapped [TextKind].
class const TextKindList({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        Padding(
          padding: const .only(bottom: AppSpacing.sm),
          child: Text(ToolsMessages.addText, style: context.text.headline),
        ),
        for (final (kind, icon, title, body) in const [
          (TextKind.title, Symbols.title_rounded, ToolsMessages.textTitle, ToolsMessages.textTitleBody),
          (TextKind.subtitle, Symbols.subtitles_rounded, ToolsMessages.textSubtitle, ToolsMessages.textSubtitleBody),
          (TextKind.caption, Symbols.closed_caption_rounded, ToolsMessages.textCaption, ToolsMessages.textCaptionBody),
          (
            TextKind.watermark,
            Symbols.branding_watermark_rounded,
            ToolsMessages.textWatermark,
            ToolsMessages.textWatermarkBody,
          ),
        ])
          InkWell(
            borderRadius: AppRadius.mdAll,
            onTap: () => Navigator.of(context).pop(kind),
            child: Padding(
              padding: const .symmetric(vertical: AppSpacing.sm + 2),
              child: Row(
                spacing: AppSpacing.md + 2,
                children: [
                  GradientIconTile(icon: icon, size: 38),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: .start,
                      children: [
                        Text(title, style: context.text.bodyStrong),
                        Text(body, style: context.text.label.copyWith(color: context.colors.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
