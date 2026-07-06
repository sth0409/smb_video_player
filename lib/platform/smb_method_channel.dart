import 'package:flutter/services.dart';

import 'smb_platform.dart';

class MethodChannelSmbPlatform implements SmbPlatform {
  MethodChannelSmbPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('app.smb_player/smb');

  final MethodChannel _channel;

  @override
  Future<SmbStatus> testConnection(SmbConnectionDto connection) async {
    final result = await _channel.invokeMapMethod<Object?, Object?>(
      'testConnection',
      connection.toMap(),
    );
    return SmbStatus.fromMap(result ?? const {});
  }

  @override
  Future<List<ShareDto>> listShares(SmbConnectionDto connection) async {
    final result = await _channel.invokeListMethod<Object?>(
      'listShares',
      connection.toMap(),
    );
    return (result ?? const [])
        .cast<Map<Object?, Object?>>()
        .map(ShareDto.fromMap)
        .where((share) => share.name.isNotEmpty)
        .toList();
  }

  @override
  Future<List<FileEntryDto>> listDirectory({
    required SmbConnectionDto connection,
    required String shareName,
    required String folderPath,
  }) async {
    final result = await _channel.invokeListMethod<Object?>('listDirectory', {
      'connection': connection.toMap(),
      'shareName': shareName,
      'folderPath': folderPath,
    });
    return (result ?? const [])
        .cast<Map<Object?, Object?>>()
        .map(FileEntryDto.fromMap)
        .toList();
  }

  @override
  Future<ScanResultDto> scanVideos({
    required SmbConnectionDto connection,
    required String shareName,
    required String rootPath,
    required bool recursive,
  }) async {
    final result = await _channel
        .invokeMapMethod<Object?, Object?>('scanVideos', {
          'connection': connection.toMap(),
          'shareName': shareName,
          'rootPath': rootPath,
          'recursive': recursive,
        });
    return ScanResultDto.fromMap(result ?? const {});
  }

  @override
  Future<void> cancelScan(String jobId) {
    return _channel.invokeMethod<void>('cancelScan', {'jobId': jobId});
  }
}
