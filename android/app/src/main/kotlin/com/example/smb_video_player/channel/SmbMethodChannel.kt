package com.example.smb_video_player.channel

import com.example.smb_video_player.smb.SmbBrowserService
import com.example.smb_video_player.smb.SmbConnectionConfig
import com.example.smb_video_player.smb.SmbScannerService
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

class SmbMethodChannel(
    private val messenger: BinaryMessenger,
    private val browserService: SmbBrowserService,
    private val scannerService: SmbScannerService,
) {
    private val executor = Executors.newCachedThreadPool()

    fun register() {
        MethodChannel(messenger, "app.smb_player/smb").setMethodCallHandler { call, result ->
            executor.execute {
                try {
                    when (call.method) {
                        "testConnection" -> {
                            result.success(browserService.testConnection(SmbConnectionConfig.fromMap(call.argumentsMap())))
                        }
                        "listShares" -> {
                            result.success(browserService.listShares(SmbConnectionConfig.fromMap(call.argumentsMap())))
                        }
                        "listDirectory" -> {
                            val args = call.argumentsMap()
                            val config = SmbConnectionConfig.fromMap(args["connection"] as Map<*, *>)
                            result.success(
                                browserService.listDirectory(
                                    config = config,
                                    shareName = args["shareName"]?.toString().orEmpty(),
                                    folderPath = args["folderPath"]?.toString() ?: "/",
                                ),
                            )
                        }
                        "scanVideos" -> {
                            val args = call.argumentsMap()
                            val config = SmbConnectionConfig.fromMap(args["connection"] as Map<*, *>)
                            result.success(
                                scannerService.scanVideos(
                                    config = config,
                                    shareName = args["shareName"]?.toString().orEmpty(),
                                    rootPath = args["rootPath"]?.toString() ?: "/",
                                    recursive = args["recursive"] == true,
                                ),
                            )
                        }
                        "cancelScan" -> result.success(mapOf("ok" to true))
                        else -> result.notImplemented()
                    }
                } catch (error: Throwable) {
                    result.error("SMB_ERROR", error.message, null)
                }
            }
        }
    }
}

@Suppress("UNCHECKED_CAST")
fun io.flutter.plugin.common.MethodCall.argumentsMap(): Map<*, *> {
    return arguments as? Map<*, *> ?: emptyMap<Any, Any?>()
}
