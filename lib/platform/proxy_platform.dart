import 'package:flutter/services.dart';

import '../data/models/smb_connection.dart';
import '../data/models/video_item.dart';
import 'smb_platform.dart';

class ProxyStatsDto {
  const ProxyStatsDto({
    required this.bytesPerSecond,
    required this.activeRequests,
  });

  final int bytesPerSecond;
  final int activeRequests;

  factory ProxyStatsDto.fromMap(Map<Object?, Object?> map) {
    return ProxyStatsDto(
      bytesPerSecond: (map['bytesPerSecond'] as num?)?.toInt() ?? 0,
      activeRequests: (map['activeRequests'] as num?)?.toInt() ?? 0,
    );
  }
}

abstract class ProxyPlatform {
  Future<int> startProxy();
  Future<String> prepareVideo({
    required VideoItem video,
    required SmbConnection connection,
  });
  Future<void> releaseVideo(String videoId);
  Future<ProxyStatsDto> getStats();
  Future<void> stopProxy();
}

class MethodChannelProxyPlatform implements ProxyPlatform {
  MethodChannelProxyPlatform({MethodChannel? channel})
    : _channel = channel ?? const MethodChannel('app.smb_player/proxy');

  final MethodChannel _channel;

  @override
  Future<int> startProxy() async {
    final result = await _channel.invokeMapMethod<Object?, Object?>(
      'startProxy',
    );
    return (result?['port'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<String> prepareVideo({
    required VideoItem video,
    required SmbConnection connection,
  }) async {
    final result = await _channel
        .invokeMapMethod<Object?, Object?>('prepareVideo', {
          'videoId': video.id,
          'connection': SmbConnectionDto.fromConnection(connection).toMap(),
          'shareName': video.shareName,
          'path': video.path,
          'size': video.size,
        });
    return result?['url']?.toString() ?? '';
  }

  @override
  Future<void> releaseVideo(String videoId) {
    return _channel.invokeMethod<void>('releaseVideo', {'videoId': videoId});
  }

  @override
  Future<ProxyStatsDto> getStats() async {
    final result = await _channel.invokeMapMethod<Object?, Object?>('getStats');
    return ProxyStatsDto.fromMap(result ?? const {});
  }

  @override
  Future<void> stopProxy() {
    return _channel.invokeMethod<void>('stopProxy');
  }
}
