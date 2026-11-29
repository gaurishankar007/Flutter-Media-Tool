package com.gss.mediatool.export

import android.app.Activity
import android.content.Intent
import android.content.ContentResolver
import android.net.Uri
import android.provider.DocumentsContract
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.File
import java.io.IOException

/**
 * Save to Files on Android: SAF `ACTION_CREATE_DOCUMENT`, then a streamed copy
 * into the chosen document. Save to folder: `ACTION_OPEN_DOCUMENT_TREE`, then a
 * new document per file (the provider numbers taken names). The activity
 * forwards [onActivityResult].
 */
class FileExporter(private val activity: Activity) : FileExportHostApi {
    private var pending: CompletableDeferred<Uri?>? = null

    override suspend fun exportFile(path: String, suggestedName: String, mimeType: String): Boolean {
        val source = File(path)
        if (!source.isFile) {
            throw IOException("File not found: $path")
        }
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mimeType
            putExtra(Intent.EXTRA_TITLE, suggestedName)
        }
        val target = pick(intent, REQUEST_CODE) ?: return false

        withContext(Dispatchers.IO) { copy(activity.contentResolver, source, target) }
        return true
    }

    override suspend fun exportToFolder(files: List<FolderExportFile>): Boolean {
        files.firstOrNull { !File(it.path).isFile }?.let { throw IOException("File not found: ${it.path}") }
        val tree = pick(Intent(Intent.ACTION_OPEN_DOCUMENT_TREE), TREE_REQUEST_CODE) ?: return false

        withContext(Dispatchers.IO) {
            val resolver = activity.contentResolver
            val root = DocumentsContract.buildDocumentUriUsingTree(tree, DocumentsContract.getTreeDocumentId(tree))
            val folders = mutableMapOf<String, Uri>()
            for (file in files) {
                val parent = file.subfolder?.let { name ->
                    folders.getOrPut(name) { create(resolver, root, DocumentsContract.Document.MIME_TYPE_DIR, name) }
                } ?: root
                copy(resolver, File(file.path), create(resolver, parent, file.mimeType, file.name))
            }
        }
        return true
    }

    private suspend fun pick(intent: Intent, requestCode: Int): Uri? {
        // A second request while a picker is open cancels the first.
        pending?.complete(null)
        val result = CompletableDeferred<Uri?>().also { pending = it }
        activity.startActivityForResult(intent, requestCode)
        return result.await()
    }

    private fun create(resolver: ContentResolver, parent: Uri, mimeType: String, name: String): Uri =
        DocumentsContract.createDocument(resolver, parent, mimeType, name)
            ?: throw IOException("Couldn't create $name in the chosen folder")

    private fun copy(resolver: ContentResolver, source: File, target: Uri) {
        val output = resolver.openOutputStream(target, "w") ?: throw IOException("Couldn't open the chosen file")
        output.use { out -> source.inputStream().use { input -> input.copyTo(out) } }
    }

    /** Returns true when the result was an export picker's. */
    fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?): Boolean {
        if (requestCode != REQUEST_CODE && requestCode != TREE_REQUEST_CODE) {
            return false
        }
        val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
        pending?.complete(uri)
        pending = null
        return true
    }

    private companion object {
        const val REQUEST_CODE = 4107
        const val TREE_REQUEST_CODE = 4108
    }
}
