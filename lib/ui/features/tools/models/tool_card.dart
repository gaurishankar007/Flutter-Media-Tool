import 'package:auto_route/auto_route.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/routing/routes.gr.dart';

/// The Tools tab's cards, in order, and the screen each opens.
enum ToolCard {
  convert(Symbols.swap_horiz_rounded, ToolsMessages.convertTitle, ToolsMessages.convertCard),
  editVideo(Symbols.video_settings_rounded, ToolsMessages.editVideo, ToolsMessages.editVideoCard),
  gif(Symbols.gif_box_rounded, ToolsMessages.gifMaker, ToolsMessages.gifMakerCard),
  editPdf(Symbols.picture_as_pdf_rounded, ToolsMessages.editPdf, ToolsMessages.editPdfCard),
  editImage(Symbols.crop_rotate_rounded, ToolsMessages.editImage, ToolsMessages.editImageCard);

  new(this.icon, this.title, this.body);

  final IconData icon;
  final String title;
  final String body;

  PageRouteInfo get route => switch (this) {
    .convert => const ConvertRoute(),
    .editVideo => const VideoEditorRoute(),
    .gif => const GifMakerRoute(),
    .editPdf => const PdfEditorRoute(),
    .editImage => ToolRoute(tool: .editImage),
  };
}
