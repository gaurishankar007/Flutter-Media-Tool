/// One file for `FileExportService.exportToFolder`: copied as `name`, inside
/// `subfolder` of the chosen folder when set (a grouped post).
typedef FolderExportFile = ({String path, String name, String mimeType, String? subfolder});

/// Save to Files: the system's "save as" UI plus a streamed copy. Save to
/// folder: the system's folder picker, then a copy of every file into it.
/// Methods throw; repositories call them inside `ErrorHandler.execute`.
/// See docs/core/core_services.md#platform-services.
abstract interface class FileExportService {
  /// Asks where to save [path] as [name] and copies it there. Returns true
  /// when saved, false when the user cancelled.
  Future<bool> export(String path, {required String name, required String mimeType});

  /// Asks for a folder once and copies every file into it; a taken name gets
  /// a number. Returns true when saved, false when the user cancelled.
  Future<bool> exportToFolder(List<FolderExportFile> files);
}
