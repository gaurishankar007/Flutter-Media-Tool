import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

/// Image and player sources for files in the app's folder. Only builds handles
/// (no file I/O), so Views stay off `dart:io`.
abstract final class LocalMedia {
  static ImageProvider image(String path) => FileImage(File(path));

  /// [mixes] lets several players sound at once (the video editor); otherwise
  /// iOS and Android stop one when another starts.
  static VideoPlayerController player(String path, {bool mixes = false}) =>
      VideoPlayerController.file(File(path), videoPlayerOptions: VideoPlayerOptions(mixWithOthers: mixes));
}
