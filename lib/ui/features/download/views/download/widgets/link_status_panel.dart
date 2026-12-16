import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/site.dart';
import 'package:media_tool/ui/core/themes/app_motion.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/features/download/providers/link_input/link_input_notifier.dart';

/// Under the link field: what the link is.
class const LinkStatusPanel({super.key, required final LinkStatus status, final Site? site}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (icon, text, color) = switch (status) {
      .empty => (null, null, colors.textSecondary),
      .notALink => (Symbols.help_rounded, DownloadMessages.notALink, colors.textSecondary),
      .unsupported => (Symbols.block_rounded, DownloadMessages.unsupportedLink, colors.warning),
      .recognised => (Symbols.check_circle_rounded, DownloadMessages.recognised(site!.label), colors.success),
    };

    return AnimatedSize(
      duration: AppMotion.normal,
      curve: AppMotion.standard,
      alignment: .topCenter,
      child: text == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const .only(top: AppSpacing.md),
              // The icon stays on the first line when the text wraps (large text sizes).
              child: Row(
                crossAxisAlignment: .start,
                spacing: AppSpacing.sm,
                children: [
                  Icon(icon, size: 18, color: color, fill: 1),
                  Expanded(
                    child: Text(text, style: context.text.label.copyWith(color: color)),
                  ),
                ],
              ),
            ),
    );
  }
}
