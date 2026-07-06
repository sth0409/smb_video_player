import '../hive/hive_boxes.dart';
import '../models/playback_queue.dart';

class QueueRepository {
  PlaybackQueue? getCurrent() => HiveBoxes.queueBox.get('current');

  Future<void> saveCurrent({
    required String name,
    required List<String> videoIds,
    required int currentIndex,
  }) {
    return HiveBoxes.queueBox.put(
      'current',
      PlaybackQueue(
        id: 'current',
        name: name,
        videoIds: videoIds,
        currentIndex: currentIndex,
        updatedAt: DateTime.now(),
      ),
    );
  }
}
