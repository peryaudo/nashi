<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/TabView

Spec memo for `TabView` on iPhone: tabs written with `Tab`, the selection, the tab's label and badge, and the older form with `tabItem(_:)` and `tag(_:includeOptional:)`.
The parts left out are in [the gaps file](../../known-gaps/SwiftUI/TabView.md). Evaluation and identity are in [ViewCore](ViewCore.md) and [Updates](Updates.md), size and place in [Layout](Layout.md).

## Scope

What must match: which tab content is built and shown, the `body` counts, `onAppear` and `onDisappear` around a change of the selection, the binding writes, the frames of the content and of the bar,
what a tap on an item does, and the bar's entries for accessibility. The bar only has to look plausible (ADR-0301). At most 60 public probes.

## Sources

Fetched 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`. S stands for
`https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [tabview] | S/tabview, with S/tabview/init(content:), S/tabview/init(selection:content:) and their variant pages |
| [tab] | S/tab and its initializer pages |
| [content] | S/tabcontent and its member pages, S/tabcontentbuilder and its member pages |
| [item] | S/view/tabitem(_:) |
| [badge] | S/view/badge(_:) and its variant pages |
| [tabbadge] | S/tabcontent/badge(_:) and its variant pages |
| [tag] | S/view/tag(_:includeoptional:) |
| [guide] | S/enhancing-your-app-content-with-tab-navigation |

The pages describe a later SDK than the pinned oracle (iOS 26.2): they write `ContentBuilder` where the declarations here keep `@ViewBuilder`.

## Documented behavior

- D1. A tab view switches between several child views through controls that the user operates [tabview].
- D2. With a selection binding, each tab has a value, the values are unique and of one type, and the binding's value matches a tab's value. When the user selects a tab, the tab view writes that
  tab's value to the binding [tabview, init(selection:content:)].
- D3. `Tab` holds the content of one tab and its item. The item is given by a label closure, by a title with a system symbol name (`systemImage:`), by a title with an image name of the app
  (`image:`), or is empty [tab]. Titles are a `LocalizedStringKey` or a string.
- D4. `Tab(value:...)` with an optional selection type takes a non-optional value (`Value == V?`) [tab].
- D5. `tabItem(_:)` sets the bar item of the view it modifies [item]. It is marked deprecated in a later system version than the oracle's.
- D6. `tag(_:includeOptional:)` gives a view a value that a selecting container can match, for the type `V` and, unless switched off, for `V?` [tag].
- D7. A badge shows a short piece of extra information on a tab. A count of zero hides it [badge, tabbadge]; the `View` forms also hide it for `nil` [badge]. A title or string makes a `Text`.
  Styling of that `Text` has no effect in a tab view [badge].
- D8. For symbol images the outline variant is given, and the bar picks the filled variant by itself [guide].
- D9. On iPhone the tab bar is at the bottom of the screen; on iPad with iPadOS 18 it floats at the top [guide]. The iPad bar is out of scope.
- D10. No page gives the bar's size, the frame or safe area of the content, which contents are kept alive, the order of appearance events, or the accessibility entries.

## Declarations

All are in `Sources/SwiftUI/TabView.swift` and trap. The entries are in `api-docs/SwiftUI.json` under `SwiftUI/TabView`, the `View` members under `SwiftUI/View` like other members of `View`.

- `TabView` with four initializers: `content:` with views or with `TabContent`, `selection:content:` with a `Binding<SelectionValue>` and `TabContent`, and with an optional binding and views.
- `Tab`, `DefaultTabLabel`, `TabContent`, `TabContentBuilder` (`buildExpression` and `buildBlock` of 1 to 10 parts) and `TabContentBuilder.Content`; the `Tab` initializers without a role and without a `LocalizedStringResource`.
- `badge(_:)` on `TabContent` and on `View` for a count, a `Text`, a localized key and a string; `View.tabItem(_:)`.
- Our choices where the pages give nothing, each changeable after a probe: `Tab.body` is of the tab's own type; the initializers without a value have no constraint on `Value` beyond `Hashable`.

The view-content `init(content:)` has `SelectionValue == Int`: its page shows no constraint, and the oracle's compiler refused `TabView<Never, Color>` for it (its `TabContent` sibling has `Never`).

## How to observe

- Host the `TabView` as the root of a hosting controller in a visible window of the screen's size, as the NavigationStack probes do. Disable animations and wait for rest before every record.
- Steps: mount; change the selection from code through a `Binding(get:set:)` over a probe object that records every write; tap an item; return to the first tab. A tap goes through the session as in
  other behavior probes. Record after each step.
- One shared journal: binding writes, `onAppear` and `onDisappear` of each tab's content, `body` counts of the owner, of each content and of each label closure.
- Frames: a `GeometryReader` behind a flexible `Color` and behind a fixed one (100 by 60) in each tab, with `safeAreaInsets`; global coordinates.
- Bar: the window tree by public UIKit API (public class names only) and the session's accessibility tree with labels, values, traits and frames.
- Labels: draw images with `UIGraphicsImageRenderer` and pass them as `Image(uiImage:)`; text in content uses a test font. The bar's own titles use the system font, so keep their widths out of
  exact comparisons unless the probe is under the rules of `SwiftUI/SystemFont`.

## Unspecified: confirm with a probe

### Mounting and selection

- M1. At mount: whether only the selected tab's content has its `body` run and `onAppear` called, or all tabs'. Whether label closures run for all.
- M2. On a change of selection: whether the new content is built only now; the order of the old content's `onDisappear`, the new one's `onAppear` and the binding write (tap) — every order is possible.
- M3. On returning to a shown tab: whether its `@State` is kept, whether `onAppear` runs again, and whether its `body` runs again (yes or no each).
- M4. Whether a change of the binding by code and a tap give the same events; and whether a tap on the selected item writes the binding (0 or 1 writes) or calls any event.
- M5. A binding value that no tab has, at mount and after a change: which content shows (first, previous, none) and whether the binding is written.
- M6. Without a selection binding: which tab shows first, and that a tap switches.
- M7. A constant binding that ignores writes: whether a tap still switches the shown content.
- M8. A state change that reaches the content of a hidden tab: whether its `body` runs while hidden, on the next show, or at once.
- M9. The older form: tags of the selection type against `tag` on the view; a view without `tag`; a view without `tabItem` (empty item in the bar or no item); order of `tag`, `tabItem` and `badge`; an optional binding with `nil`.
- M10. A tab's title, label or badge that changes while the view is shown: whether the bar follows without rebuilding contents.

### Geometry and hierarchy

- G1. The global frame and `safeAreaInsets` of a flexible color and of a fixed color in the content, with and without `ignoresSafeArea()`: whether the content reaches the screen's bottom and what the
  bottom inset is (the home indicator's 34, the bar's height plus it, or another value).
- G2. The bar's frame, the frames of its items for 1, 2, 3 and 5 tabs, and the public classes in the window tree (whether a `UITabBarController` child is visible).
- G3. Items with title only, image only, both, and neither; whether a large image is scaled and to which size; whether an image is tinted as a template or keeps its colors.
- G4. A navigation stack inside a tab: frames of its bar and content, and whether each tab keeps its own path.

### Badge

- B1. Count 0, 1, 100, a negative count; an empty string; `nil` in the `View` forms: whether a badge exists, and its text.
- B2. The badge of a `Tab` against the `View` form on a `tabItem` view and on a `Tab`'s content: whether each reaches the item.
- B3. Where a badge shows in the accessibility entry: in the value, in the label, or as its own node; its frame.

### Accessibility and tap

- A1. The entries of the bar: number of nodes, their order, labels (title, or image's name, or empty), traits (button, selected), values and frames; whether a container node holds them; whether hidden tabs' contents are absent.
- A2. A tap inside an item and in the gaps between items: which selects.

### Types

- T1. The printed type of a `TabView` built without a selection (`SelectionValue` `Never`, `Int` or another) and of one with `tabItem` views, for the compile probe.

### Drawing

The bar is drawn plausibly; sample points can record its background and the colors of the selected and unselected items in the light and the dark style. These serve as a guide and need no exact match (ADR-0301).

## Oracle answers

- T1: without a selection, `SelectionValue` is `Never` for `Tab` content and `Int` for views with `tabItem` (`unbound_selection_type`; the compiler's diagnostic on `compile_tab_view_forms`).
- A1: under the probe host, a walk of the window's views found no accessibility element in any TabView probe, so the probes say nothing of the bar's entries. The host is no accessibility client.
- A2, and the tap of M4, M6 and M7: not observed. With no element to activate, every `Matches` record is 0 and no tap happened.

The other points are answered by the public goldens of the area.

## Probe coverage

The public probes are under `conformance/probes/SwiftUI/TabView/` (59). The holdout set covers the same behaviors with other inputs.

| Points | Public probes |
|---|---|
| Declarations | `compile_*` |
| M1–M3 | `mounted_*`, `selection_change_events`, `return_keeps_state`, `visit_three_tabs` |
| M4, M7 | none for a tap (see below) |
| M5, M6 | `missing_value_*`, `unbound_activate` |
| M8, M10 | `hidden_tab_*`, `title_changes_shown`, `badge_changes_shown` |
| M9 | `old_form_*`, `optional_value_tabs`, `string_values` |
| G1, G2 | `content_*`, `bar_*`, `host_child_controllers` |
| G3, G4 | `item_*`, `navigation_*` |
| B1–B3 | `badge_*` |
| A1, A2 | none (see below) |
| T1, drawing | `unbound_selection_type`, `title_colors_*` |

How the probes observe, within what "How to observe" allows:

- No public call delivers a touch. The `activate_*` probes and others call `accessibilityActivate()` on the element that carries the item's label, but found no such element, so they observe no tap. A tap and the entries for accessibility need tests of the target's own, or a recording under an accessibility client.
- The bar is read as the labels and image views below the window (the contents draw neither) and as the accessibility elements of the views; no tree snapshot is taken, and no pixel of the bar is sampled.
