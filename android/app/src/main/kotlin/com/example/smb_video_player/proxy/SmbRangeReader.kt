package com.example.smb_video_player.proxy

import com.example.smb_video_player.smb.SmbClientManager
import com.example.smb_video_player.smb.SmbFileDescriptor
import com.example.smb_video_player.smb.trimSmbPath
import com.hierynomus.msdtyp.AccessMask
import com.hierynomus.msfscc.FileAttributes
import com.hierynomus.mssmb2.SMB2CreateDisposition
import com.hierynomus.mssmb2.SMB2CreateOptions
import com.hierynomus.mssmb2.SMB2ShareAccess
import java.io.OutputStream
import java.util.EnumSet

class SmbRangeReader(private val clientManager: SmbClientManager) {
    fun readRange(
        descriptor: SmbFileDescriptor,
        range: ByteRange,
        output: OutputStream,
        onBytes: (Int) -> Unit,
    ) {
        clientManager.withShare(descriptor.connection, descriptor.shareName) { share ->
            share.openFile(
                descriptor.path.trimSmbPath(),
                EnumSet.of(AccessMask.GENERIC_READ),
                EnumSet.noneOf(FileAttributes::class.java),
                SMB2ShareAccess.ALL,
                SMB2CreateDisposition.FILE_OPEN,
                EnumSet.noneOf(SMB2CreateOptions::class.java),
            ).use { file ->
                val buffer = ByteArray(256 * 1024)
                var offset = range.start
                var remaining = range.length
                while (remaining > 0) {
                    val requestSize = minOf(buffer.size.toLong(), remaining).toInt()
                    val read = file.read(buffer, offset, 0, requestSize)
                    if (read <= 0) break
                    output.write(buffer, 0, read)
                    onBytes(read)
                    offset += read
                    remaining -= read
                }
            }
        }
    }
}
