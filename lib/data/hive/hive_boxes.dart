import 'package:hive/hive.dart';

import '../models/playback_progress.dart';
import '../models/playback_queue.dart';
import '../models/smb_connection.dart';
import '../models/video_item.dart';

class HiveBoxes {
  static const connections = 'connections';
  static const videos = 'videos';
  static const progress = 'progress';
  static const queues = 'queues';
  static const settings = 'settings';

  static Box<SmbConnection> get connectionBox =>
      Hive.box<SmbConnection>(connections);
  static Box<VideoItem> get videoBox => Hive.box<VideoItem>(videos);
  static Box<PlaybackProgress> get progressBox =>
      Hive.box<PlaybackProgress>(progress);
  static Box<PlaybackQueue> get queueBox => Hive.box<PlaybackQueue>(queues);
  static Box get settingsBox => Hive.box(settings);
}
