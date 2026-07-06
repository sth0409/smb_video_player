import '../hive/hive_boxes.dart';
import '../models/playback_progress.dart';

class ProgressRepository {
  PlaybackProgress? get(String videoId) => HiveBoxes.progressBox.get(videoId);

  Future<void> save({
    required String videoId,
    required Duration position,
    required Duration duration,
    bool markCompleted = false,
  }) {
    final positionMs = position.inMilliseconds;
    final durationMs = duration.inMilliseconds;
    final completed =
        markCompleted ||
        (durationMs > 0 &&
            (positionMs / durationMs >= 0.9 ||
                durationMs - positionMs <= 60000));
    return HiveBoxes.progressBox.put(
      videoId,
      PlaybackProgress(
        videoId: videoId,
        positionMs: positionMs,
        durationMs: durationMs,
        completed: completed,
        lastPlayedAt: DateTime.now(),
      ),
    );
  }
}
