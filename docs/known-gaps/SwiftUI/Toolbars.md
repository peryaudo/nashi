<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps of SwiftUI/Toolbars

Spec memo: [docs/spec/SwiftUI/Toolbars.md](../../spec/SwiftUI/Toolbars.md). What is listed here is not implemented. What has no declaration fails to
compile on the target.

## Left out by the item's goal, not declared

- Placements: `topBarPinnedTrailing`, `bottomOrnament`, `accessoryBar(id:)`, `init(id:)`, `title`, `subtitle`, `largeTitle`, `largeSubtitle`.
- Content: `ToolbarItem` with an id, `ToolbarItemGroup.init(placement:content:label:)`, `ToolbarSpacer`, `DefaultToolbarItem`, `ToolbarTitleMenu`,
  `ToolbarOverflowMenu`, `CustomizableToolbarContent`, custom `ToolbarContent` types beyond what the existing protocol allows, `EmptyView` and
  `ForEach` as toolbar content, and the modifiers of `ToolbarContent` (`sharedBackgroundVisibility(_:)`, `hidden(_:)` among them).
- Builder: `buildEither` (`if`/`else` and `switch` among toolbar items do not compile) and `buildLimitedAvailability`. `buildEither` returns
  `_ConditionalContent` with its own conformances, which the target does not declare.
- Modifiers: `toolbar(id:content:)`, `toolbar(removing:)`, `toolbarItemHidden(_:)`, `toolbarVisibility(_:for:)`,
  `toolbarBackgroundVisibility(_:for:)`, `toolbarColorScheme(_:for:)`, `toolbarForegroundStyle(_:for:)`, `toolbarRole(_:)`,
  `toolbarTitleDisplayMode(_:)`, `toolbarTitleAlignment(_:)`, `toolbarTitleMenu(content:)`, `toolbarOverflowMenu(content:)`, the minimization and
  vertical behaviors, `navigationBarHidden(_:)`, `navigationBarBackButtonHidden(_:)`, `navigationBarItems`, `navigationBarTitle(_:displayMode:)`.
- Bars: `ToolbarPlacement.accessoryBar(id:)`, `bottomOrnament`, `windowToolbar`, `statusBar`, `init(id:)`.
- The overflow of items that do not fit.

## Drawing

- The glass of bars and groups (ADR-0301).

## Probes that wait for another area

- `SwiftUI/Toolbars/keyboard_item_with_focus` focuses a `TextField` through `@FocusState`. The target declares neither, so the probe does not build
  there until a text input area declares them. No other view the target has brings up a SwiftUI keyboard toolbar.
