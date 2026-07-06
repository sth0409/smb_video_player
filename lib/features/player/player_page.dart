import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart';

import '../../app/app_scope.dart';
import '../../core/time_format.dart';

class PlayerPage extends StatelessWidget {
  const PlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final playback = AppScope.of(context).playbackController;
    return AnimatedBuilder(
      animation: playback,
      builder: (context, _) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: playback.toggleControls,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: Colors.black,
                child: playback.current == null
                    ? const Center(child: Text('从媒体库或浏览器选择视频开始播放'))
                    : Video(controller: playback.videoController),
              ),
              if (playback.buffering)
                const Center(child: CircularProgressIndicator()),
              if (playback.locked)
                Positioned(
                  right: 24,
                  top: 24,
                  child: IconButton.filled(
                    tooltip: '解锁',
                    onPressed: playback.toggleLocked,
                    icon: const Icon(Icons.lock_open),
                  ),
                ),
              if (!playback.locked && playback.controlsVisible)
                _ControlsOverlay(playback: playback),
            ],
          ),
        );
      },
    );
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({required this.playback});

  final dynamic playback;

  @override
  Widget build(BuildContext context) {
    final remaining = playback.duration - playback.position;
    final safeRemaining = remaining.isNegative ? Duration.zero : remaining;
    final endAt = DateTime.now().add(safeRemaining);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xAA000000), Color(0x22000000), Color(0xCC000000)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    playback.current?.name ?? '未选择视频',
                    style: Theme.of(context).textTheme.titleLarge,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${formatBytesPerSecond(playback.bytesPerSecond)}  ${playback.activeProxyRequests} 请求',
                ),
                const SizedBox(width: 12),
                IconButton.filledTonal(
                  tooltip: '锁定控制层',
                  onPressed: playback.toggleLocked,
                  icon: const Icon(Icons.lock_outline),
                ),
              ],
            ),
            if (playback.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  playback.error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                  tooltip: '上一集',
                  onPressed: playback.queue.isEmpty
                      ? null
                      : playback.playPrevious,
                  iconSize: 34,
                  icon: const Icon(Icons.skip_previous),
                ),
                const SizedBox(width: 14),
                IconButton.filledTonal(
                  tooltip: '快退 10 秒',
                  onPressed: () =>
                      playback.seekRelative(const Duration(seconds: -10)),
                  iconSize: 34,
                  icon: const Icon(Icons.replay_10),
                ),
                const SizedBox(width: 14),
                IconButton.filled(
                  tooltip: '播放/暂停',
                  onPressed: playback.player.playOrPause,
                  iconSize: 44,
                  icon: Icon(playback.playing ? Icons.pause : Icons.play_arrow),
                ),
                const SizedBox(width: 14),
                IconButton.filledTonal(
                  tooltip: '快进 10 秒',
                  onPressed: () =>
                      playback.seekRelative(const Duration(seconds: 10)),
                  iconSize: 34,
                  icon: const Icon(Icons.forward_10),
                ),
                const SizedBox(width: 14),
                IconButton.filledTonal(
                  tooltip: '下一集',
                  onPressed: playback.queue.isEmpty
                      ? null
                      : () => playback.playNext(),
                  iconSize: 34,
                  icon: const Icon(Icons.skip_next),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(formatDuration(playback.position)),
                Expanded(
                  child: Slider(
                    value: playback.duration.inMilliseconds <= 0
                        ? 0
                        : playback.position.inMilliseconds
                              .clamp(0, playback.duration.inMilliseconds)
                              .toDouble(),
                    max: playback.duration.inMilliseconds <= 0
                        ? 1
                        : playback.duration.inMilliseconds.toDouble(),
                    onChanged: playback.duration.inMilliseconds <= 0
                        ? null
                        : (value) => playback.player.seek(
                            Duration(milliseconds: value.round()),
                          ),
                  ),
                ),
                Text(formatDuration(playback.duration)),
                const SizedBox(width: 16),
                PopupMenuButton<double>(
                  tooltip: '倍速',
                  initialValue: playback.rate,
                  onSelected: playback.setRate,
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 0.75, child: Text('0.75x')),
                    PopupMenuItem(value: 1.0, child: Text('1.0x')),
                    PopupMenuItem(value: 1.25, child: Text('1.25x')),
                    PopupMenuItem(value: 1.5, child: Text('1.5x')),
                    PopupMenuItem(value: 2.0, child: Text('2.0x')),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('${playback.rate.toStringAsFixed(2)}x'),
                  ),
                ),
                Text(
                  '剩余 ${formatDuration(safeRemaining)}  ${_clock(endAt)} 结束',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _clock(DateTime value) {
    return '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';
  }
}
