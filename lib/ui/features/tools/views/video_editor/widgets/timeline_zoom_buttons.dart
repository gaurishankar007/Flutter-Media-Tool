import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';

/// Zooms the timeline; zoomed all the way out, everything fits.
class const TimelineZoomButtons({
  super.key,
  required final VoidCallback? onZoomOut,
  required final VoidCallback? onZoomIn,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const .symmetric(horizontal: AppSpacing.sm),
      child: Row(
        mainAxisSize: .min,
        children: [
          AppIconButton(icon: Symbols.zoom_out_rounded, label: ToolsMessages.zoomOut, size: 32, onPressed: onZoomOut),
          AppIconButton(icon: Symbols.zoom_in_rounded, label: ToolsMessages.zoomIn, size: 32, onPressed: onZoomIn),
        ],
      ),
    );
  }
}
