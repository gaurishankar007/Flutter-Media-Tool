import 'package:material_ui/material_ui.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/themes/theme.dart';
import 'package:media_tool/ui/core/ui/base/progress/gradient_progress_bar.dart';
import 'package:media_tool/ui/features/system/models/system_metric_display.dart';

/// One load: name and percent over a thin bar, amber when nearly full.
/// [fraction] is null until the first reading.
class const UsageMeter({super.key, required final String label, required final double? fraction})
    extends StatelessWidget {
  static const _high = 0.9;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.xs,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: .ellipsis,
                  style: context.text.caption.copyWith(color: colors.textSecondary),
                ),
              ),
              Text(SystemFormat.fraction(fraction), style: context.text.numeric),
            ],
          ),
          ExcludeSemantics(
            child: GradientProgressBar(
              value: fraction ?? 0,
              height: 4,
              color: (fraction ?? 0) >= _high ? colors.warning : null,
            ),
          ),
        ],
      ),
    );
  }
}
