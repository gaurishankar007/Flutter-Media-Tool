import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:media_tool/ui/core/utils/local_media.dart';

/// The decoded picture at [path] for a painter; null until it's loaded.
ui.Image? useUiImage(String? path) => useFuture(
  useMemoized(() => path == null ? null : _decode(LocalMedia.image(path)), [path]),
  preserveState: false,
).data;

Future<ui.Image?> _decode(ImageProvider provider) {
  final result = Completer<ui.Image?>();
  final stream = provider.resolve(.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) {
      if (!result.isCompleted) {
        result.complete(info.image);
      }
      stream.removeListener(listener);
    },
    onError: (_, _) {
      if (!result.isCompleted) {
        result.complete(null);
      }
    },
  );
  stream.addListener(listener);
  return result.future;
}
