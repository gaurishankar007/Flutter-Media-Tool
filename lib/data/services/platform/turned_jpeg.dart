import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart';

/// A JPEG shown turned in a PDF; the file itself is embedded untouched.
/// [MemoryImage] takes an orientation too, but drops it when writing.
final class TurnedJpeg(
  final Uint8List _bytes, {
  required int width,
  required int height,
  required PdfImageOrientation orientation,
}) extends ImageProvider {
  this : super(width, height, orientation, null);

  @override
  PdfImage buildImage(Context context, {int? width, int? height}) =>
      PdfImage.jpeg(context.document, image: _bytes, orientation: orientation);
}
