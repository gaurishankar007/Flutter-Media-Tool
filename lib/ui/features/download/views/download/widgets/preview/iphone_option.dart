import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/ui/base/chips/chip_row.dart';
import 'package:media_tool/ui/core/ui/base/chips/select_chip.dart';
import 'package:media_tool/ui/core/ui/base/form/app_switch_tile.dart';
import 'package:media_tool/ui/features/download/providers/media_preview/media_preview_notifier.dart';
import 'package:media_tool/ui/features/settings/providers/settings/settings_notifier.dart';

/// iPhone-compatible video: the full switch on iOS / macOS, where it matters
/// most; elsewhere a compact "Plays on iPhone" chip for videos sent to an iPhone.
class const IphoneOption({super.key}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iphoneByDefault = ref.watch(settingsProvider.select((state) => state.iphoneByDefault));
    final value = ref.watch(mediaPreviewProvider.select((state) => state.iphoneCompatible));
    final notifier = ref.read(mediaPreviewProvider.notifier);

    if (iphoneByDefault) {
      return AppSwitchTile(
        title: SettingsMessages.iphoneCompatible,
        subtitle: SettingsMessages.iphoneCompatibleBody,
        icon: Symbols.phone_iphone_rounded,
        value: value,
        onChanged: notifier.setIphoneCompatible,
      );
    }
    return ChipRow(
      wrap: true,
      children: [
        SelectChip(
          label: DownloadMessages.playsOnIphone,
          icon: Symbols.phone_iphone_rounded,
          selected: value,
          onSelected: () => notifier.setIphoneCompatible(!value),
        ),
      ],
    );
  }
}
