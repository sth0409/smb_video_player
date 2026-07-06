import 'package:flutter/widgets.dart';

import '../data/repositories/connection_repository.dart';
import '../data/repositories/progress_repository.dart';
import '../data/repositories/queue_repository.dart';
import '../data/repositories/video_repository.dart';
import '../platform/proxy_platform.dart';
import '../platform/smb_method_channel.dart';
import '../platform/smb_platform.dart';
import '../playback/playback_controller.dart';

class AppState extends ChangeNotifier {
  AppState()
    : connectionRepository = ConnectionRepository(),
      videoRepository = VideoRepository(),
      progressRepository = ProgressRepository(),
      queueRepository = QueueRepository(),
      smbPlatform = MethodChannelSmbPlatform(),
      proxyPlatform = MethodChannelProxyPlatform() {
    playbackController = PlaybackController(
      progressRepository: progressRepository,
      queueRepository: queueRepository,
      connectionRepository: connectionRepository,
      proxyPlatform: proxyPlatform,
    );
  }

  final ConnectionRepository connectionRepository;
  final VideoRepository videoRepository;
  final ProgressRepository progressRepository;
  final QueueRepository queueRepository;
  final SmbPlatform smbPlatform;
  final ProxyPlatform proxyPlatform;
  late final PlaybackController playbackController;

  int selectedTab = 0;

  void openTab(int index) {
    if (selectedTab == index) return;
    selectedTab = index;
    notifyListeners();
  }

  @override
  void dispose() {
    playbackController.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({required AppState appState, required super.child, super.key})
    : super(notifier: appState);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found');
    return scope!.notifier!;
  }
}
