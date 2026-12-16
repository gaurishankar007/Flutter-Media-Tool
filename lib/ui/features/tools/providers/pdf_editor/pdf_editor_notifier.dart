import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:media_tool/core/data/states/data_state.dart';
import 'package:media_tool/core/types/types.dart';
import 'package:media_tool/domain/models/library_item.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/domain/models/pdf_edit.dart';
import 'package:media_tool/domain/models/pick_source.dart';
import 'package:media_tool/domain/models/tool_request.dart';
import 'package:media_tool/domain/repositories/library_repository.dart';
import 'package:media_tool/domain/repositories/tool_repository.dart';
import 'package:media_tool/ui/core/providers/base/base_notifier.dart';
import 'package:uuid/uuid.dart';

part 'pdf_editor_state.dart';

/// The PDF editor's pages (from any PDFs and images), selection, undo and
/// save options. Keep-alive, so an edit survives leaving the screen.
/// See docs/features/tools.md.
class PdfEditorNotifier extends BaseNotifier<PdfEditorState> {
  static const _maxUndo = 50;

  late final ToolRepository _repository;

  /// Every file added to this edit; kept until it's cleared, as undo may bring
  /// its pages back.
  final Map<String, LocalMediaInfo> _added = {};

  /// Page pictures being drawn, by PDF path.
  final Map<String, StreamSubscription<DataState<String>>> _drawing = {};

  /// Ids in the Library's latest emission; `null` until the first one.
  Set<String>? _libraryIds;

  @override
  PdfEditorState build() {
    _repository = GetIt.I<ToolRepository>();
    final libraryItems = GetIt.I<LibraryRepository>().watchItems().listen(_onLibraryItems);
    ref.onDispose(() {
      libraryItems.cancel();
      _stopDrawing();
    });
    return const PdfEditorState();
  }

  Future<void> pick(PickSource from) =>
      runFlow('pdfEditor.pick', () => _add(() => _repository.pick(.pages, from: from, multiple: true)));

  Future<void> addFromLibrary(List<String> ids) =>
      runFlow('pdfEditor.addFromLibrary', () => _add(() => _repository.fromLibrary(ids)));

  /// Opens a [locked] PDF; its pages join the others without the password.
  Future<void> unlock(LocalMediaInfo locked, String password) => runFlow('pdfEditor.unlock', () async {
    if (state.isReading) {
      return;
    }
    state = state.copyWith(status: .loading);
    final result = await _repository.unlockPdf(locked, password);
    if (!ref.mounted) {
      return;
    }
    if (result case SuccessState(:final data?)) {
      state = state.copyWith(status: .loaded, locked: _without(locked));
      _addSources([data]);
    } else {
      state = state.copyWith(status: .loaded, message: trackFailure(result));
    }
  });

  void removeLocked(LocalMediaInfo locked) => runFlow('pdfEditor.removeLocked', () {
    state = state.copyWith(locked: _without(locked));
    _repository.discard([locked]);
  });

  void toggle(String id) => runFlow('pdfEditor.toggle', () {
    final selected = {...state.selected};
    if (!selected.remove(id)) {
      selected.add(id);
    }
    state = state.copyWith(selected: selected);
  });

  /// Selects every page, or none when all are selected.
  void toggleAll() => runFlow('pdfEditor.toggleAll', () {
    final all = {for (final page in state.pages) page.id};
    state = state.copyWith(selected: state.selected.length == all.length ? const {} : all);
  });

  void rotateSelected(int quarterTurns) => runFlow('pdfEditor.rotateSelected', () {
    _apply([
      for (final page in state.pages)
        if (state.selected.contains(page.id)) page.turned(quarterTurns) else page,
    ]);
  });

  void deleteSelected() => runFlow('pdfEditor.deleteSelected', () {
    _apply([
      for (final page in state.pages)
        if (!state.selected.contains(page.id)) page,
    ]);
  });

  /// Moves the selected pages one place back ([by] -1) or forward (1).
  void moveSelected(int by) => runFlow('pdfEditor.moveSelected', () {
    final pages = by < 0 ? [...state.pages] : [...state.pages.reversed];
    // Walking in the direction of the move, each page swaps with the one
    // ahead unless that's selected too (it's stuck at the edge).
    for (var index = 1; index < pages.length; index++) {
      if (state.selected.contains(pages[index].id) && !state.selected.contains(pages[index - 1].id)) {
        pages.insert(index - 1, pages.removeAt(index));
      }
    }
    _apply(by < 0 ? pages : [...pages.reversed]);
  });

  /// Drops page [id] (with the whole selection when it's in it) on page
  /// [target]: after it when dragged forward, before it when dragged back.
  void drop(String id, {required String target}) => runFlow('pdfEditor.drop', () {
    final moving = state.selected.contains(id) ? state.selected : {id};
    if (moving.contains(target)) {
      return;
    }
    int indexOf(List<PdfEditPage> pages, String id) => pages.indexWhere((page) => page.id == id);
    final forward = indexOf(state.pages, id) < indexOf(state.pages, target);
    final moved = [...state.pages.where((page) => moving.contains(page.id))];
    final rest = [...state.pages.where((page) => !moving.contains(page.id))];
    _apply(rest..insertAll(indexOf(rest, target) + (forward ? 1 : 0), moved));
  });

  void changeExport(PdfExport Function(PdfExport export) edit) =>
      runFlow('pdfEditor.changeExport', () => state = state.copyWith(export: edit(state.export)));

  void undo() => runFlow('pdfEditor.undo', () {
    if (state.undo.lastOrNull case final previous?) {
      _show(previous, undo: [...state.undo]..removeLast(), redo: [...state.redo, state.pages]);
    }
  });

  void redo() => runFlow('pdfEditor.redo', () {
    if (state.redo.lastOrNull case final next?) {
      _show(next, undo: [...state.undo, state.pages], redo: [...state.redo]..removeLast());
    }
  });

  /// Forgets the edit and deletes the added files' working copies.
  Future<void> clear() => runFlow('pdfEditor.clear', () async {
    final added = [..._added.values, ...state.locked];
    _added.clear();
    _stopDrawing();
    state = const PdfEditorState();
    await _repository.discard(added);
  });

  Future<void> _add(FutureList<LocalMediaInfo> Function() read) async {
    if (state.isReading) {
      return;
    }
    state = state.copyWith(status: .loading);
    final result = await read();
    if (!ref.mounted) {
      return;
    }
    if (result case SuccessState(:final data?)) {
      state = state.copyWith(
        status: .loaded,
        locked: [
          ...state.locked,
          for (final source in data)
            if (source.encrypted && !state.locked.contains(source)) source,
        ],
      );
      _addSources([...data.where((source) => !source.encrypted)]);
    } else {
      state = state.copyWith(status: .loaded, message: trackFailure(result));
    }
  }

  void _addSources(List<LocalMediaInfo> sources) {
    if (sources.isEmpty) {
      return;
    }
    for (final source in sources) {
      _added[source.path] = source;
    }
    _apply([
      ...state.pages,
      for (final source in sources)
        for (var index = 0; index < (source.kind == .photo ? 1 : source.pageCount ?? 0); index++)
          PdfEditPage(id: const Uuid().v4(), source: source, index: index),
    ]);
    for (final source in sources) {
      if (source.kind != .photo) {
        _draw(source);
      }
    }
  }

  void _draw(LocalMediaInfo pdf) {
    if (_drawing.containsKey(pdf.path)) {
      return;
    }
    _drawing[pdf.path] = _repository.pageThumbnails(pdf).listen((result) {
      // A page that can't be drawn keeps its icon; nothing to tell the user.
      if (result case SuccessState(:final data?) when ref.mounted) {
        final drawn = state.thumbnails[pdf.path] ?? const [];
        state = state.copyWith(
          thumbnails: {
            ...state.thumbnails,
            pdf.path: [...drawn, data],
          },
        );
      }
    });
  }

  void _stopDrawing() {
    for (final subscription in _drawing.values) {
      subscription.cancel();
    }
    _drawing.clear();
  }

  List<LocalMediaInfo> _without(LocalMediaInfo locked) => [...state.locked.where((other) => other != locked)];

  void _apply(List<PdfEditPage> pages) {
    if (listEquals(pages, state.pages)) {
      return;
    }
    // The first pages are the starting point: undo never empties the editor.
    final isFirst = state.pages.isEmpty && state.undo.isEmpty;
    final undo = isFirst ? state.undo : [...state.undo, state.pages];
    _show(pages, undo: undo.length > _maxUndo ? undo.sublist(undo.length - _maxUndo) : undo, redo: const []);
  }

  void _show(List<PdfEditPage> pages, {required List<List<PdfEditPage>> undo, required List<List<PdfEditPage>> redo}) {
    final ids = {for (final page in pages) page.id};
    state = state.copyWith(pages: pages, selected: state.selected.intersection(ids), undo: undo, redo: redo);
  }

  /// Pages whose Library item is deleted leave the edit and its history, so a
  /// save never reads a file that's gone.
  void _onLibraryItems(DataState<List<LibraryItem>> result) => runFlow('pdfEditor.syncLibrary', () {
    if (result case SuccessState(:final data?)) {
      final previous = _libraryIds;
      final current = {for (final item in data) item.id};
      _libraryIds = current;
      if (previous == null || !ref.mounted) {
        return;
      }
      bool removed(LocalMediaInfo source) =>
          source.libraryItemId != null &&
          previous.contains(source.libraryItemId) &&
          !current.contains(source.libraryItemId);
      if (!_added.values.any(removed) && !state.locked.any(removed)) {
        return;
      }
      _added.removeWhere((_, source) => removed(source));
      state = state.copyWith(locked: [...state.locked.where((source) => !removed(source))]);
      _show([...state.pages.where((page) => !removed(page.source))], undo: const [], redo: const []);
    }
  });
}

final pdfEditorProvider = NotifierProvider(PdfEditorNotifier.new);
