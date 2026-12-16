import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/locked_pdf_card.dart';
import 'package:media_tool/ui/features/tools/views/pdf_editor/widgets/pdf_page_tile.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/option_note.dart';

/// PDFs waiting for a password, then every page. Tap selects; press and hold
/// drags a page (or the selection) onto another, scrolling near the edges.
class const PdfPageGrid({super.key}) extends HookConsumerWidget {
  static const _maxTileWidth = 168.0;
  static const _tileShape = 0.66;
  static const _holdTime = Duration(milliseconds: 250);

  /// How close to the edge a dragged page starts scrolling the grid.
  static const _edge = 48.0;
  static const _scrollSpeed = 30.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (pages, selected, locked) = ref.watch(
      pdfEditorProvider.select((state) => (state.pages, state.selected, state.locked)),
    );
    final notifier = ref.read(pdfEditorProvider.notifier);
    final scroller = useRef<EdgeDraggingAutoScroller?>(null);
    final manyFiles = pages.any((page) => page.source.path != pages.first.source.path);

    void stopScrolling(PointerEvent _) {
      scroller.value?.stopAutoScroll();
      scroller.value = null;
    }

    // The dragged tile may be scrolled away and disposed, so the grid itself
    // watches for the finger to lift.
    return Listener(
      onPointerUp: stopScrolling,
      onPointerCancel: stopScrolling,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const .symmetric(horizontal: AppSpacing.lg),
            sliver: SliverList.list(
              children: [
                for (final pdf in locked) LockedPdfCard(key: ValueKey(pdf.path), pdf: pdf),
                if (pages.isNotEmpty)
                  const OptionNote(text: ToolsMessages.pagesHint)
                else if (locked.isEmpty)
                  const OptionNote(text: ToolsMessages.noPages, warning: true),
              ],
            ),
          ),
          SliverPadding(
            padding: const .all(AppSpacing.lg),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: _maxTileWidth,
                mainAxisSpacing: AppSpacing.md,
                crossAxisSpacing: AppSpacing.md,
                childAspectRatio: _tileShape,
              ),
              itemCount: pages.length,
              itemBuilder: (context, index) {
                final page = pages[index];
                return DragTarget<String>(
                  key: ValueKey(page.id),
                  onWillAcceptWithDetails: (details) => details.data != page.id,
                  onAcceptWithDetails: (details) => notifier.drop(details.data, target: page.id),
                  builder: (context, candidates, _) {
                    final tile = PdfPageTile(
                      page: page,
                      number: index + 1,
                      selected: selected.contains(page.id),
                      highlighted: candidates.isNotEmpty,
                      caption: manyFiles ? page.source.title : null,
                      onTap: () => notifier.toggle(page.id),
                    );
                    return LayoutBuilder(
                      builder: (context, constraints) => LongPressDraggable<String>(
                        data: page.id,
                        delay: _holdTime,
                        onDragUpdate: (details) {
                          (scroller.value ??= EdgeDraggingAutoScroller(
                            Scrollable.of(context),
                            velocityScalar: _scrollSpeed,
                          )).startAutoScrollIfNecessary(Rect.fromCircle(center: details.globalPosition, radius: _edge));
                        },
                        feedback: SizedBox.fromSize(
                          size: constraints.biggest,
                          child: Opacity(opacity: 0.85, child: tile),
                        ),
                        childWhenDragging: Opacity(opacity: 0.3, child: tile),
                        child: tile,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
