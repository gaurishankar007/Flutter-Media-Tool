import Flutter
import UIKit
import UniformTypeIdentifiers

/// Save to Files on iOS: `UIDocumentPickerViewController(forExporting:)`. The
/// file is offered under the suggested name through a hard link (or a copy on
/// another volume), so it's never loaded into memory. Save to folder: a folder
/// picker, then a copy of every file into it (taken names get a number).
final class FileExporter: NSObject, FileExportHostApi, UIDocumentPickerDelegate {
  private var pending: CheckedContinuation<[URL], Never>?

  func exportFile(path: String, suggestedName: String, mimeType: String) async throws -> Bool {
    let fileManager = FileManager.default
    guard fileManager.fileExists(atPath: path) else {
      throw FileExportPigeonError(code: "not_found", message: "File not found: \(path)", details: nil)
    }
    // The picker uses the file's own name, so stage it under the suggested one.
    let staging = fileManager.temporaryDirectory
      .appendingPathComponent("export-\(UUID().uuidString)", isDirectory: true)
    try fileManager.createDirectory(at: staging, withIntermediateDirectories: true)
    defer { try? fileManager.removeItem(at: staging) }
    let staged = staging.appendingPathComponent(Self.safeName(suggestedName, fallback: path))
    do {
      try fileManager.linkItem(atPath: path, toPath: staged.path)
    } catch {
      try fileManager.copyItem(atPath: path, toPath: staged.path)
    }
    return await !present { UIDocumentPickerViewController(forExporting: [staged], asCopy: true) }.isEmpty
  }

  func exportToFolder(files: [FolderExportFile]) async throws -> Bool {
    let fileManager = FileManager.default
    if let missing = files.first(where: { !fileManager.fileExists(atPath: $0.path) }) {
      throw FileExportPigeonError(code: "not_found", message: "File not found: \(missing.path)", details: nil)
    }
    guard let folder = await present({ UIDocumentPickerViewController(forOpeningContentTypes: [.folder]) }).first else {
      return false
    }
    let copies = files.map { (path: $0.path, name: $0.name, subfolder: $0.subfolder) }
    try await Task.detached(priority: .userInitiated) {
      let scoped = folder.startAccessingSecurityScopedResource()
      defer {
        if scoped {
          folder.stopAccessingSecurityScopedResource()
        }
      }
      var subfolders: [String: URL] = [:]
      for copy in copies {
        var parent = folder
        if let name = copy.subfolder {
          if let made = subfolders[name] {
            parent = made
          } else {
            let made = Self.freeURL(in: folder, name: Self.safeName(name, fallback: "Post"))
            try FileManager.default.createDirectory(at: made, withIntermediateDirectories: false)
            subfolders[name] = made
            parent = made
          }
        }
        let target = Self.freeURL(in: parent, name: Self.safeName(copy.name, fallback: copy.path))
        try FileManager.default.copyItem(atPath: copy.path, toPath: target.path)
      }
    }.value
    return true
  }

  @MainActor
  private func present(_ makePicker: () -> UIDocumentPickerViewController) async -> [URL] {
    // A second request while a picker is open cancels the first.
    pending?.resume(returning: [])
    pending = nil
    guard let presenter = Self.topViewController() else {
      return []
    }
    let picker = makePicker()
    return await withCheckedContinuation { continuation in
      pending = continuation
      picker.delegate = self
      presenter.present(picker, animated: true)
    }
  }

  func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
    finish(urls)
  }

  func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
    finish([])
  }

  private func finish(_ urls: [URL]) {
    pending?.resume(returning: urls)
    pending = nil
  }

  /// `name`, or `name (2)`, `name (3)`… when it's taken in `folder`.
  private static func freeURL(in folder: URL, name: String) -> URL {
    let fileManager = FileManager.default
    var url = folder.appendingPathComponent(name)
    let stem = (name as NSString).deletingPathExtension
    let ext = (name as NSString).pathExtension
    var number = 2
    while fileManager.fileExists(atPath: url.path) {
      url = folder.appendingPathComponent(ext.isEmpty ? "\(stem) (\(number))" : "\(stem) (\(number)).\(ext)")
      number += 1
    }
    return url
  }

  private static func safeName(_ name: String, fallback path: String) -> String {
    let cleaned = name.replacingOccurrences(of: "/", with: "_").trimmingCharacters(in: .whitespacesAndNewlines)
    return cleaned.isEmpty ? (path as NSString).lastPathComponent : cleaned
  }

  @MainActor
  private static func topViewController() -> UIViewController? {
    let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
    let window = scenes.flatMap(\.windows).first(where: \.isKeyWindow) ?? scenes.first?.windows.first
    var top = window?.rootViewController
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }
}
