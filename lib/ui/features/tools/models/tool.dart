import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/tool_input.dart';

/// One tool: its header, what it takes and its start button. The Tools tab's
/// cards are ToolCard.
/// See docs/features/tools.md#tools.
enum Tool {
  editPdf(
    icon: Symbols.picture_as_pdf_rounded,
    title: ToolsMessages.editPdf,
    body: ToolsMessages.editPdfBody,
    input: .pages,
    multiple: true,
    startLabel: ToolsMessages.savePdf,
  ),
  editVideo(
    icon: Symbols.video_settings_rounded,
    title: ToolsMessages.editVideo,
    body: ToolsMessages.editVideoBody,
    input: .video,
    multiple: true,
    startLabel: ToolsMessages.saveVideo,
  ),
  videoToGif(
    icon: Symbols.gif_box_rounded,
    title: ToolsMessages.videoToGif,
    body: ToolsMessages.videoToGifBody,
    input: .video,
    startLabel: ToolsMessages.makeGif,
  ),
  imagesToGif(
    icon: Symbols.animated_images_rounded,
    title: ToolsMessages.imagesToGif,
    body: ToolsMessages.imagesToGifBody,
    input: .images,
    multiple: true,
    minSources: 2,
    startLabel: ToolsMessages.makeGif,
  ),
  gifToVideo(
    icon: Symbols.movie_rounded,
    title: ToolsMessages.gifToVideo,
    body: ToolsMessages.gifToVideoBody,
    input: .gif,
    startLabel: ToolsMessages.makeVideo,
  ),
  editImage(
    icon: Symbols.crop_rotate_rounded,
    title: ToolsMessages.editImage,
    body: ToolsMessages.editImageBody,
    input: .images,
    startLabel: ToolsMessages.saveImage,
  );

  new({
    required this.icon,
    required this.title,
    required this.body,
    required this.input,
    required this.startLabel,
    this.multiple = false,
    this.minSources = 1,
  });

  final IconData icon;
  final String title;
  final String body;
  final ToolInput input;
  final String startLabel;

  /// Takes several files (in the user's order).
  final bool multiple;
  final int minSources;

  /// The modes of the GIF maker.
  static const gifTools = [videoToGif, imagesToGif, gifToVideo];

  /// What From Files offers.
  String get filesBody => switch (input) {
    .images => ToolsMessages.filesImagesBody,
    .pages => ToolsMessages.filesPagesBody,
    .video => ToolsMessages.filesVideoBody,
    .gif => ToolsMessages.filesGifBody,
    .audio => ToolsMessages.filesAudioBody,
  };

  /// Photos can only hold images and videos (GIFs are offered from Files).
  bool get canPickFromPhotos => input != .gif && input != .audio;
}
