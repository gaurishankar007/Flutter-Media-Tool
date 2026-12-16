part of 'pdf_editor_notifier.dart';

final class const PdfEditorState({
  final List<PdfEditPage> pages = const [],

  /// Ids of the selected pages.
  final Set<String> selected = const {},

  /// Earlier and undone page lists, latest last.
  final List<List<PdfEditPage>> undo = const [],
  final List<List<PdfEditPage>> redo = const [],

  /// Added PDFs that wait for their password.
  final List<LocalMediaInfo> locked = const [],

  /// Page pictures by PDF path, as far as they're drawn.
  final Map<String, List<String>> thumbnails = const {},
  final PdfExport export = const PdfExport(),
  super.status,
  super.message,
}) extends BaseState {
  bool get isReading => status == .loading;

  /// Nothing to show yet, not even something to undo.
  bool get isEmpty => pages.isEmpty && locked.isEmpty && undo.isEmpty;

  bool get hasPictures => pages.any((page) => page.isImage);

  /// How many files saving makes; null when the typed ranges can't be read.
  int? get fileCount => switch (export.output) {
    .single => 1,
    .parts => export.partsOf(pages.length)?.length,
    .images => pages.length,
  };

  /// What Save runs; null until there are pages and the options make sense.
  EditPdfRequest? get request =>
      pages.isEmpty || (fileCount ?? 0) == 0 ? null : EditPdfRequest(pages: pages, export: export);

  String? thumbnailOf(PdfEditPage page) =>
      page.isImage ? page.source.thumbnailPath : thumbnails[page.source.path]?.elementAtOrNull(page.index);

  PdfEditorState copyWith({
    List<PdfEditPage>? pages,
    Set<String>? selected,
    List<List<PdfEditPage>>? undo,
    List<List<PdfEditPage>>? redo,
    List<LocalMediaInfo>? locked,
    Map<String, List<String>>? thumbnails,
    PdfExport? export,
    StateStatus? status,
    StateMessage? message,
  }) => PdfEditorState(
    pages: pages ?? this.pages,
    selected: selected ?? this.selected,
    undo: undo ?? this.undo,
    redo: redo ?? this.redo,
    locked: locked ?? this.locked,
    thumbnails: thumbnails ?? this.thumbnails,
    export: export ?? this.export,
    status: status ?? this.status,
    message: message,
  );

  @override
  List<Object?> get props => [pages, selected, undo, redo, locked, thumbnails, export, ...super.props];
}
