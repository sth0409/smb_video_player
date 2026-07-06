package com.example.smb_video_player.proxy

import com.example.smb_video_player.smb.SmbClientManager
import com.example.smb_video_player.smb.SmbFileDescriptor
import java.io.BufferedReader
import java.io.Closeable
import java.io.InputStreamReader
import java.io.OutputStream
import java.net.InetAddress
import java.net.ServerSocket
import java.net.Socket
import java.net.URLDecoder
import java.nio.charset.StandardCharsets
import java.util.Locale
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import java.util.concurrent.atomic.AtomicLong
import kotlin.concurrent.thread

class LocalHttpProxyServer(clientManager: SmbClientManager) : Closeable {
    private val descriptors = ConcurrentHashMap<String, SmbFileDescriptor>()
    private val reader = SmbRangeReader(clientManager)
    private val executor = Executors.newCachedThreadPool()
    private val activeRequests = AtomicInteger(0)
    private val bytesThisSecond = AtomicLong(0)
    private val latestBytesPerSecond = AtomicLong(0)
    @Volatile private var serverSocket: ServerSocket? = null
    @Volatile private var running = false

    init {
        thread(name = "smb-proxy-stats", isDaemon = true) {
            while (true) {
                latestBytesPerSecond.set(bytesThisSecond.getAndSet(0))
                Thread.sleep(1000)
            }
        }
    }

    fun start(): Int {
        val existing = serverSocket
        if (existing != null && !existing.isClosed) return existing.localPort
        val socket = ServerSocket(0, 50, InetAddress.getByName("127.0.0.1"))
        serverSocket = socket
        running = true
        thread(name = "smb-local-http-proxy", isDaemon = true) {
            while (running && !socket.isClosed) {
                runCatching {
                    val client = socket.accept()
                    executor.execute { handle(client) }
                }
            }
        }
        return socket.localPort
    }

    fun prepareVideo(videoId: String, descriptor: SmbFileDescriptor): String {
        val port = start()
        descriptors[videoId] = descriptor
        return "http://127.0.0.1:$port/video/${encode(videoId)}"
    }

    fun releaseVideo(videoId: String) {
        descriptors.remove(videoId)
    }

    fun stats(): Map<String, Any> {
        return mapOf(
            "bytesPerSecond" to latestBytesPerSecond.get(),
            "activeRequests" to activeRequests.get(),
        )
    }

    fun stop() {
        running = false
        runCatching { serverSocket?.close() }
        serverSocket = null
        descriptors.clear()
    }

    override fun close() = stop()

    private fun handle(socket: Socket) {
        activeRequests.incrementAndGet()
        try {
            socket.use { client ->
                val input = BufferedReader(InputStreamReader(client.getInputStream()))
                val requestLine = input.readLine() ?: return
                val parts = requestLine.split(" ")
                if (parts.size < 2) {
                    writeError(client.getOutputStream(), 400, "Bad Request")
                    return
                }
                val method = parts[0].uppercase(Locale.US)
                val path = parts[1]
                val headers = mutableMapOf<String, String>()
                while (true) {
                    val line = input.readLine() ?: break
                    if (line.isEmpty()) break
                    val colon = line.indexOf(':')
                    if (colon > 0) {
                        headers[line.substring(0, colon).lowercase(Locale.US)] = line.substring(colon + 1).trim()
                    }
                }
                if (method != "GET" && method != "HEAD") {
                    writeError(client.getOutputStream(), 405, "Method Not Allowed")
                    return
                }
                val videoId = decode(path.removePrefix("/video/"))
                val descriptor = descriptors[videoId]
                if (descriptor == null) {
                    writeError(client.getOutputStream(), 404, "Not Found")
                    return
                }
                val rangeHeader = headers["range"]
                val range = try {
                    parseRange(rangeHeader, descriptor.size)
                } catch (_: IllegalArgumentException) {
                    writeRangeNotSatisfiable(client.getOutputStream(), descriptor.size)
                    return
                }
                val status = if (rangeHeader == null) 200 else 206
                writeHeaders(
                    output = client.getOutputStream(),
                    status = status,
                    reason = if (status == 200) "OK" else "Partial Content",
                    descriptor = descriptor,
                    range = range,
                    includeContentRange = status == 206,
                )
                if (method == "GET") {
                    reader.readRange(descriptor, range, client.getOutputStream()) { read ->
                        bytesThisSecond.addAndGet(read.toLong())
                    }
                }
            }
        } catch (error: Throwable) {
            runCatching { writeError(socket.getOutputStream(), 502, error.message ?: "SMB error") }
        } finally {
            activeRequests.decrementAndGet()
        }
    }

    private fun writeHeaders(
        output: OutputStream,
        status: Int,
        reason: String,
        descriptor: SmbFileDescriptor,
        range: ByteRange,
        includeContentRange: Boolean,
    ) {
        val builder = StringBuilder()
            .append("HTTP/1.1 ").append(status).append(' ').append(reason).append("\r\n")
            .append("Accept-Ranges: bytes\r\n")
            .append("Content-Type: ").append(contentType(descriptor.path)).append("\r\n")
            .append("Content-Length: ").append(range.length).append("\r\n")
            .append("Connection: close\r\n")
        if (includeContentRange) {
            builder.append("Content-Range: bytes ")
                .append(range.start).append('-').append(range.endInclusive)
                .append('/').append(descriptor.size).append("\r\n")
        }
        builder.append("\r\n")
        output.write(builder.toString().toByteArray(StandardCharsets.UTF_8))
    }

    private fun writeError(output: OutputStream, status: Int, message: String) {
        val body = message.toByteArray(StandardCharsets.UTF_8)
        output.write(
            "HTTP/1.1 $status $message\r\nContent-Length: ${body.size}\r\nConnection: close\r\n\r\n"
                .toByteArray(StandardCharsets.UTF_8),
        )
        output.write(body)
    }

    private fun writeRangeNotSatisfiable(output: OutputStream, size: Long) {
        output.write(
            "HTTP/1.1 416 Range Not Satisfiable\r\nContent-Range: bytes */$size\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
                .toByteArray(StandardCharsets.UTF_8),
        )
    }

    private fun contentType(path: String): String {
        return when (path.substringAfterLast('.', "").lowercase(Locale.US)) {
            "mp4", "m4v" -> "video/mp4"
            "mkv" -> "video/x-matroska"
            "webm" -> "video/webm"
            "ts" -> "video/mp2t"
            "mov" -> "video/quicktime"
            else -> "application/octet-stream"
        }
    }

    private fun encode(value: String): String = java.net.URLEncoder.encode(value, "UTF-8")

    private fun decode(value: String): String = URLDecoder.decode(value, "UTF-8")
}
