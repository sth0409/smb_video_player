package com.example.smb_video_player.proxy

data class ByteRange(val start: Long, val endInclusive: Long) {
    val length: Long get() = endInclusive - start + 1
}

fun parseRange(rangeHeader: String?, fileSize: Long): ByteRange {
    if (fileSize <= 0L) return ByteRange(0, 0)
    if (rangeHeader.isNullOrBlank()) return ByteRange(0, fileSize - 1)
    require(rangeHeader.startsWith("bytes=")) { "Only bytes range is supported" }
    val value = rangeHeader.removePrefix("bytes=")
    val parts = value.split("-", limit = 2)
    require(parts.size == 2) { "Invalid range" }
    val startText = parts[0]
    val endText = parts[1]
    if (startText.isEmpty()) {
        val suffixLength = endText.toLong()
        require(suffixLength > 0) { "Invalid suffix range" }
        val start = (fileSize - suffixLength).coerceAtLeast(0)
        return ByteRange(start, fileSize - 1)
    }
    val start = startText.toLong()
    val end = if (endText.isEmpty()) fileSize - 1 else endText.toLong()
    require(start in 0 until fileSize) { "Range start outside file" }
    require(end >= start) { "Range end before start" }
    return ByteRange(start, end.coerceAtMost(fileSize - 1))
}
