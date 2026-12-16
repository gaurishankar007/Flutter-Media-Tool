import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/services/clipboard_service.dart';
import 'package:media_tool/core/utils/url_utils.dart';
import 'package:media_tool/domain/models/site.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';
import 'package:media_tool/ui/features/download/providers/media_preview/media_preview_notifier.dart';

part 'link_input_state.dart';

/// The Download screen's link field: text, the cleaned-up URL and its site.
/// A recognised link opens its preview by itself: at once when pasted, after a
/// short pause when typed. Clearing the field closes that preview.
class LinkInputNotifier extends BaseNotifier<LinkInputState> {
  /// A typed link is looked up once typing stops for this long.
  static const _typingPause = Duration(seconds: 1);

  late final ClipboardService _clipboard;
  MediaPreviewNotifier? _preview;
  Timer? _typing;

  @override
  LinkInputState build() {
    _clipboard = GetIt.I<ClipboardService>();
    _preview = ref.read(mediaPreviewProvider.notifier);
    ref.onDispose(() => _typing?.cancel());
    return const LinkInputState();
  }

  void onChanged(String text) => runFlow('download.editLink', () {
    if (text.trim().isEmpty) {
      clear();
      return;
    }
    // Several characters at once is a paste (keyboard shortcut or menu).
    final pasted = text.length - state.text.length > 1;
    _typing?.cancel();
    state = _parse(text, cleanUp: pasted);
    if (pasted) {
      openPreview();
    } else {
      _typing = Timer(_typingPause, openPreview);
    }
  });

  /// Looks the link up now, unless it's already in the preview.
  void openPreview() {
    _typing?.cancel();
    if ((state.url, state.site) case (final url?, final site?) when !_isPreviewing(url)) {
      _preview?.start('$url', site);
    }
  }

  Future<void> pasteFromClipboard() => runFlow('download.paste', () async {
    final text = await _clipboard.readText();
    if (!ref.mounted) {
      return;
    }
    if (text == null || UrlUtils.extractUrl(text) == null) {
      state = state.copyWith(message: trackError(DownloadMessages.clipboardEmpty));
      return;
    }
    state = _parse(text, cleanUp: true);
    openPreview();
  });

  /// Empties the field and closes its preview (one opened from Recent stays).
  void clear() {
    _typing?.cancel();
    if (state.url case final url? when _isPreviewing(url)) {
      _preview?.close();
    }
    state = const LinkInputState();
  }

  bool _isPreviewing(Uri url) {
    final preview = ref.read(mediaPreviewProvider);
    return preview.isOpen && preview.url == '$url';
  }

  /// [cleanUp] shows the bare link instead of the pasted text around it and its
  /// tracking parameters. Never while typing: it would drop the last dot.
  static LinkInputState _parse(String text, {required bool cleanUp}) {
    if (text.trim().isEmpty) {
      return LinkInputState(text: text);
    }
    final url = UrlUtils.extractUrl(text);
    if (url == null) {
      return LinkInputState(text: text, linkStatus: .notALink);
    }
    final normalised = UrlUtils.normalise(url);
    final site = UrlUtils.detectSite(normalised);
    return LinkInputState(
      text: cleanUp ? normalised.toString() : text,
      url: normalised,
      site: site,
      linkStatus: site == null ? .unsupported : .recognised,
    );
  }
}

final linkInputProvider = NotifierProvider(LinkInputNotifier.new);
