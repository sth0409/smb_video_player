import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../data/models/smb_connection.dart';
import '../data/models/video_item.dart';
import '../data/repositories/connection_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/queue_repository.dart';
import '../platform/proxy_platform.dart';

class PlaybackController extends ChangeNotifier {
  PlaybackController({
    required this.progressRepository,
    required this.queueRepository,
    required this.connectionRepository,
    required this.proxyPlatform,
  }) {
    videoController = VideoController(player);
    _bindStreams();
    unawaited(_startProxy());
  }

  final ProgressRepository progressRepository;
  final QueueRepository queueRepository;
  final ConnectionRepository connectionRepository;
  final ProxyPlatform proxyPlatform;
  final Player player = Player();
  late final VideoController videoController;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  Timer? _progressTimer;
  Timer? _statsTimer;

  List<VideoItem> queue = [];
  int currentIndex = -1;
  bool locked = false;
  bool controlsVisible = true;
  Duration position = Duration.zero;
  Duration duration = Duration.zero;
  bool playing = false;
  bool buffering = false;
  double rate = 1.0;
  String? error;
  int proxyPort = 0;
  int bytesPerSecond = 0;
  int activeProxyRequests = 0;

  VideoItem? get current => currentIndex >= 0 && currentIndex < queue.length
      ? queue[currentIndex]
      : null;

  Future<void> playQueue(
    List<VideoItem> videos, {
    required int startIndex,
  }) async {
    if (videos.isEmpty || startIndex < 0 || startIndex >= videos.length) return;
    queue = List.of(videos);
    currentIndex = startIndex;
    error = null;
    await queueRepository.saveCurrent(
      name: _queueName(videos),
      videoIds: videos.map((video) => video.id).toList(),
      currentIndex: startIndex,
    );
    notifyListeners();
    await _openCurrent();
  }

  Future<void> playPrevious() async {
    await _saveCurrentProgress();
    if (currentIndex <= 0) {
      await player.seek(Duration.zero);
      return;
    }
    currentIndex -= 1;
    notifyListeners();
    await _openCurrent();
  }

  Future<void> playNext({bool auto = false}) async {
    await _saveCurrentProgress(markCompleted: auto);
    if (currentIndex + 1 >= queue.length) {
      await player.pause();
      return;
    }
    currentIndex += 1;
    notifyListeners();
    await _openCurrent();
  }

  Future<void> seekRelative(Duration delta) async {
    final target = position + delta;
    await player.seek(target < Duration.zero ? Duration.zero : target);
  }

  Future<void> setRate(double value) async {
    rate = value;
    notifyListeners();
    await player.setRate(value);
  }

  void toggleControls() {
    if (locked) return;
    controlsVisible = !controlsVisible;
    notifyListeners();
  }

  void toggleLocked() {
    locked = !locked;
    controlsVisible = !locked;
    notifyListeners();
  }

  Future<void> _startProxy() async {
    try {
      proxyPort = await proxyPlatform.startProxy();
      notifyListeners();
    } catch (e) {
      error = '本地代理启动失败：$e';
      notifyListeners();
    }
  }

  Future<void> _openCurrent() async {
    final item = current;
    if (item == null) return;
    final connection = connectionRepository.get(item.connectionId);
    if (connection == null) {
      error = '找不到视频对应的 SMB 连接';
      notifyListeners();
      return;
    }

    try {
      error = null;
      final url = await proxyPlatform.prepareVideo(
        video: item,
        connection: connection,
      );
      if (url.isEmpty) throw StateError('代理未返回播放 URL');
      final saved = progressRepository.get(item.id);
      await player.open(Media(url), play: true);
      if (saved != null && !saved.completed) {
        final resume = Duration(milliseconds: saved.positionMs);
        if (resume > const Duration(seconds: 5)) {
          await player.seek(resume);
        }
      }
      await queueRepository.saveCurrent(
        name: _queueName(queue),
        videoIds: queue.map((video) => video.id).toList(),
        currentIndex: currentIndex,
      );
    } catch (e) {
      error = '播放失败：$e';
      notifyListeners();
    }
  }

  void _bindStreams() {
    _subscriptions
      ..add(
        player.stream.playing.listen((value) {
          playing = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.position.listen((value) {
          position = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.duration.listen((value) {
          duration = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.rate.listen((value) {
          rate = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.buffering.listen((value) {
          buffering = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.error.listen((value) {
          error = value;
          notifyListeners();
        }),
      )
      ..add(
        player.stream.completed.listen((value) {
          if (value) unawaited(playNext(auto: true));
        }),
      );

    _progressTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      unawaited(_saveCurrentProgress());
    });
    _statsTimer = Timer.periodic(const Duration(seconds: 1), (_) async {
      try {
        final stats = await proxyPlatform.getStats();
        bytesPerSecond = stats.bytesPerSecond;
        activeProxyRequests = stats.activeRequests;
        notifyListeners();
      } catch (_) {
        // Stats are best-effort and should never interrupt playback.
      }
    });
  }

  Future<void> _saveCurrentProgress({bool markCompleted = false}) async {
    final item = current;
    if (item == null) return;
    await progressRepository.save(
      videoId: item.id,
      position: position,
      duration: duration,
      markCompleted: markCompleted,
    );
  }

  String _queueName(List<VideoItem> videos) {
    if (videos.isEmpty) return '当前队列';
    final first = videos.first;
    final folder = first.path.contains('/')
        ? first.path.substring(0, first.path.lastIndexOf('/'))
        : first.shareName;
    return folder.isEmpty ? first.shareName : folder;
  }

  @override
  void dispose() {
    _progressTimer?.cancel();
    _statsTimer?.cancel();
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    unawaited(_saveCurrentProgress());
    unawaited(proxyPlatform.stopProxy());
    unawaited(player.dispose());
    super.dispose();
  }
}

class PlaybackRequest {
  const PlaybackRequest({
    required this.connection,
    required this.videos,
    required this.index,
  });

  final SmbConnection connection;
  final List<VideoItem> videos;
  final int index;
}
