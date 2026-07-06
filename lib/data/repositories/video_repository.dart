import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/natural_sort.dart';
import '../hive/hive_boxes.dart';
import '../models/smb_connection.dart';
import '../models/video_item.dart';

class VideoRepository {
  ValueListenable get listenable => HiveBoxes.videoBox.listenable();

  List<VideoItem> all() =>
      HiveBoxes.videoBox.values.toList()
        ..sort((a, b) => naturalCompare(a.name, b.name));

  List<VideoItem> forConnection(SmbConnection connection) {
    final root = _normalizeFolder(connection.folderPath);
    return HiveBoxes.videoBox.values
        .where(
          (video) =>
              video.connectionId == connection.id &&
              video.shareName == connection.shareName &&
              _normalizeFolder(video.path).startsWith(root),
        )
        .toList()
      ..sort((a, b) => naturalCompare(a.name, b.name));
  }

  VideoItem? get(String id) => HiveBoxes.videoBox.get(id);

  Future<void> upsertAll(List<VideoItem> videos) async {
    final values = {for (final video in videos) video.id: video};
    await HiveBoxes.videoBox.putAll(values);
  }

  String buildVideoId({
    required String connectionId,
    required String shareName,
    required String path,
    required int size,
    DateTime? modifiedAt,
  }) {
    final value = [
      connectionId,
      shareName,
      path.replaceAll('\\', '/'),
      size.toString(),
      modifiedAt?.millisecondsSinceEpoch.toString() ?? '',
    ].join('|');
    return Uri.encodeComponent(value);
  }
}

String _normalizeFolder(String value) {
  if (value.isEmpty || value == '/') return '/';
  final normalized = value.replaceAll('\\', '/');
  return normalized.startsWith('/') ? normalized : '/$normalized';
}
