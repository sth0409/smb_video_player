import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/time_format.dart';
import '../../data/models/video_item.dart';

class LibraryPage extends StatelessWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '媒体库',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => app.openTab(1),
                icon: const Icon(Icons.folder_open_outlined),
                label: const Text('浏览 SMB'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: ValueListenableBuilder(
              valueListenable: app.videoRepository.listenable,
              builder: (context, _, _) {
                final videos = app.videoRepository.all();
                if (videos.isEmpty) {
                  return const Center(child: Text('还没有扫描到视频'));
                }
                return ListView.separated(
                  itemCount: videos.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final video = videos[index];
                    final connection = app.connectionRepository.get(
                      video.connectionId,
                    );
                    return ListTile(
                      leading: const Icon(Icons.movie_outlined),
                      title: Text(video.name),
                      subtitle: Text(
                        '${connection?.name ?? video.connectionId} / ${video.shareName}${video.path}',
                      ),
                      trailing: SizedBox(
                        width: 180,
                        child: Text(
                          _meta(video),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                        ),
                      ),
                      onTap: () async {
                        final sourceConnection = connection;
                        if (sourceConnection == null) return;
                        final queue = app.videoRepository.forConnection(
                          sourceConnection,
                        );
                        final startIndex = queue.indexWhere(
                          (item) => item.id == video.id,
                        );
                        await app.playbackController.playQueue(
                          queue,
                          startIndex: startIndex < 0 ? 0 : startIndex,
                        );
                        app.openTab(4);
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _meta(VideoItem video) {
    final parts = <String>['${video.size} B'];
    if (video.duration != null) {
      parts.add(formatDuration(video.duration!));
    }
    if (video.width != null && video.height != null) {
      parts.add('${video.width}x${video.height}');
    }
    return parts.join('  ');
  }
}
