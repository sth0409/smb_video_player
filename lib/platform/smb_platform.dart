import '../data/models/smb_connection.dart';
import '../data/models/video_item.dart';

class SmbConnectionDto {
  const SmbConnectionDto({
    required this.host,
    required this.port,
    required this.anonymous,
    this.username,
    this.password,
    this.domain,
  });

  final String host;
  final int port;
  final bool anonymous;
  final String? username;
  final String? password;
  final String? domain;

  factory SmbConnectionDto.fromConnection(SmbConnection connection) {
    return SmbConnectionDto(
      host: connection.host,
      port: connection.port,
      anonymous: connection.anonymous,
      username: connection.username,
      password: connection.passwordRef,
      domain: connection.domain,
    );
  }

  Map<String, Object?> toMap() => {
    'host': host,
    'port': port,
    'anonymous': anonymous,
    'username': username,
    'password': password,
    'domain': domain,
  };
}

class SmbStatus {
  const SmbStatus({
    required this.ok,
    required this.status,
    required this.message,
  });

  final bool ok;
  final String status;
  final String message;

  factory SmbStatus.fromMap(Map<Object?, Object?> map) {
    return SmbStatus(
      ok: map['ok'] == true,
      status: map['status']?.toString() ?? 'unknown',
      message: map['message']?.toString() ?? '',
    );
  }
}

class ShareDto {
  const ShareDto({required this.name, this.type, this.remark});

  final String name;
  final String? type;
  final String? remark;

  factory ShareDto.fromMap(Map<Object?, Object?> map) {
    return ShareDto(
      name: map['name']?.toString() ?? '',
      type: map['type']?.toString(),
      remark: map['remark']?.toString(),
    );
  }
}

class FileEntryDto {
  const FileEntryDto({
    required this.name,
    required this.path,
    required this.isDirectory,
    required this.size,
    this.modifiedAt,
  });

  final String name;
  final String path;
  final bool isDirectory;
  final int size;
  final DateTime? modifiedAt;

  factory FileEntryDto.fromMap(Map<Object?, Object?> map) {
    final modifiedMs = map['modifiedAt'] as int?;
    return FileEntryDto(
      name: map['name']?.toString() ?? '',
      path: map['path']?.toString() ?? '',
      isDirectory: map['isDirectory'] == true,
      size: (map['size'] as num?)?.toInt() ?? 0,
      modifiedAt: modifiedMs == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(modifiedMs),
    );
  }
}

class ScanResultDto {
  const ScanResultDto({
    required this.videos,
    required this.foldersScanned,
    required this.filesScanned,
    required this.durationMs,
  });

  final List<FileEntryDto> videos;
  final int foldersScanned;
  final int filesScanned;
  final int durationMs;

  factory ScanResultDto.fromMap(Map<Object?, Object?> map) {
    final rawVideos = (map['videos'] as List? ?? const []);
    return ScanResultDto(
      videos: rawVideos
          .cast<Map<Object?, Object?>>()
          .map(FileEntryDto.fromMap)
          .toList(),
      foldersScanned: (map['foldersScanned'] as num?)?.toInt() ?? 0,
      filesScanned: (map['filesScanned'] as num?)?.toInt() ?? 0,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class SmbPlatform {
  Future<SmbStatus> testConnection(SmbConnectionDto connection);
  Future<List<ShareDto>> listShares(SmbConnectionDto connection);
  Future<List<FileEntryDto>> listDirectory({
    required SmbConnectionDto connection,
    required String shareName,
    required String folderPath,
  });
  Future<ScanResultDto> scanVideos({
    required SmbConnectionDto connection,
    required String shareName,
    required String rootPath,
    required bool recursive,
  });
  Future<void> cancelScan(String jobId);
}

extension VideoItemMapper on FileEntryDto {
  VideoItem toVideoItem({
    required String id,
    required String connectionId,
    required String shareName,
  }) {
    return VideoItem(
      id: id,
      connectionId: connectionId,
      shareName: shareName,
      path: path,
      name: name,
      size: size,
      modifiedAt: modifiedAt,
      scannedAt: DateTime.now(),
    );
  }
}
