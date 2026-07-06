package com.example.smb_video_player.smb

class SmbScannerService(private val browserService: SmbBrowserService) {
    fun scanVideos(
        config: SmbConnectionConfig,
        shareName: String,
        rootPath: String,
        recursive: Boolean,
    ): Map<String, Any?> {
        val startedAt = System.currentTimeMillis()
        val videos = mutableListOf<Map<String, Any?>>()
        var foldersScanned = 0
        var filesScanned = 0

        fun visit(path: String) {
            foldersScanned += 1
            val entries = browserService.listDirectory(config, shareName, path)
            for (entry in entries) {
                if (entry["isDirectory"] == true) {
                    if (recursive) visit(entry["path"].toString())
                    continue
                }
                filesScanned += 1
                val name = entry["name"].toString().lowercase()
                if (VIDEO_EXTENSIONS.any { name.endsWith(it) }) {
                    videos += entry
                }
            }
        }

        visit(rootPath)
        return mapOf(
            "videos" to videos,
            "foldersScanned" to foldersScanned,
            "filesScanned" to filesScanned,
            "durationMs" to (System.currentTimeMillis() - startedAt),
        )
    }

    companion object {
        private val VIDEO_EXTENSIONS = setOf(
            ".mp4", ".mkv", ".avi", ".mov", ".m4v", ".ts", ".webm", ".flv", ".wmv",
        )
    }
}
