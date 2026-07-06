import 'package:hive_flutter/hive_flutter.dart';

import '../models/playback_progress.dart';
import '../models/playback_queue.dart';
import '../models/smb_connection.dart';
import '../models/video_item.dart';
import 'hive_boxes.dart';

Future<void> initHive() async {
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(1)) {
    Hive.registerAdapter(SmbConnectionAdapter());
  }
  if (!Hive.isAdapterRegistered(2)) {
    Hive.registerAdapter(VideoItemAdapter());
  }
  if (!Hive.isAdapterRegistered(3)) {
    Hive.registerAdapter(PlaybackProgressAdapter());
  }
  if (!Hive.isAdapterRegistered(4)) {
    Hive.registerAdapter(PlaybackQueueAdapter());
  }

  await Hive.openBox<SmbConnection>(HiveBoxes.connections);
  await Hive.openBox<VideoItem>(HiveBoxes.videos);
  await Hive.openBox<PlaybackProgress>(HiveBoxes.progress);
  await Hive.openBox<PlaybackQueue>(HiveBoxes.queues);
  await Hive.openBox(HiveBoxes.settings);
}
