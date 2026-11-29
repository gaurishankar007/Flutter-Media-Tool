package com.gss.mediatool.engine

import android.os.Process
import java.io.File

/**
 * yt-dlp (Python) and ffmpeg run as child processes of the app, and yt-dlp
 * starts its own ffmpeg. When the app is closed, [stopAll] ends every one of
 * them, so no download, conversion or lookup keeps running without the app.
 */
object ChildProcesses {
    fun stopAll() {
        // Freeze the whole tree first so nothing starts a new child (yt-dlp → ffmpeg)
        // between finding it and killing it; then kill everything found.
        val found = mutableSetOf<Int>()
        repeat(2) {
            for (pid in descendants(Process.myPid())) {
                if (found.add(pid)) {
                    Process.sendSignal(pid, SIGSTOP)
                }
            }
        }
        found.forEach(Process::killProcess)
    }

    private fun descendants(root: Int): Set<Int> {
        val children = mutableMapOf<Int, MutableList<Int>>()
        File("/proc").listFiles()?.forEach { dir ->
            val pid = dir.name.toIntOrNull() ?: return@forEach
            // "pid (name) state ppid …": the name can hold spaces, so read after the last ')'.
            val stat = runCatching { File(dir, "stat").readText() }.getOrNull() ?: return@forEach
            val parent = stat.substringAfterLast(')').trim().split(' ').getOrNull(1)?.toIntOrNull() ?: return@forEach
            children.getOrPut(parent) { mutableListOf() }.add(pid)
        }
        val result = mutableSetOf<Int>()
        val queue = ArrayDeque(children[root].orEmpty())
        while (queue.isNotEmpty()) {
            val pid = queue.removeLast()
            if (result.add(pid)) {
                queue.addAll(children[pid].orEmpty())
            }
        }
        return result
    }

    private const val SIGSTOP = 19
}
