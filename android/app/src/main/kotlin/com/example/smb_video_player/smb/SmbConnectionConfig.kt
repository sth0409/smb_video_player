package com.example.smb_video_player.smb

data class SmbConnectionConfig(
    val host: String,
    val port: Int,
    val anonymous: Boolean,
    val username: String?,
    val password: String?,
    val domain: String?,
) {
    companion object {
        fun fromMap(value: Map<*, *>): SmbConnectionConfig {
            return SmbConnectionConfig(
                host = value["host"]?.toString().orEmpty(),
                port = (value["port"] as? Number)?.toInt() ?: 445,
                anonymous = value["anonymous"] == true,
                username = value["username"]?.toString()?.takeIf { it.isNotBlank() },
                password = value["password"]?.toString(),
                domain = value["domain"]?.toString()?.takeIf { it.isNotBlank() },
            )
        }
    }
}

data class SmbFileDescriptor(
    val connection: SmbConnectionConfig,
    val shareName: String,
    val path: String,
    val size: Long,
)
