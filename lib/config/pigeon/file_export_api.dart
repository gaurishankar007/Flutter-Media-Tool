// Pigeon input: keeps classic field + constructor syntax (see CLAUDE.md).
// Regenerate: dart run pigeon --input lib/config/pigeon/file_export_api.dart
import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(
  PigeonOptions(
    dartOut: 'lib/core/clients/platform/file_export_api.g.dart',
    dartPackageName: 'media_tool',
    kotlinOut: 'android/app/src/main/kotlin/com/gss/mediatool/export/FileExportApi.g.kt',
    kotlinOptions: KotlinOptions(package: 'com.gss.mediatool.export'),
    swiftOut: 'ios/Runner/Export/FileExportApi.g.swift',
    swiftOptions: SwiftOptions(errorClassName: 'FileExportPigeonError'),
  ),
)
/// One file for [FileExportHostApi.exportToFolder]: copied as [name], inside
/// [subfolder] of the chosen folder when set (a grouped post).
class FolderExportFile {
  FolderExportFile({required this.path, required this.name, required this.mimeType, this.subfolder});

  String path;
  String name;
  String mimeType;
  String? subfolder;
}

/// Save to Files: the system's "save as" UI, then a streamed copy (the file
/// is never loaded into memory). See docs/core/core_services.md#platform-services.
@HostApi()
abstract class FileExportHostApi {
  /// Asks where to save [path] as [suggestedName] and copies it there.
  /// Returns true when saved, false when the user cancelled; throws on failure.
  @async
  bool exportFile(String path, String suggestedName, String mimeType);

  /// Save to folder: asks for a folder once and copies every file into it
  /// (taken names get a number). Returns true when saved, false when the
  /// user cancelled; throws on failure.
  @async
  bool exportToFolder(List<FolderExportFile> files);
}
