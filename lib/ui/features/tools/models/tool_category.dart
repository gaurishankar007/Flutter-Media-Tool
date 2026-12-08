import 'package:media_tool/core/messages/app_messages.dart';

/// The Tools hub's sections, in order.
enum ToolCategory {
  gifVideo(ToolsMessages.categoryGifVideo),
  image(ToolsMessages.categoryImage),
  pdf(ToolsMessages.categoryPdf);

  new(this.label);

  final String label;
}
