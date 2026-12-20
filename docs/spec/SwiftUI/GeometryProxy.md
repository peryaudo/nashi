<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/GeometryProxy

Partial specification for the member used by [NavigationStack](NavigationStack.md). GeometryProxy remains an area whose members are partially transcribed.

## Safe area insets

The official [safeAreaInsets property](https://developer.apple.com/documentation/swiftui/geometryproxy/safeareainsets), fetched 2026-12-20, declares `var safeAreaInsets: EdgeInsets { get }`, available from iOS 13. The property describes the safe area margins of the container measured by the proxy. It returns the top, leading, bottom and trailing distances as `EdgeInsets`.

The public NavigationStack oracle recordings measure those four fields in that order, through a background `GeometryReader`:

| Probe | Measured content | Insets (points) |
|---|---|---|
| `untitled_flexible` | root | 62, 0, 34, 0 |
| `titled_flexible` | root | 168, 0, 34, 0 |
| `safe_area_ignored` | root | 0, 0, 0, 0 |
| `bounded_stack` | root | 116, 0, 0, 0 |
| `fixed_content` | root | 0, 0, 0, 0 |
| `push_pop_repeat` | fixed-size pushed content | 0, 0, 0, 0 |
| `toolbar_titled` | fixed-size toolbar content | 0, 0, 0, 0 |

Thus the measured container matters. Within the recorded flexible titled root the top inset includes the large navigation bar and status area. A bounded stack can have a different top inset and no bottom inset, while the fixed-size content and ignored-safe-area examples have all four distances zero. These observations establish the navigation cases; general geometry outside them remains open.

The declaration has a compile witness in `SwiftUI/NavigationStack/compile_geometry_proxy_insets`.

The target derives these distances from the hosting or navigation container’s safe region for the edges the measured frame meets. A frame expanded through the safe area does not inherit the margins on those expanded edges. Other geometry configurations remain outside the recorded cases.
