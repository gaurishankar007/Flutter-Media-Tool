import 'dart:math' as math;

import 'package:equatable/equatable.dart';
import 'package:media_tool/domain/models/convert_format.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/pdf_layout.dart';

/// One page in the PDF editor: page [index] (0-based) of a PDF, or a picture
/// that becomes a page. [quarterTurns] are clockwise, on top of its own rotation.
final class const PdfEditPage({
  required final String id,
  required final LocalMediaInfo source,
  final int index = 0,
  final int quarterTurns = 0,
}) extends Equatable {
  bool get isImage => source.kind == .photo;

  PdfEditPage turned(int by) =>
      PdfEditPage(id: id, source: source, index: index, quarterTurns: (quarterTurns + by) % 4);

  @override
  List<Object?> get props => [id, source, index, quarterTurns];
}

/// What the PDF editor saves: one PDF, one per part, or an image per page.
enum PdfOutput { single, parts, images }

/// How the pages are cut into several PDFs.
enum PdfSplitMode { each, every, ranges }

/// The PDF editor's save options. Each [output] reads only its own.
final class const PdfExport({
  final PdfOutput output = .single,

  // Parts.
  final PdfSplitMode splitMode = .each,
  final int pagesPerPart = 2,
  final String ranges = '',

  /// PDFs: redraws pages as JPEGs to make them smaller; null keeps them as they are.
  final PdfCompressLevel? compression,

  // Pictures that become pages.
  final PdfPaperSize paper = .a4,
  final PdfOrientation orientation = .auto,
  final PdfMargin margin = .small,

  // Images.
  final ConvertFormat imageFormat = .jpg,
  final PdfRenderDpi dpi = .standard,
}) extends Equatable {
  /// The parts [pageCount] pages are cut into, as 0-based positions. Null when
  /// the typed ranges can't be read, empty when there are none yet.
  List<List<int>>? partsOf(int pageCount) {
    List<int> span(int from, int to) => [for (var page = from; page < to; page++) page];
    switch (splitMode) {
      case .each:
        return [for (var page = 0; page < pageCount; page++) span(page, page + 1)];
      case .every:
        final size = math.max(1, pagesPerPart);
        return [for (var first = 0; first < pageCount; first += size) span(first, math.min(first + size, pageCount))];
      case .ranges:
        final parts = <List<int>>[];
        for (final text in ranges.split(',').map((part) => part.trim()).where((part) => part.isNotEmpty)) {
          final bounds = text.split('-').map((bound) => int.tryParse(bound.trim())).toList();
          final (first, last) = switch (bounds) {
            [final single?] => (single, single),
            [final from?, final to?] => (from, to),
            _ => (0, -1),
          };
          if (first < 1 || last > pageCount || first > last) {
            return null;
          }
          parts.add(span(first - 1, last));
        }
        return parts;
    }
  }

  PdfExport copyWith({
    PdfOutput? output,
    PdfSplitMode? splitMode,
    int? pagesPerPart,
    String? ranges,
    PdfCompressLevel? Function()? compression,
    PdfPaperSize? paper,
    PdfOrientation? orientation,
    PdfMargin? margin,
    ConvertFormat? imageFormat,
    PdfRenderDpi? dpi,
  }) => PdfExport(
    output: output ?? this.output,
    splitMode: splitMode ?? this.splitMode,
    pagesPerPart: pagesPerPart ?? this.pagesPerPart,
    ranges: ranges ?? this.ranges,
    compression: compression == null ? this.compression : compression(),
    paper: paper ?? this.paper,
    orientation: orientation ?? this.orientation,
    margin: margin ?? this.margin,
    imageFormat: imageFormat ?? this.imageFormat,
    dpi: dpi ?? this.dpi,
  );

  @override
  List<Object?> get props => [
    output,
    splitMode,
    pagesPerPart,
    ranges,
    compression,
    paper,
    orientation,
    margin,
    imageFormat,
    dpi,
  ];
}
