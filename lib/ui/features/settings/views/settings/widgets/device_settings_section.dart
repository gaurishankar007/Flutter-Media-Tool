import 'package:auto_route/auto_route.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/routing/routes.gr.dart';
import 'package:media_tool/ui/features/settings/widgets/settings_section.dart';
import 'package:media_tool/ui/features/settings/widgets/settings_tile.dart';

/// Opens the System page (live device stats and speed tests).
class const DeviceSettingsSection({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SettingsSection(
      title: SettingsMessages.device,
      children: [
        SettingsTile(
          icon: Symbols.monitoring_rounded,
          title: SystemMessages.title,
          subtitle: SettingsMessages.systemBody,
          onTap: () => context.router.push(const SystemRoute()),
        ),
      ],
    );
  }
}
