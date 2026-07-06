package com.example.smb_video_player.smb

import com.hierynomus.smbj.SMBClient
import com.hierynomus.smbj.SmbConfig
import com.hierynomus.smbj.auth.AuthenticationContext
import com.hierynomus.smbj.session.Session
import com.hierynomus.smbj.share.DiskShare
import java.io.Closeable
import java.util.concurrent.TimeUnit

class SmbClientManager : Closeable {
    private val config = SmbConfig.builder()
        .withTimeout(30, TimeUnit.SECONDS)
        .withSoTimeout(30, TimeUnit.SECONDS)
        .build()

    fun <T> withSession(connectionConfig: SmbConnectionConfig, block: (Session) -> T): T {
        SMBClient(config).use { client ->
            client.connect(connectionConfig.host, connectionConfig.port).use { connection ->
                val session = connection.authenticate(authContext(connectionConfig))
                return block(session)
            }
        }
    }

    fun <T> withShare(
        connectionConfig: SmbConnectionConfig,
        shareName: String,
        block: (DiskShare) -> T,
    ): T {
        return withSession(connectionConfig) { session ->
            val share = session.connectShare(shareName)
            if (share !is DiskShare) {
                share.close()
                error("$shareName is not a disk share")
            }
            share.use { block(it) }
        }
    }

    private fun authContext(config: SmbConnectionConfig): AuthenticationContext {
        if (config.anonymous) {
            return AuthenticationContext.anonymous()
        }
        return AuthenticationContext(
            config.username.orEmpty(),
            (config.password ?: "").toCharArray(),
            config.domain,
        )
    }

    override fun close() = Unit
}

fun String.trimSmbPath(): String = replace('\\', '/').trim('/').takeIf { it.isNotBlank() } ?: ""
