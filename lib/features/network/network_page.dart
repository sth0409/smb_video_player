import 'package:flutter/material.dart';

import '../../app/app_scope.dart';
import '../../data/models/smb_connection.dart';
import '../../platform/smb_platform.dart';

class NetworkPage extends StatefulWidget {
  const NetworkPage({super.key});

  @override
  State<NetworkPage> createState() => _NetworkPageState();
}

class _NetworkPageState extends State<NetworkPage> {
  final _name = TextEditingController(text: '家里 NAS');
  final _host = TextEditingController();
  final _port = TextEditingController(text: '445');
  final _username = TextEditingController();
  final _password = TextEditingController();
  final _domain = TextEditingController();
  final _share = TextEditingController();
  final _folder = TextEditingController(text: '/');

  bool _anonymous = false;
  String? _editingId;
  String _status = '等待添加连接';
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _host.dispose();
    _port.dispose();
    _username.dispose();
    _password.dispose();
    _domain.dispose();
    _share.dispose();
    _folder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          SizedBox(
            width: 340,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'SMB 连接',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ValueListenableBuilder(
                    valueListenable: app.connectionRepository.listenable,
                    builder: (context, _, _) {
                      final connections = app.connectionRepository.all();
                      if (connections.isEmpty) {
                        return const Center(child: Text('暂无连接，先在右侧添加 NAS'));
                      }
                      return ListView.separated(
                        itemCount: connections.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final item = connections[index];
                          return Card(
                            child: ListTile(
                              selected: item.id == _editingId,
                              leading: const Icon(Icons.storage_outlined),
                              title: Text(item.name),
                              subtitle: Text(
                                '${item.host}:${item.port} / ${item.shareName}${item.folderPath}',
                              ),
                              trailing: const SizedBox(
                                width: 24,
                                child: Icon(Icons.chevron_right),
                              ),
                              onTap: () => _load(item),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                FilledButton.icon(
                  onPressed: _newConnection,
                  icon: const Icon(Icons.add),
                  label: const Text('添加连接'),
                ),
              ],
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
                        '连接详情',
                        style: Theme.of(context).textTheme.headlineSmall,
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
                Expanded(
                  child: SingleChildScrollView(
                    child: _ConnectionForm(
                      name: _name,
                      host: _host,
                      port: _port,
                      username: _username,
                      password: _password,
                      domain: _domain,
                      share: _share,
                      folder: _folder,
                      anonymous: _anonymous,
                      onAnonymousChanged: (value) =>
                          setState(() => _anonymous = value),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(_status, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _test(app),
                      icon: const Icon(Icons.wifi_tethering),
                      label: const Text('测试连接'),
                    ),
                    OutlinedButton.icon(
                      onPressed: _busy ? null : () => _listShares(app),
                      icon: const Icon(Icons.view_list_outlined),
                      label: const Text('列出共享'),
                    ),
                    FilledButton.icon(
                      onPressed: _busy ? null : () => _save(app),
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('保存'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _newConnection() {
    setState(() {
      _editingId = null;
      _name.text = '家里 NAS';
      _host.clear();
      _port.text = '445';
      _anonymous = false;
      _username.clear();
      _password.clear();
      _domain.clear();
      _share.clear();
      _folder.text = '/';
      _status = '新连接';
    });
  }

  void _load(SmbConnection connection) {
    setState(() {
      _editingId = connection.id;
      _name.text = connection.name;
      _host.text = connection.host;
      _port.text = connection.port.toString();
      _anonymous = connection.anonymous;
      _username.text = connection.username ?? '';
      _password.text = connection.passwordRef ?? '';
      _domain.text = connection.domain ?? '';
      _share.text = connection.shareName;
      _folder.text = connection.folderPath;
      _status = '已载入 ${connection.name}';
    });
  }

  Future<void> _test(AppState app) async {
    await _run(() async {
      final result = await app.smbPlatform.testConnection(_dto());
      _status = result.ok
          ? '连接成功：${result.message}'
          : '连接失败：${result.status} ${result.message}';
    });
  }

  Future<void> _listShares(AppState app) async {
    await _run(() async {
      final shares = await app.smbPlatform.listShares(_dto());
      if (shares.isNotEmpty && _share.text.trim().isEmpty) {
        _share.text = shares.first.name;
      }
      _status = shares.isEmpty
          ? '没有列出共享目录'
          : '共享目录：${shares.map((e) => e.name).join(', ')}';
    });
  }

  Future<void> _save(AppState app) async {
    await _run(() async {
      final connection = _connection();
      await app.connectionRepository.save(connection);
      _editingId = connection.id;
      _status = '已保存。注意：密码安全存储尚未完成，当前 passwordRef 仅为 MVP 技术债。';
    });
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

  SmbConnectionDto _dto() {
    return SmbConnectionDto(
      host: _host.text.trim(),
      port: int.tryParse(_port.text.trim()) ?? 445,
      anonymous: _anonymous,
      username: _username.text.trim().isEmpty ? null : _username.text.trim(),
      password: _password.text.isEmpty ? null : _password.text,
      domain: _domain.text.trim().isEmpty ? null : _domain.text.trim(),
    );
  }

  SmbConnection _connection() {
    return SmbConnection(
      id: _editingId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      name: _name.text.trim().isEmpty ? _host.text.trim() : _name.text.trim(),
      host: _host.text.trim(),
      port: int.tryParse(_port.text.trim()) ?? 445,
      shareName: _share.text.trim(),
      folderPath: _folder.text.trim().isEmpty ? '/' : _folder.text.trim(),
      anonymous: _anonymous,
      username: _username.text.trim().isEmpty ? null : _username.text.trim(),
      passwordRef: _password.text.isEmpty ? null : _password.text,
      domain: _domain.text.trim().isEmpty ? null : _domain.text.trim(),
      lastConnectedAt: null,
      lastScanAt: null,
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.label,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        enabled: enabled,
        obscureText: obscureText,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}

class _ConnectionForm extends StatelessWidget {
  const _ConnectionForm({
    required this.name,
    required this.host,
    required this.port,
    required this.username,
    required this.password,
    required this.domain,
    required this.share,
    required this.folder,
    required this.anonymous,
    required this.onAnonymousChanged,
  });

  final TextEditingController name;
  final TextEditingController host;
  final TextEditingController port;
  final TextEditingController username;
  final TextEditingController password;
  final TextEditingController domain;
  final TextEditingController share;
  final TextEditingController folder;
  final bool anonymous;
  final ValueChanged<bool> onAnonymousChanged;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final left = Column(
          children: [
            _Field(controller: name, label: '名称'),
            _Field(controller: host, label: 'Host / IP'),
            _Field(
              controller: port,
              label: '端口',
              keyboardType: TextInputType.number,
            ),
            _SwitchField(
              label: '匿名访问',
              value: anonymous,
              onChanged: onAnonymousChanged,
            ),
            const _RiskNote(),
          ],
        );
        final right = Column(
          children: [
            _Field(controller: username, label: '用户名', enabled: !anonymous),
            _Field(
              controller: password,
              label: '密码',
              enabled: !anonymous,
              obscureText: true,
            ),
            _Field(controller: domain, label: 'Domain，可空'),
            _Field(controller: share, label: 'Share Name'),
            _Field(controller: folder, label: 'Folder Path'),
          ],
        );

        if (constraints.maxWidth < 560) {
          return Column(children: [left, const SizedBox(height: 12), right]);
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: left),
            const SizedBox(width: 18),
            Expanded(child: right),
          ],
        );
      },
    );
  }
}

class _SwitchField extends StatelessWidget {
  const _SwitchField({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: SizedBox(
        height: 48,
        child: Row(
          children: [
            Expanded(
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 12),
            Switch(value: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _RiskNote extends StatelessWidget {
  const _RiskNote();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.errorContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text('MVP 风险：密码安全存储尚未完成，后续需接 Hive 加密 box 或 secure storage。'),
      ),
    );
  }
}
