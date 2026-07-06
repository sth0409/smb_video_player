import 'package:flutter/material.dart';

import '../../app/app_scope.dart';

class PlaylistPage extends StatelessWidget {
  const PlaylistPage({super.key});

  @override
  Widget build(BuildContext context) {
    final playback = AppScope.of(context).playbackController;
    return AnimatedBuilder(
      animation: playback,
      builder: (context, _) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              SizedBox(
                width: 420,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '当前队列',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: playback.queue.isEmpty
                          ? const Center(child: Text('暂无播放队列'))
                          : ListView.separated(
                              itemCount: playback.queue.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (context, index) {
                                final item = playback.queue[index];
                                return ListTile(
                                  selected: index == playback.currentIndex,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  tileColor: Theme.of(
                                    context,
                                  ).colorScheme.surfaceContainerHighest,
                                  leading: Text('${index + 1}'),
                                  title: Text(item.name),
                                  subtitle: Text(item.path),
                                  onTap: () => playback.playQueue(
                                    playback.queue,
                                    startIndex: index,
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '播放详情',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              playback.current?.name ?? '未选择视频',
                              style: Theme.of(context).textTheme.titleLarge,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '位置：${playback.currentIndex + 1}/${playback.queue.length}',
                            ),
                            Text('状态：${playback.playing ? '播放中' : '暂停'}'),
                            if (playback.error != null)
                              Text(
                                '错误：${playback.error}',
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            const SizedBox(height: 18),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              children: [
                                IconButton.filledTonal(
                                  tooltip: '上一集',
                                  onPressed: playback.queue.isEmpty
                                      ? null
                                      : playback.playPrevious,
                                  icon: const Icon(Icons.skip_previous),
                                ),
                                IconButton.filled(
                                  tooltip: '播放/暂停',
                                  onPressed: playback.player.playOrPause,
                                  icon: Icon(
                                    playback.playing
                                        ? Icons.pause
                                        : Icons.play_arrow,
                                  ),
                                ),
                                IconButton.filledTonal(
                                  tooltip: '下一集',
                                  onPressed: playback.queue.isEmpty
                                      ? null
                                      : () => playback.playNext(),
                                  icon: const Icon(Icons.skip_next),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
