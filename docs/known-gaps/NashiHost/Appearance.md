<!-- SPDX-License-Identifier: Apache-2.0 -->
# NashiHost/Appearance

`nashi run --appearance` and `nashi set appearance` are in
[SessionRequests](../../spec/NashiHost/SessionRequests.md#appearance). The area has no probes of its own.

## Open

- `traitCollectionDidChange(_:)` and `registerForTraitChanges` have no entry in `api-docs` and are not declared, so no
  trait-change call of an app reaches it beyond the drawing, layout and tint methods.
- `UIViewController.traitCollection` is not declared: its `api-docs` entry, in the target area
  `UIKit/UIViewController`, waits for a compile probe. An app reads the traits of the controller's view instead.
- `UIScreen.traitCollection` is declared with no compile probe yet.
- `UIViewController.overrideUserInterfaceStyle` is not declared, and the `UIUserInterfaceStyle` key of `Info.plist` is
  not read: only a view or a window keeps a style of its own.
- No golden records a dark device. The look of Nashi's own status bar and keyboard in dark is its own (ADR-0301).
- `nashi relaunch` does not exist; when it does it has to keep the appearance.
