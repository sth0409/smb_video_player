package com.example.smb_video_player

import com.example.smb_video_player.channel.ProxyMethodChannel
import com.example.smb_video_player.channel.SmbMethodChannel
import com.example.smb_video_player.proxy.LocalHttpProxyServer
import com.example.smb_video_player.smb.SmbBrowserService
import com.example.smb_video_player.smb.SmbClientManager
import com.example.smb_video_player.smb.SmbScannerService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private val clientManager = SmbClientManager()
    private val browserService = SmbBrowserService(clientManager)
    private val scannerService = SmbScannerService(browserService)
    private val proxyServer = LocalHttpProxyServer(clientManager)

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        SmbMethodChannel(
            messenger = flutterEngine.dartExecutor.binaryMessenger,
            browserService = browserService,
            scannerService = scannerService,
        ).register()
        ProxyMethodChannel(
            messenger = flutterEngine.dartExecutor.binaryMessenger,
            proxyServer = proxyServer,
        ).register()
    }

    override fun onDestroy() {
        proxyServer.stop()
        clientManager.close()
        super.onDestroy()
    }
}
