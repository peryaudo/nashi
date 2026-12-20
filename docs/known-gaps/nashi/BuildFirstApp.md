<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: nashi/BuildFirstApp

The initial application build reached `CountriesListView.swift` and failed
because `NavigationPath.isEmpty` was missing from the API inventory. The
follow-up oracle run covers this member, and all three new public probes pass.
`nashi build apps/clean-architecture-swiftui/src` now exits 0 and publishes
`CountriesSwiftUI.app/CountriesSwiftUI`, the generated Info.plist, the app icon
resources and localizations. The pinned app and dependency remain unmodified.

The first-app report still includes the macOS-only `CGFloat.init(_: Float80)`
overload in its iOS coverage aggregation, producing a partial declaration row
for `CGFloat.init(_:)`. The required report-generator correction is documented in
[CGFloat](../../spec/Foundation/CGFloat.md#first-app-report-coverage). Workers
may change `tools/` only in a harness item.

Both Debug and Release builds now succeed, and their generated Info.plist files
contain the scene manifest. The launch-screen generation, indirect input and
iPad/iPhone orientation build settings emit unsupported-setting warnings. Their
metadata generation is outside the currently supported Xcode setting subset.

The `FirstApp/Compiles` item independently restored the pinned app and its
dependencies with `tools/clone-apps clean-architecture-swiftui` (exit 0, app
revision `9eca97b8cfff96a14084b564b1fefd949c93d232`). In that item worktree,
`./nashi build apps/clean-architecture-swiftui/src` exited 0 and produced
`apps/clean-architecture-swiftui/src/.build/nashi/debug/CountriesSwiftUI.app/CountriesSwiftUI`.
The file passed `test -x`. The build emitted the four unsupported-setting
warnings described above and Swift compiler warnings.
