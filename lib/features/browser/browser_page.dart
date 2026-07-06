import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../core/natural_sort.dart';
import '../../core/video_extensions.dart';
import '../../data/models/smb_connection.dart';
import '../../platform/smb_platform.dart';

class BrowserPage extends StatefulWidget {
  const BrowserPage({super.key});

  @override
  State<BrowserPage> createState() => _BrowserPageState();
}

class _BrowserPageState extends State<BrowserPage> {
  SmbConnection? _connection;
  String _shareName = '';
  String _folderPath = '/';
  List<ShareDto> _shares = [];
  List<FileEntryDto> _entries = [];
  bool _recursive = true;
  bool _busy = false;
  String _status = '选择连接后浏览 share 和目录';

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 320,
            child: ValueListenableBuilder(
              valueListenable: app.connectionRepository.listenable,
              builder: (context, _, _) {
                final connections = app.connectionRepository.all();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      '连接 / Share',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<SmbConnection>(
                      initialValue:
                          _connection != null &&
                              connections.any((c) => c.id == _connection!.id)
                          ? connections.firstWhere(
                              (c) => c.id == _connection!.id,
                            )
                          : null,
                      items: [
                        for (final connection in connections)
                          DropdownMenuItem(
                            value: connection,
                            child: Text(connection.name),
                          ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _connection = value;
                          _shareName = value?.shareName ?? '';
                          _folderPath = value?.folderPath ?? '/';
                          _entries = [];
                        });
                      },
                      decoration: const InputDecoration(
                        labelText: '已保存连接',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _busy || _connection == null
                          ? null
                          : () => _listShares(app),
                      icon: const Icon(Icons.view_list_outlined),
                      label: const Text('列出共享目录'),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: ListView.separated(
                        itemCount: _shares.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final share = _shares[index];
                          return ListTile(
                            selected: share.name == _shareName,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            tileColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainerHighest,
                            title: Text(share.name),
                            subtitle: Text(share.remark ?? share.type ?? ''),
                            onTap: () {
                              setState(() {
                                _shareName = share.name;
                                _folderPath = '/';
                              });
                              _listDirectory(app);
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _shareName.isEmpty
                            ? '目录浏览'
                            : '$_shareName:$_folderPath',
                        style: Theme.of(context).textTheme.headlineSmall,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (_busy)
                      const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed:
                          _busy || _connection == null || _shareName.isEmpty
                          ? null
                          : () => _listDirectory(app),
                      icon: const Icon(Icons.refresh),
                      label: const Text('刷新目录'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy || _folderPath == '/'
                          ? null
                          : () => _goParent(app),
                      icon: const Icon(Icons.arrow_upward),
                      label: const Text('上级'),
                    ),
                    FilterChip(
                      selected: _recursive,
                      label: const Text('递归扫描'),
                      onSelected: (value) => setState(() => _recursive = value),
                    ),
                    FilledButton.icon(
                      onPressed:
                          _busy || _connection == null || _shareName.isEmpty
                          ? null
                          : () => _scan(app, playAfterScan: false),
                      icon: const Icon(Icons.manage_search),
                      label: const Text('扫描视频'),
                    ),
                    FilledButton.icon(
                      onPressed:
                          _busy || _connection == null || _shareName.isEmpty
                          ? null
                          : () => _scan(app, playAfterScan: true),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('从当前文件夹播放'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(_status, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    itemCount: _entries.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final entry = _entries[index];
                      return ListTile(
                        leading: Icon(
                          entry.isDirectory
                              ? Icons.folder_outlined
                              : isVideoFile(entry.name)
                              ? Icons.movie_outlined
                              : Icons.insert_drive_file_outlined,
                        ),
                        title: Text(entry.name),
                        subtitle: Text(entry.path),
                        trailing: SizedBox(
                          width: 96,
                          child: Text(
                            entry.isDirectory ? '目录' : '${entry.size} B',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                          ),
                        ),
                        onTap: entry.isDirectory
                            ? () {
                                setState(() => _folderPath = entry.path);
                                _listDirectory(app);
                              }
                            : null,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _listShares(AppState app) async {
    await _run(() async {
      _shares = await app.smbPlatform.listShares(
        SmbConnectionDto.fromConnection(_connection!),
      );
      if (_shares.isNotEmpty && _shareName.isEmpty) {
        _shareName = _shares.first.name;
      }
      _status = _shares.isEmpty ? '未发现共享目录' : '发现 ${_shares.length} 个共享目录';
    });
  }

  Future<void> _listDirectory(AppState app) async {
    await _run(() async {
      _entries = await app.smbPlatform.listDirectory(
        connection: SmbConnectionDto.fromConnection(_connection!),
        shareName: _shareName,
        folderPath: _folderPath,
      );
      _entries.sort((a, b) {
        if (a.isDirectory != b.isDirectory) return a.isDirectory ? -1 : 1;
        return naturalCompare(a.name, b.name);
      });
      _status = '目录项：${_entries.length}';
    });
  }

  Future<void> _scan(AppState app, {required bool playAfterScan}) async {
    await _run(() async {
      final connection = _connection!;
      final result = await app.smbPlatform.scanVideos(
        connection: SmbConnectionDto.fromConnection(connection),
        shareName: _shareName,
        rootPath: _folderPath,
        recursive: _recursive,
      );
      final videos = result.videos.map((entry) {
        final id = app.videoRepository.buildVideoId(
          connectionId: connection.id,
          shareName: _shareName,
          path: entry.path,
          size: entry.size,
          modifiedAt: entry.modifiedAt,
        );
        return entry.toVideoItem(
          id: id,
          connectionId: connection.id,
          shareName: _shareName,
        );
      }).toList()..sort((a, b) => naturalCompare(a.name, b.name));
      await app.videoRepository.upsertAll(videos);
      await app.connectionRepository.save(
        connection.copyWith(lastScanAt: DateTime.now()),
      );
      _status =
          '扫描完成：${videos.length} 个视频，${result.foldersScanned} 个目录，${result.filesScanned} 个文件';
      if (playAfterScan && videos.isNotEmpty) {
        await app.playbackController.playQueue(videos, startIndex: 0);
        app.openTab(4);
      }
    });
  }

  void _goParent(AppState app) {
    final normalized = _folderPath.endsWith('/') && _folderPath.length > 1
        ? _folderPath.substring(0, _folderPath.length - 1)
        : _folderPath;
    final slash = normalized.lastIndexOf('/');
    setState(
      () => _folderPath = slash <= 0 ? '/' : normalized.substring(0, slash),
    );
    _listDirectory(app);
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      _status = '操作失败：$e';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
