import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/theme.dart';

/// A checkbox for a playlist / channel video or group. [value] `null` shows
/// a group that's partly chosen.
class const ListCheckbox({super.key, required final bool? value, required final VoidCallback onChanged})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Checkbox(
      value: value,
      tristate: true,
      onChanged: (_) => onChanged(),
      activeColor: colors.primary,
      side: BorderSide(color: colors.textMuted, width: 1.5),
      shape: const RoundedRectangleBorder(borderRadius: .all(.circular(5))),
    );
  }
}
