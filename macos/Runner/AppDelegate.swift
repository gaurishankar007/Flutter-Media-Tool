import Cocoa
import FlutterMacOS

@main
class AppDelegate: FlutterAppDelegate {
  override func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    return true
  }

  override func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
    return true
  }
}

/// yt-dlp and ffmpeg run as child processes (and start their own), which
/// macOS doesn't stop when the app quits. Quitting the app stops all of them,
/// so no download, conversion or lookup keeps running without it.
enum ChildProcesses {
  static func stopAll() {
    // Freeze the whole tree first so nothing starts a new child (yt-dlp → ffmpeg)
    // between finding it and killing it; then kill everything found.
    var found = Set<pid_t>()
    for _ in 0..<2 {
      let tree = descendants(of: getpid())
      tree.subtracting(found).forEach { kill($0, SIGSTOP) }
      found.formUnion(tree)
    }
    found.forEach { kill($0, SIGKILL) }
  }

  private static func descendants(of root: pid_t) -> Set<pid_t> {
    var mib: [Int32] = [CTL_KERN, KERN_PROC, KERN_PROC_ALL, 0]
    var size = 0
    guard sysctl(&mib, 4, nil, &size, nil, 0) == 0 else {
      return []
    }
    // Room for processes started since the size was read.
    var processes = [kinfo_proc](repeating: kinfo_proc(), count: size / MemoryLayout<kinfo_proc>.stride + 16)
    size = processes.count * MemoryLayout<kinfo_proc>.stride
    guard sysctl(&mib, 4, &processes, &size, nil, 0) == 0 else {
      return []
    }
    let count = size / MemoryLayout<kinfo_proc>.stride
    var children = [pid_t: [pid_t]]()
    for process in processes.prefix(count) {
      children[process.kp_eproc.e_ppid, default: []].append(process.kp_proc.p_pid)
    }
    var result = Set<pid_t>()
    var queue = children[root] ?? []
    while let pid = queue.popLast() {
      if result.insert(pid).inserted {
        queue.append(contentsOf: children[pid] ?? [])
      }
    }
    return result
  }
}
