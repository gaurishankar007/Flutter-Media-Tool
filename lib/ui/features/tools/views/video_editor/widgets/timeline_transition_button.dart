import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// Where two clips meet: opens their transition. Filled when there's one.
class const TimelineTransitionButton({super.key, required final bool active, required final VoidCallback onPressed})
    extends StatelessWidget {
  static const size = 28.0;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: ToolsMessages.transition,
      child: GestureDetector(
        behavior: .opaque,
        onTap: onPressed,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: .circle,
            color: active ? colors.primary : colors.surfaceRaised,
            border: .all(color: active ? colors.onPrimary : colors.outline),
          ),
          child: Icon(
            active ? Symbols.transition_fade_rounded : Symbols.add_rounded,
            size: 16,
            color: active ? colors.onPrimary : colors.textSecondary,
          ),
        ),
      ),
    );
  }
}
