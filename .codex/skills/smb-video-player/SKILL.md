# SMB Video Player Project Constraints

Use this skill whenever changing this Flutter SMB video player project.

## Hard UI Constraints

- The app is Android-first and must remain full-app landscape-only.
- Do not design any page as portrait-first. Network, connection editing, browser, library, playlist, and player screens must all be landscape layouts.
- Keep `SystemChrome.setPreferredOrientations` locked to `DeviceOrientation.landscapeLeft` and `DeviceOrientation.landscapeRight` unless the user explicitly asks to change the product direction.
- Treat short landscape screens as normal. A landscape device may have limited height, so navigation and dense panels must not overflow vertically.
- Prefer scrollable or compact side navigation over `NavigationRail` when five or more destinations can exceed available landscape height.
- Connection forms should use two columns when there is enough width, but must collapse or scroll gracefully under narrow landscape constraints.
- Avoid `SwitchListTile` or unconstrained `ListTile.trailing` inside narrow columns; use fixed-size trailing widgets or custom rows instead.
- Buttons in constrained toolbars should use `Wrap`, menus, or icon buttons so text never overflows on short/narrow landscape screens.

## Product Constraints

- Do not introduce Riverpod or Bloc.
- Keep Hive as the local storage layer.
- Keep `media_kit` as the playback engine.
- Keep SMB access on Android Kotlin through SMBJ plus the local HTTP Range proxy.
- Do not merge `shareName` and `folderPath` into one ambiguous path field.
- Do not implement SMB playback by downloading whole videos before playback.
- HTTP proxy playback must preserve Range support for seek and resume.
