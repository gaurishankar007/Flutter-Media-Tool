import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/media_kind.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/gradient_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_switch_tile.dart';
import 'package:media_tool/ui/core/ui/base/form/segmented_picker.dart';
import 'package:media_tool/ui/features/download/providers/media_preview/media_preview_notifier.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/audio_quality_chips.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_header.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_quality_chips.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/list/list_selection.dart';
import 'package:media_tool/ui/features/download/views/download/widgets/preview/reencode_hint.dart';

/// The preview of a YouTube playlist or channel: choose videos by group,
/// Video (quality cap, iPhone-compatible) or Audio, and download each chosen
/// video as its own job. See docs/features/download.md#playlists-and-channels.
class const ListPreviewBody({super.key, required final VoidCallback onDownload}) extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(mediaPreviewProvider);
    final notifier = ref.read(mediaPreviewProvider.notifier);
    final info = state.info!;
    final count = state.selectedEntries.length;

    return Column(
      crossAxisAlignment: .stretch,
      spacing: AppSpacing.lg,
      children: [
        ListHeader(info: info),
        ListSelection(
          entries: info.entries,
          groups: state.listGroups,
          selected: state.selectedEntries,
          selectedSeconds: state.selectedSeconds,
          estimatedBytes: state.estimatedListBytes,
          sizeIsPartial: state.listSizeIsPartial,
          onToggleGroup: notifier.toggleCategory,
          onToggleEntry: notifier.toggleEntry,
          onToggleAll: notifier.toggleAllEntries,
        ),
        SegmentedPicker<MediaKind>(
          segments: const [
            (value: MediaKind.video, label: DownloadMessages.video, icon: Symbols.movie_rounded),
            (value: MediaKind.audio, label: DownloadMessages.audio, icon: Symbols.music_note_rounded),
          ],
          selected: state.kind,
          onSelected: notifier.selectKind,
        ),
        if (state.kind == .video) ...[
          ListQualityChips(selected: state.listQuality, onSelected: notifier.selectListQuality),
          AppSwitchTile(
            title: SettingsMessages.iphoneCompatible,
            subtitle: SettingsMessages.iphoneCompatibleBody,
            icon: Symbols.phone_iphone_rounded,
            value: state.iphoneCompatible,
            onChanged: notifier.setIphoneCompatible,
          ),
          if (state.mayReencodeList) const ReencodeHint(text: DownloadMessages.listReencodeHint),
        ] else
          AudioQualityChips(selected: state.audioQuality, onSelected: notifier.selectAudioQuality),
        GradientButton(
          label: DownloadMessages.downloadList(count, audio: state.kind == .audio),
          icon: Symbols.download_rounded,
          expand: true,
          onPressed: count == 0 ? null : onDownload,
        ),
      ],
    );
  }
}
