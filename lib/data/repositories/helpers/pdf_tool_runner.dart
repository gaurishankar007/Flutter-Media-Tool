import 'dart:async';

import 'package:injectable/injectable.dart';
import 'package:media_tool/core/errors/error_handler.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/core/services/file_service.dart';
import 'package:media_tool/data/repositories/helpers/local_media_reader.dart';
import 'package:media_tool/data/repositories/helpers/tool_runner_steps.dart';
import 'package:media_tool/data/services/platform/image_convert_service.dart';
import 'package:media_tool/data/services/platform/image_service.dart';
import 'package:media_tool/data/services/platform/pdf_service.dart';
import 'package:media_tool/domain/models/job_progress.dart';
import 'package:media_tool/domain/models/pdf_layout.dart';
import 'package:media_tool/domain/models/tool_event.dart';
import 'package:media_tool/domain/models/tool_output.dart';
import 'package:media_tool/domain/models/tool_request.dart';
import 'package:path/path.dart' as p;

/// Runs the PDF editor's saves with PDFium and the `pdf` package (no ffmpeg, so no
/// slot to wait for). Each step checks the cancel flag.
/// See docs/features/tools.md#pdf-tools.
@lazySingleton
final class PdfToolRunner({
  required final PdfService _pdf,
  required final ImageService _images,
  required final ImageConvertService _decoder,
  required final LocalMediaReader _reader,
  required final FileService _files,
  required final ErrorHandler _errorHandler,
}) with ToolRunnerSteps {
  @override
  ErrorHandler get errorHandler => _errorHandler;

  Stream<ToolEvent> run(String jobId, EditPdfRequest request, String workDir) {
    final events = StreamController<ToolEvent>()..add(const ToolProgressed(JobProgress(stage: .processing)));
    Future<void> work() async {
      try {
        events.add(ToolFinished(await _edit(_PdfJob(jobId, workDir, events.add), request)));
      } on _Stopped catch (stopped) {
        events.add(stopped.event);
      } finally {
        finish(jobId);
        await events.close();
      }
    }

    unawaited(work());
    return events.stream;
  }

  /// Lays the pages out as one PDF, makes it smaller when asked, then saves
  /// it whole, in parts or as images.
  Future<List<ToolOutput>> _edit(_PdfJob job, EditPdfRequest request) async {
    final export = request.export;
    final untouched = request.untouchedPdf;
    if (untouched != null && export.output == .single && export.compression == null) {
      final output = job.path('output.pdf');
      await _step(job, 'tools.editPdf.copy', () => _pdf.unlock(untouched.path, output));
      return [await _document(output, job.workDir)];
    }
    final hasMore = export.output != .single || export.compression != null;
    var document = untouched?.path ?? await _compose(job, request, to: hasMore ? 0.3 : 1);
    if (export.output == .images) {
      return await _toImages(job, document, request, from: untouched == null ? 0.3 : 0);
    }
    if (export.compression case final level?) {
      final small = await _shrink(job, document, level, request.pages.length, to: export.output == .parts ? 0.8 : 1);
      if (small == null && document == untouched?.path) {
        // Saving moves the result into the Library; the source must stay.
        final copy = job.path('output.pdf');
        await _step(job, 'tools.editPdf.copy', () => _pdf.unlock(document, copy));
        document = copy;
      } else {
        document = small ?? document;
      }
    }
    if (export.output == .single) {
      return [await _document(document, job.workDir)];
    }
    final parts = export.partsOf(request.pages.length) ?? const [];
    final outputs = <ToolOutput>[];
    for (final (index, part) in parts.indexed) {
      final output = job.path('part-${_number(index)}.pdf');
      await _step(
        job,
        'tools.editPdf.part',
        () => _pdf.assemble([for (final page in part) (path: document, index: page, quarterTurns: 0)], output),
      );
      outputs.add(await _document(output, job.workDir));
      job.report(0.8 + 0.2 * (index + 1) / parts.length);
    }
    return outputs;
  }

  /// Every page in one new PDF. Pictures become pages first; alone, they are
  /// the PDF.
  Future<String> _compose(_PdfJob job, EditPdfRequest request, {required double to}) async {
    final export = request.export;
    final pictures = [
      for (final page in request.pages)
        if (page.isImage) page,
    ];
    final picturesPdf = job.path('pictures.pdf');
    if (pictures.isNotEmpty) {
      final jpegs = <PdfPicture>[];
      for (final (index, page) in pictures.indexed) {
        // JPGs at full size with the rotation applied: the `pdf` package embeds them as they are.
        final jpg = job.path('picture-${_number(index)}.jpg');
        await _step(job, 'tools.editPdf.picture', () async {
          await _images.toJpg(page.source.path, jpg);
          final size = await _decoder.sizeOf(jpg);
          jpegs.add((path: jpg, width: size?.width ?? 1, height: size?.height ?? 1, quarterTurns: page.quarterTurns));
        }, fallback: ToolsMessages.imageUnreadable(page.source.title));
        job.report(to * (index + 1) / (pictures.length + 1));
      }
      await _step(
        job,
        'tools.editPdf.pictures',
        () => _pdf.imagesToPdf(
          jpegs,
          picturesPdf,
          paper: export.paper,
          orientation: export.orientation,
          margin: export.margin,
        ),
      );
      if (pictures.length == request.pages.length) {
        return picturesPdf;
      }
    }
    final output = job.path('pages.pdf');
    var picture = 0;
    await _step(
      job,
      'tools.editPdf.assemble',
      () => _pdf.assemble([
        for (final page in request.pages)
          if (page.isImage)
            (path: picturesPdf, index: picture++, quarterTurns: 0)
          else
            (path: page.source.path, index: page.index, quarterTurns: page.quarterTurns),
      ], output),
    );
    job.report(to);
    return output;
  }

  /// [document] with every page redrawn as a JPEG: much smaller for scans,
  /// but its text can no longer be selected. Null when that isn't smaller (text
  /// PDFs): the pages are better left alone.
  Future<String?> _shrink(
    _PdfJob job,
    String document,
    PdfCompressLevel level,
    int pageCount, {
    required double to,
  }) async {
    var sizes = const <({double width, double height})>[];
    await _step(job, 'tools.editPdf.sizes', () async => sizes = await _pdf.pageSizes(document));
    final pages = <PdfJpegPage>[];
    await _eachPage(job, document, level.dpi, (index, png) async {
      final jpg = job.path('small-${_number(index)}.jpg');
      await _images.toJpg(png, jpg, quality: level.quality);
      await _files.delete(png);
      pages.add((path: jpg, width: sizes[index].width, height: sizes[index].height));
      job.report(0.3 + (to - 0.3) * (index + 1) / (pageCount + 1));
    });
    final output = job.path('small.pdf');
    var smaller = false;
    await _step(job, 'tools.editPdf.shrink', () async {
      await _pdf.jpegPagesToPdf(pages, output);
      smaller = await _files.sizeOf(output) < await _files.sizeOf(document);
    });
    return smaller ? output : null;
  }

  Future<List<ToolOutput>> _toImages(
    _PdfJob job,
    String document,
    EditPdfRequest request, {
    required double from,
  }) async {
    final outputs = <ToolOutput>[];
    await _eachPage(job, document, request.export.dpi.dpi, (index, png) async {
      final image = request.export.imageFormat == .png ? png : job.path('page-${_number(index)}.jpg');
      if (image != png) {
        await _images.toJpg(png, image, quality: 90);
        await _files.delete(png);
      }
      final thumbnail = job.path('thumb-${_number(index)}.jpg');
      await _images.thumbnail(image, thumbnail);
      outputs.add(ToolOutput(path: image, kind: .photo, thumbnailPath: thumbnail));
      job.report(from + (1 - from) * (index + 1) / request.pages.length);
    });
    return outputs;
  }

  /// Draws [document]'s pages as PNGs and hands each to [use].
  Future<void> _eachPage(
    _PdfJob job,
    String document,
    int dpi,
    Future<void> Function(int index, String png) use,
  ) async {
    final rendered = _errorHandler.executeStream(
      _pdf.renderPages(document, job.path('rendered'), dpi: dpi),
      action: 'tools.editPdf.render',
    );
    var index = 0;
    await for (final result in rendered) {
      final png = result.data;
      if (png == null) {
        throw _Stopped(ToolFailed(result.message ?? ToolsMessages.pdfFailed));
      }
      await _step(job, 'tools.editPdf.page', () => use(index, png));
      index++;
    }
  }

  /// One cancellable step; a failure ends the job with its message.
  Future<void> _step(
    _PdfJob job,
    String action,
    Future<void> Function() step, {
    String fallback = ToolsMessages.pdfFailed,
  }) async {
    if (isCancelled(job.id)) {
      throw const _Stopped(ToolCancelled());
    }
    final failed = await attempt(action, step, fallback: fallback);
    if (failed != null) {
      throw _Stopped(ToolFailed(failed));
    }
  }

  static String _number(int index) => (index + 1).toString().padLeft(3, '0');

  /// A PDF output with a thumbnail of its first page.
  Future<ToolOutput> _document(String path, String workDir) async {
    final thumbnail = await _reader.pdfThumbnail(
      path,
      p.join(workDir, '${p.basenameWithoutExtension(path)}-thumb.jpg'),
    );
    return ToolOutput(path: path, kind: .document, thumbnailPath: thumbnail);
  }
}

/// A running job: where it works and how it reports progress (0–1).
final class _PdfJob(final String id, final String workDir, final void Function(ToolEvent event) _add) {
  String path(String name) => p.join(workDir, name);

  void report(double fraction) => _add(ToolRunnerSteps.progress(fraction));
}

/// Ends a job early with [event] (failed or cancelled).
final class const _Stopped(final ToolEvent event) implements Exception;
