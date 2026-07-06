package com.example.smb_video_player.channel

import com.example.smb_video_player.proxy.LocalHttpProxyServer
import com.example.smb_video_player.smb.SmbConnectionConfig
import com.example.smb_video_player.smb.SmbFileDescriptor
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class ProxyMethodChannel(
    private val messenger: BinaryMessenger,
    private val proxyServer: LocalHttpProxyServer,
) {
    private val executor = Executors.newCachedThreadPool()

    fun register() {
        MethodChannel(messenger, "app.smb_player/proxy").setMethodCallHandler { call, result ->
            executor.execute {
                try {
                    when (call.method) {
                        "startProxy" -> result.success(mapOf("port" to proxyServer.start()))
                        "prepareVideo" -> {
                            val args = call.argumentsMap()
                            val config = SmbConnectionConfig.fromMap(args["connection"] as Map<*, *>)
                            val videoId = args["videoId"]?.toString().orEmpty()
                            val descriptor = SmbFileDescriptor(
                                connection = config,
                                shareName = args["shareName"]?.toString().orEmpty(),
                                path = args["path"]?.toString().orEmpty(),
                                size = (args["size"] as? Number)?.toLong() ?: 0L,
                            )
                            result.success(mapOf("url" to proxyServer.prepareVideo(videoId, descriptor)))
                        }
                        "releaseVideo" -> {
                            proxyServer.releaseVideo(call.argumentsMap()["videoId"]?.toString().orEmpty())
                            result.success(mapOf("ok" to true))
                        }
                        "getStats" -> result.success(proxyServer.stats())
                        "stopProxy" -> {
                            proxyServer.stop()
                            result.success(mapOf("ok" to true))
                        }
                        else -> result.notImplemented()
                    }
                } catch (error: Throwable) {
                    result.error("PROXY_ERROR", error.message, null)
                }
            }
        }
    }
}
