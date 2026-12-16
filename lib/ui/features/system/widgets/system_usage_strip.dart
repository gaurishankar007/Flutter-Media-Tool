import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/system/models/monitor_visibility.dart';
import 'package:media_tool/ui/features/system/models/system_metric_display.dart';
import 'package:media_tool/ui/features/system/providers/system_usage/system_usage_notifier.dart';
import 'package:media_tool/ui/features/system/widgets/usage_meter.dart';

/// The device's CPU, GPU and RAM load in one row, for screens that work it
/// hard (tools, convert). Shows what this platform reports, and nothing at all
/// when that's nothing. Polls only while it's on screen; a sheet on top of its
/// screen doesn't stop it.
class const SystemUsageStrip({super.key}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Off under another page, where tickers are off too.
    final onScreen = isAppVisible(useAppLifecycleState()) && TickerMode.valuesOf(context).enabled;
    final state = onScreen ? ref.watch(systemUsageProvider) : null;
    final last = useRef<SystemUsageState?>(null);
    final shown = last.value = state ?? last.value;
    if (shown == null || shown.metrics.isEmpty) {
      return const SizedBox.shrink();
    }
    return Tooltip(
      message: SystemMessages.usageNote,
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          for (final metric in shown.metrics)
            Expanded(
              child: UsageMeter(label: metric.label, fraction: metric.fractionOf(shown.latest)),
            ),
        ],
      ),
    );
  }
}
