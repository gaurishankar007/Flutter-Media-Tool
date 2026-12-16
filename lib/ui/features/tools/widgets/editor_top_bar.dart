import 'package:auto_route/auto_route.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/providers/screen_type/screen_type.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/app_icon_button.dart';
import 'package:media_tool/ui/core/ui/base/buttons/gradient_button.dart';
import 'package:media_tool/ui/core/ui/base/dialog/confirm_dialog.dart';
import 'package:media_tool/ui/features/system/widgets/system_usage_strip.dart';

/// The video and PDF editors' top row: back (keeps the edit), undo / redo, exit
/// (asks first, then drops the edit with [onDiscard] and leaves) and Save, with
/// the device's load between them, or under them on narrow screens.
class const EditorTopBar({
  super.key,
  required final VoidCallback? onUndo,
  required final VoidCallback? onRedo,
  required final VoidCallback onDiscard,
  required final VoidCallback? onSave,
}) extends StatelessWidget {
  static const _usageWidth = 400.0;

  @override
  Widget build(BuildContext context) {
    Future<void> exit() async {
      final confirmed = await showConfirmDialog(
        context,
        title: ToolsMessages.exitEditorTitle,
        body: ToolsMessages.exitEditorBody,
        confirmLabel: ToolsMessages.exitEditor,
        destructive: true,
      );
      if (confirmed) {
        if (context.mounted) {
          await context.router.maybePop();
        }
        onDiscard();
      }
    }

    final wide = ScreenType.fromWidth(MediaQuery.widthOf(context)) != .phone;
    return Padding(
      padding: const .symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      child: Column(
        mainAxisSize: .min,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              AppIconButton(
                icon: Symbols.arrow_back_rounded,
                label: CommonMessages.back,
                onPressed: () => context.router.maybePop(),
              ),
              Expanded(
                child: wide
                    ? Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: _usageWidth),
                          child: const SystemUsageStrip(),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              AppIconButton(icon: Symbols.undo_rounded, label: ToolsMessages.undo, onPressed: onUndo),
              AppIconButton(icon: Symbols.redo_rounded, label: ToolsMessages.redo, onPressed: onRedo),
              AppIconButton(icon: Symbols.close_rounded, label: ToolsMessages.exitEditor, onPressed: exit),
              const SizedBox(width: AppSpacing.sm),
              GradientButton(label: ToolsMessages.save, compact: true, onPressed: onSave),
            ],
          ),
          if (!wide)
            const Padding(
              padding: .symmetric(horizontal: AppSpacing.xs),
              child: SystemUsageStrip(),
            ),
        ],
      ),
    );
  }
}
