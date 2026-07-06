package com.example.smb_video_player.smb

import com.hierynomus.msfscc.fileinformation.FileIdBothDirectoryInformation

class SmbBrowserService(private val clientManager: SmbClientManager) {
    fun testConnection(config: SmbConnectionConfig): Map<String, Any?> {
        return runCatching {
            clientManager.withSession(config) { session -> session.isGuest || session.isAnonymous || !session.isSigningRequired }
            mapOf("ok" to true, "status" to "ok", "message" to "连接成功")
        }.getOrElse { error ->
            mapOf("ok" to false, "status" to classify(error), "message" to (error.message ?: error.toString()))
        }
    }

    fun listShares(config: SmbConnectionConfig): List<Map<String, Any?>> {
        clientManager.withSession(config) { session ->
            session.isGuest || session.isAnonymous || !session.isSigningRequired
        }
        return emptyList()
    }

    fun listDirectory(
        config: SmbConnectionConfig,
        shareName: String,
        folderPath: String,
    ): List<Map<String, Any?>> {
        return clientManager.withShare(config, shareName) { share ->
            share.list(folderPath.trimSmbPath()).mapNotNull { info ->
                if (info.fileName == "." || info.fileName == "..") return@mapNotNull null
                val path = joinPath(folderPath, info.fileName)
                mapOf(
                    "name" to info.fileName,
                    "path" to path,
                    "isDirectory" to isDirectory(share, path),
                    "size" to info.endOfFile,
                    "modifiedAt" to runCatching { info.lastWriteTime.toEpochMillis() }.getOrNull(),
                )
            }
        }
    }

    private fun isDirectory(share: com.hierynomus.smbj.share.DiskShare, path: String): Boolean {
        return runCatching { share.folderExists(path.trimSmbPath()) }.getOrDefault(false)
    }

    private fun classify(error: Throwable): String {
        val message = error.message.orEmpty().lowercase()
        return when {
            "auth" in message || "logon" in message || "denied" in message -> "auth_failed"
            "timeout" in message || "timed out" in message -> "timeout"
            "not found" in message || "no such" in message -> "not_found"
            "disconnect" in message || "closed" in message -> "disconnected"
            else -> "unknown"
        }
    }
}

fun joinPath(folder: String, name: String): String {
    val base = folder.replace('\\', '/').trimEnd('/')
    return if (base.isBlank() || base == "/") "/$name" else "$base/$name"
}

fun FileIdBothDirectoryInformation.isVideo(): Boolean {
    val lower = fileName.lowercase()
    return listOf(".mp4", ".mkv", ".avi", ".mov", ".m4v", ".ts", ".webm", ".flv", ".wmv")
        .any { lower.endsWith(it) }
}
