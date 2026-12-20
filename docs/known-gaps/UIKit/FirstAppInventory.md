<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: UIKit/FirstAppInventory

The area is now judged on the Nashi target. The filtered judge reported 95/101 PASS
and six TRAP results. These six public witnesses read declaration-only constants at
runtime, although their oracle goldens record only `compiles: true`:

- `compile_UIApplication_OpenExternalURLOptionsKey_eventAttribution`
- `compile_UIApplication_OpenExternalURLOptionsKey_universalLinksOnly`
- `compile_UISceneSession_Role_windowApplication`
- `compile_UIWindow_Level_alert`
- `compile_UIWindow_Level_normal`
- `compile_UIWindow_Level_statusBar`

They need an uncalled, typed closure for each read to witness the declaration without
executing its `nashiUnimplemented` body. The runtime values wait for the owning areas,
which must record their raw values before implementing them. The probes remain public
and unedited.
