<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: SwiftUI/NavigationStack

The behavior this area covers is in [the memo](../../spec/SwiftUI/NavigationStack.md). The following is not covered. Unless marked "declared", the name has no
declaration on the target. "Declared" here means that it traps when used. Pages read 2026-12-20: those in the memo's table, under
https://developer.apple.com/documentation/swiftui, whose topic lists name the rest.

## Not verified against the oracle

No probe can deliver a touch in the oracle's host app ([TouchEvents](../../spec/UIKit/TouchEvents.md)). These follow the documentation alone, and unit tests on the target are to show them. They are never reported as matching.

- Pushing by a tap on a `NavigationLink`, by value and by destination, with the write to the bound path.
- A tap on a link that is disabled by a `nil` value, or that finds no destination.
- Popping by a tap on the back button, with the write to the bound path.
- Views pushed by destination over views pushed by value, and their removal when a value is pushed.

## Left out by the item's goal

- Split views: `NavigationSplitView` with its style, column, width and visibility modifiers and types; `NavigationLink.isDetailLink(_:)`; links that change the selection of a list in a leading column.
- Toolbar placements beyond the default: every member of `ToolbarItemPlacement` except `automatic`, that is `principal`, `status`, the ones for actions, `navigation`, `topBarLeading`, `topBarTrailing`,
  `topBarPinnedTrailing`, `bottomBar`, `bottomOrnament`, `keyboard`, `accessoryBar(id:)`, the titles and subtitles, `navigationBarLeading`, `navigationBarTrailing` and `init(id:)`.
- State restoration: `NavigationPath.codable`, `NavigationPath.CodableRepresentation` and the initializer from it. A path keeps no record of which elements are `Codable`.

## Not named by the goal

- Other ways to push: `navigationDestination(isPresented:destination:)`, `navigationDestination(item:destination:)`, and the deprecated initializers of `NavigationLink` with `isActive:`, or with `tag:` and `selection:`, and those for WatchKit.
- `NavigationLink` with a `LocalizedStringResource` as title, and the deprecated `init(_:destination:)` with a view in place of a closure.
- `EnvironmentValues.dismiss` with `DismissAction`, and `isPresented`.
- `NavigationView`, `navigationViewStyle(_:)` (declared), `StackNavigationViewStyle` (declared), `NavigationViewStyle` and its other styles. The backlog item `SwiftUI/NavigationView` has them.
- The bar: `navigationBarTitleDisplayMode(_:)`, `navigationBarBackButtonHidden(_:)`, `navigationBarHidden(_:)`, `navigationBarItems`, `navigationBarTitle(_:displayMode:)`, `NavigationBarItem`, `toolbarTitleDisplayMode(_:)`, `navigationSubtitle(_:)`,
  `navigationDocument(_:)`, the title menu, `toolbarRole(_:)`, and the visibility, background and color scheme of a toolbar.
- `navigationTitle(_:)` and `navigationBarTitle(_:)` with a `Text`, a `LocalizedStringResource` or a binding, and `navigationTitle(_:)` with an actions closure.
- `toolbar(content:)` whose content is plain views without a `ToolbarItem`, `toolbar(id:content:)`, `toolbar(removing:)`.
- Other toolbar content: `ToolbarItemGroup`, `ToolbarItem` with an id, `ToolbarSpacer`, `DefaultToolbarItem`, `ToolbarTitleMenu`, `ToolbarOverflowMenu`, `CustomizableToolbarContent`, and the modifiers of `ToolbarContent`. Two or more items in one
  `toolbar` closure and an `if` in it need `buildBlock` with two to ten parameters, `buildIf`, `buildEither` and `buildLimitedAvailability` of `ToolbarContentBuilder`.
- The overflow of toolbar items that do not fit.

The entries of the types named here that exist are under `SwiftUI/<Type>`, which are not target areas, with `membersTranscribed` false. What is missing stays so until these areas are queued.

## The bar's look and its transitions

- The swipe back, the menu of a long press on the back button, the large title that moves into the bar while the content scrolls, and custom transitions (`navigationTransition(_:)`).
- The frames during a push or a pop. Probes record the state at rest.
- The glass of the bar and of its items, and the back indicator, as in [UINavigationController](../UIKit/UINavigationController.md).

## Beyond the bound of the item

These get at most the probes that the first review round holds, and those may fail on the target with their goldens unchanged. None is recorded yet.

- Feedback that does not come to rest: a binding that refuses or changes what the stack writes, a destination that changes the path whenever it appears, a title that follows a measured frame.
- Non-finite and degenerate input: a stack in a frame of zero size or inside another stack, a toolbar item of zero, negative or infinite size, very long paths, and elements whose `Hashable` conformance is inconsistent.
