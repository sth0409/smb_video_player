import 'package:flutter/material.dart';

import '../features/browser/browser_page.dart';
import '../features/library/library_page.dart';
import '../features/network/network_page.dart';
import '../features/player/player_page.dart';
import '../features/playlist/playlist_page.dart';
import 'app_scope.dart';

class SmbVideoPlayerApp extends StatefulWidget {
  const SmbVideoPlayerApp({super.key});

  @override
  State<SmbVideoPlayerApp> createState() => _SmbVideoPlayerAppState();
}

class _SmbVideoPlayerAppState extends State<SmbVideoPlayerApp> {
  late final AppState appState = AppState();

  @override
  void dispose() {
    appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      appState: appState,
      child: MaterialApp(
        title: 'SMB Video Player',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2AA198),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF101418),
          cardTheme: const CardThemeData(
            margin: EdgeInsets.zero,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
            ),
          ),
        ),
        home: const LandscapeGuard(child: AppShell()),
      ),
    );
  }
}

class LandscapeGuard extends StatelessWidget {
  const LandscapeGuard({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    if (size.width < size.height) {
      return const Scaffold(body: Center(child: Text('请横屏使用')));
    }
    return child;
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key});

  static const _items = [
    _NavItem(Icons.router_outlined, 'Network'),
    _NavItem(Icons.folder_open_outlined, 'Browser'),
    _NavItem(Icons.video_library_outlined, 'Library'),
    _NavItem(Icons.playlist_play_outlined, 'Playlist'),
    _NavItem(Icons.smart_display_outlined, 'Player'),
  ];

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return AnimatedBuilder(
      animation: app,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                SizedBox(
                  width: 136,
                  child: _SideNav(
                    items: _items,
                    selectedIndex: app.selectedTab,
                    onSelected: app.openTab,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: _pageFor(app.selectedTab)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _pageFor(int index) {
    return switch (index) {
      0 => const NetworkPage(),
      1 => const BrowserPage(),
      2 => const LibraryPage(),
      3 => const PlaylistPage(),
      _ => const PlayerPage(),
    };
  }
}

class _SideNav extends StatelessWidget {
  const _SideNav({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: 6),
      itemBuilder: (context, index) {
        if (index == 0) {
          return const SizedBox(
            height: 44,
            child: Icon(Icons.connected_tv, size: 28),
          );
        }
        final itemIndex = index - 1;
        final item = items[itemIndex];
        final selected = selectedIndex == itemIndex;
        return Tooltip(
          message: item.label,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: () => onSelected(itemIndex),
            child: Container(
              height: 52,
              decoration: BoxDecoration(
                color: selected
                    ? Theme.of(context).colorScheme.primaryContainer
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  Icon(
                    item.icon,
                    color: selected
                        ? Theme.of(context).colorScheme.onPrimaryContainer
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.label);

  final IconData icon;
  final String label;
}
