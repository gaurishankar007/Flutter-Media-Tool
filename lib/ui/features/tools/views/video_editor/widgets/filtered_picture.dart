import 'package:material_ui/material_ui.dart';
import 'package:media_tool/domain/models/video_filter.dart';

/// [child] with [filter]'s colours, as strong as [amount] says.
class const FilteredPicture({
  super.key,
  required final VideoFilter filter,
  final double amount = 1,
  required final Widget child,
}) extends StatelessWidget {
  static const _white = 255.0;

  @override
  Widget build(BuildContext context) {
    if (filter == .none) {
      return child;
    }
    return ColorFiltered(
      colorFilter: .matrix([
        for (final [red, green, blue, added] in filter.matrix(amount)) ...[red, green, blue, 0, added * _white],
        ...[0, 0, 0, 1, 0],
      ]),
      child: child,
    );
  }
}
