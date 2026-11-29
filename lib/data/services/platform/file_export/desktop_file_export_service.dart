import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:media_tool/config/injector/platform_env.dart';
import 'package:media_tool/data/services/platform/file_export/file_export_service.dart';
import 'package:path/path.dart' as p;

/// The system save dialog (through file_picker: `NSSavePanel` on macOS, the
/// common file dialog on Windows, the portal / zenity / kdialog on Linux),
/// then a streamed copy to the chosen path. Save to folder uses the system
/// folder dialog the same way.
@LazySingleton(as: FileExportService, env: PlatformEnv.desktop)
final class DesktopFileExportService implements FileExportService {
  @override
  Future<bool> export(String path, {required String name, required String mimeType}) async {
    // file_picker only writes the (empty) bytes after the dialog, so the real
    // file is copied over it without loading it into memory.
    final target = await FilePicker.saveFile(fileName: name, bytes: Uint8List(0), mimeType: mimeType);
    if (target == null) {
      return false;
    }
    await File(path).copy(target.toFilePath());
    return true;
  }

  @override
  Future<bool> exportToFolder(List<FolderExportFile> files) async {
    final picked = await FilePicker.pickDirectory();
    if (picked == null) {
      return false;
    }
    final folder = picked.toFilePath();
    final subfolders = <String, String>{};
    for (final file in files) {
      var parent = folder;
      if (file.subfolder case final name?) {
        parent = subfolders[name] ??= (await Directory(_free(folder, name)).create()).path;
      }
      await File(file.path).copy(_free(parent, file.name));
    }
    return true;
  }

  /// `name`, or `name (2)`, `name (3)`… when it's taken in [folder].
  static String _free(String folder, String name) {
    final stem = p.basenameWithoutExtension(name);
    final extension = p.extension(name);
    var path = p.join(folder, name);
    for (var number = 2; FileSystemEntity.typeSync(path) != .notFound; number++) {
      path = p.join(folder, '$stem ($number)$extension');
    }
    return path;
  }
}
