import 'package:auto_route/auto_route.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/speed_test.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/cards/app_card.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_back_button.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_header.dart';
import 'package:media_tool/ui/core/ui/base/layout/screen_scroll_view.dart';
import 'package:media_tool/ui/core/ui/base/states/empty_state.dart';
import 'package:media_tool/ui/core/ui/base/states/shimmer_box.dart';
import 'package:media_tool/ui/core/utils/toast_util.dart';
import 'package:media_tool/ui/features/system/models/monitor_visibility.dart';
import 'package:media_tool/ui/features/system/providers/system_monitor/system_monitor_notifier.dart';
import 'package:media_tool/ui/features/system/views/system/widgets/metric_cards_grid.dart';
import 'package:media_tool/ui/features/system/views/system/widgets/system_metric_card.dart';

/// Settings → System: live device stats, one card per supported metric with the
/// last minute as a sparkline. Polls only while this page is on screen and the
/// app is visible.
@RoutePage()
class const SystemScreen({super.key}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final onScreen = isAppVisible(useAppLifecycleState()) && (ModalRoute.isCurrentOf(context) ?? true);
    // Not watching while hidden lets the autoDispose notifier stop polling.
    final state = onScreen ? ref.watch(systemMonitorProvider) : const SystemMonitorState();
    if (onScreen) {
      // Only speed tests set a message; the background monitor never does.
      ref.listen(systemMonitorProvider.select((state) => state.message), (previous, next) {
        if (next != null && next != previous) {
          ToastUtil.showStateMessage(context, next);
        }
      });
    }

    return Scaffold(
      body: ScreenScrollView(
        children: [
          const ScreenBackButton(),
          const ScreenHeader(title: SystemMessages.title, subtitle: SystemMessages.subtitle),
          if (!state.metricsKnown)
            const MetricCardsGrid(
              children: [
                ShimmerBox(height: 200, borderRadius: AppRadius.lgAll),
                ShimmerBox(height: 200, borderRadius: AppRadius.lgAll),
              ],
            )
          else if (state.metrics.isEmpty)
            const AppCard(
              child: EmptyState(
                icon: Symbols.monitoring_rounded,
                title: SystemMessages.unavailableTitle,
                body: SystemMessages.unavailableBody,
              ),
            )
          else
            MetricCardsGrid(
              children: [
                for (final metric in state.metrics)
                  SystemMetricCard(
                    metric: metric,
                    latest: state.latest,
                    history: state.history,
                    live: state.liveMetrics.contains(metric),
                    storage: state.storage,
                    battery: state.battery,
                    hardware: state.hardware,
                    speedResult: switch (metric) {
                      .memory => state.speedResults[SpeedTest.memory],
                      .storage => state.speedResults[SpeedTest.storage],
                      _ => null,
                    },
                    runningTest: state.runningTest,
                    onSpeedTest: ref.read(systemMonitorProvider.notifier).runSpeedTest,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
