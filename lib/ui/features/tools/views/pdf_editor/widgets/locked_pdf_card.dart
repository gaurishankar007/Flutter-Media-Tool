import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_tool/core/messages/app_messages.dart';
import 'package:media_tool/domain/models/local_media_info.dart';
import 'package:media_tool/ui/core/themes/app_spacing.dart';
import 'package:media_tool/ui/core/ui/base/buttons/tonal_button.dart';
import 'package:media_tool/ui/core/ui/base/form/app_text_field.dart';
import 'package:media_tool/ui/features/tools/providers/pdf_editor/pdf_editor_notifier.dart';
import 'package:media_tool/ui/features/tools/views/tool/widgets/source_row.dart';

/// An added PDF that needs its password before its pages can be shown. What's
/// saved from it has no password.
class const LockedPdfCard({super.key, required final LocalMediaInfo pdf}) extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(pdfEditorProvider.notifier);
    final reading = ref.watch(pdfEditorProvider.select((state) => state.isReading));
    final password = useState('');
    return Padding(
      padding: const .only(top: AppSpacing.md),
      child: Column(
        crossAxisAlignment: .stretch,
        spacing: AppSpacing.sm,
        children: [
          SourceRow(source: pdf, onRemove: reading ? null : () => notifier.removeLocked(pdf)),
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: AppTextField(
                  hint: ToolsMessages.passwordHint,
                  icon: Symbols.key_rounded,
                  obscure: true,
                  onChanged: (text) => password.value = text,
                ),
              ),
              TonalButton(
                label: ToolsMessages.unlock,
                icon: Symbols.lock_open_rounded,
                onPressed: reading || password.value.isEmpty ? null : () => notifier.unlock(pdf, password.value),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
