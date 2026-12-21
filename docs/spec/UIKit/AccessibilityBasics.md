<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/AccessibilityBasics

Spec memo for the five accessibility properties a view reports — `isAccessibilityElement`, `accessibilityLabel`,
`accessibilityValue`, `accessibilityTraits`, `accessibilityFrame` — and the option set `UIAccessibilityTraits` with its
documented constants, for `UIView`, `UILabel` and the controls Nashi declares, and for the `accessibility` entry of a node
in the session's tree. "Documented behavior" holds own-words summaries of the cited pages. No golden of this area exists
yet: every value question below is open until the oracle records the probes of the area.

## Sources

Read 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `N` for
`https://developer.apple.com/documentation/objectivec/nsobject-swift.class`.

| Tag | Page |
|---|---|
| [protocol] | U/uiaccessibility-protocol (the informal protocol `UIAccessibility`) |
| [forUIKit] | U/accessibility-for-uikit |
| [element] | U/uiaccessibilityelement |
| [isElement] [label] [value] [traits] [frame] | N/isaccessibilityelement, N/accessibilitylabel, N/accessibilityvalue, N/accessibilitytraits, N/accessibilityframe (declarations only, no prose) |
| [e.isElement] [e.label] [e.value] [e.traits] [e.frame] | U/uiaccessibilityelement/isaccessibilityelement, …/accessibilitylabel, …/accessibilityvalue, …/accessibilitytraits, …/accessibilityframe (the same properties, with prose) |
| [T] | U/uiaccessibilitytraits |
| [T.c] | U/uiaccessibilitytraits/`<constant>` for each of the twenty constants |
| [UIAccessibility] | U/uiaccessibility (the namespace of notifications and status queries; read only to place it out of scope) |

Oracle material cited (no golden of this area):

- [recorder] `conformance/ProbeKit/Sources/UIKitSnapshot.swift` and `conformance/ProbeKit/Sources/Snapshot.swift`: the
  recorder that the oracle's host app compiles against the iOS SDK. It writes a node's `accessibility` entry only when the
  view's `isAccessibilityElement` is true, as an object of `label`, `value`, `traits` (`accessibilityTraits.rawValue`) and
  `frame` (`accessibilityFrame` as `[x, y, width, height]`), and an `accessibilityElements` list when the view lists elements.
- [tree] `apps/clean-architecture-swiftui/recorded-trees.json`: the trees the oracle recorded for the first app (a SwiftUI
  app), read 2026-12-20. It is a recording of the app, not of a probe; what it shows is summarized under "Seen in the app's
  recorded tree" and is no oracle answer for a probe of this area.

## Scope

- The five properties, as they read and write on `UIView`, `UILabel`, `UIImageView`, `UIControl`, `UISwitch`, `UISlider`,
  `UISegmentedControl`, `UITextField`, `UISearchTextField`, `UIRefreshControl`, `UISearchBar` and the title labels of
  `UINavigationBar`, in a window of the oracle's host app.
- `UIAccessibilityTraits`: the type, its conformances, `init(rawValue:)`, `rawValue` and the twenty constants.
- The `accessibility` entry of a node in the session's tree request, in the shape [recorder] writes.
- Left out, in `docs/known-gaps/UIKit/AccessibilityBasics.md`: the `UIAccessibility` namespace (notifications, status
  queries, posting), custom actions, containers (`accessibilityElements`, `UIAccessibilityElement`,
  `accessibilityContainer`), the other properties of the informal protocol (hint, identifier, path, activation point,
  language, …), VoiceOver behavior, and SwiftUI's accessibility modifiers.

## Documented behavior

- [protocol] [forUIKit]: the informal protocol carries the information assistive apps read about interface elements.
  Standard UIKit views and controls already implement it and are accessible by default; an app supplies only what is
  specific to it. A custom element that is not a view is represented by a `UIAccessibilityElement` [element].
- [e.isElement]: whether the object is an element an assistive app can reach. The default is false, and true when the
  receiver is a UIKit control.
- [e.label]: a short localized string that names the element without naming its kind ("Save", not "Save button"). Standard
  controls and views derive their label from their title; custom ones must set it.
- [e.value]: a localized string for the element's current value when the label does not already say it — a slider's
  level, a text field's text. A button needs none.
- [e.traits] [T]: a set of traits, each one aspect of behavior, state or use, combined by bitwise or. UIKit gives standard
  controls and views a suitable combination; a custom element should add its own traits to the inherited ones and not
  combine contradictory ones (button with search field).
- [e.frame]: the element's frame in screen coordinates. Objects that inherit from `UIView` provide it by default; an
  element that is not a view must set it.
- [T.c], one line each:
  - `none`: no trait. `button`, `link`, `image`, `searchField`, `keyboardKey`: behaves like that kind of element; `image`
    may be combined with `button` or `link`.
  - `toggleButton` (iOS 17): a button that switches between on, off or mixed; combine with `button` to have it described
    as a switch button.
  - `staticText`: text that cannot change. `header`: a heading dividing content, the page naming a navigation bar's title
    as the example.
  - `tabBar` (iOS 10): an ordered list of tabs; an element with it should answer false to `isAccessibilityElement`.
  - `summaryElement`: summary information shown when the app starts. `selected`: currently selected (a table row, a
    segment). `notEnabled`: not enabled, not responding to interaction.
  - `adjustable` (iOS 4): continuously adjustable, with increment and decrement actions required.
    `allowsDirectInteraction` (iOS 5): touches go to it directly under VoiceOver.
  - `updatesFrequently`: label or value changes too often for notifications; assistive apps poll it.
  - `causesPageTurn` (iOS 5): VoiceOver turns the page after reading it. `playsSound`: plays its own sound on activation.
    `startsMediaSession` (iOS 4): activation starts a media session in which assistive speech is silenced.
  - `supportsZoom` (iOS 17): zoomable, with zoom-in and zoom-out actions required.
- No page gives the raw value of any constant, the raw type, or the default traits, label or value of a particular class.

## Declarations

- [T]: a struct `UIAccessibilityTraits` conforming to `OptionSet`, `SetAlgebra`, `RawRepresentable`,
  `ExpressibleByArrayLiteral`, `Equatable`, `Hashable`, `Sendable`, `SendableMetatype`, `BitwiseCopyable`, `Copyable`,
  `Escapable`. The constants are nonisolated `static let`s; Nashi declares them as static read-only properties, as it does
  for the other option sets of UIKit. `init(rawValue:)` and `rawValue` are not on the type's page; they are the
  requirements of the documented `RawRepresentable`. The raw type is `UInt64`: [recorder] stores
  `accessibilityTraits.rawValue` in a `UInt64` field and the oracle's compiler accepts it.
- [isElement] [label] [value] [traits] [frame]: main-actor, read-write instance properties of `NSObject`: `Bool`,
  `String?`, `String?`, `UIAccessibilityTraits`, `CGRect`. The pages name the platforms without versions, so the entries'
  availability carries no versions.
- **D1.** Nashi declares the five as `open` properties of `UIView`, not of `NSObject`. On Linux `NSObject` comes from
  swift-corelibs-foundation, and a member that Swift adds in an extension cannot be overridden without the Objective-C
  runtime; `UILabel`, the controls and app subclasses (which commonly write `override var accessibilityLabel`) must
  override them. The `api-docs` entries are therefore named `UIView.<property>` and link the `NSObject` page. Reading them
  on an `NSObject` that is not a view does not compile on the target; that is named in the gaps file.
- Every body is `nashiUnimplemented` until the implementation, including `init(rawValue:)` and `rawValue`.

## The `accessibility` entry of a tree node

- [recorder]: a node carries `accessibility` exactly when its view's `isAccessibilityElement` is true at the time of the
  recording. The entry has four members: `label` (string or null), `value` (string or null), `traits` (the raw value as an
  integer), `frame` (`accessibilityFrame` as four numbers). The session's tree request on the target writes the same entry
  under the same condition, from the same five properties; nothing about the entry is computed apart from them.
- `accessibilityElements` (the container's list) is a separate member of the node and belongs to containers, out of scope.

## Seen in the app's recorded tree

What [tree] shows, as material for the probes; none of it settles a value of a probe of this area.

- No node of class `UIView`, `UIImageView` or `UIWindow` carries an `accessibility` entry.
- The `UILabel`s inside the navigation bar that show the inline title and the large title carry one: the label equals the
  text, the value is null, and the traits are either 65536 or 65600 — the two differ by 64. Which bits are `header` and
  `staticText` is open until the constants' raw values are recorded; that the large title of one screen shows 65600 and of
  another 65536 is unexplained.
- Every `UISwitch` carries one: label null, value `"0"` when off and `"1"` when on, traits 9007199254740993, which is
  2^53 + 1: one high bit set beside the lowest bit.
- `UISegmentedControl` carries no `accessibility` entry: it is not itself an element, against the documented default for
  controls. It lists one element per segment, the segment's title as label, an empty string as value, traits 1 or 9, the
  selected segment the 9.
- The frames of the entries agree with the screen positions of the views.

## Open questions (Unspecified: confirm with a probe)

Each is answered by recording the named values for a view placed in a window of the oracle's host app; "in a window"
means added to the root view of the key window and laid out before reading.

- Q1. The raw value of each of the twenty constants, `none` included. The domain has no generating rule: record it whole, in
  one list. Unspecified: confirm with a probe.
- Q2. Defaults of a plain `UIView` in a window: `isAccessibilityElement` (documented false), `accessibilityLabel` (nil or
  a string), `accessibilityValue`, `accessibilityTraits.rawValue` (0 or not), and `accessibilityFrame` — equal to the
  view's frame converted to screen coordinates, or `.zero`, or something else. And the same for a view not in any window:
  is the frame its own frame, `.zero`, or another rectangle? Unspecified: confirm with a probe.
- Q3. `accessibilityFrame` of a view nested two levels deep with offsets, of a view inside a scrolled `UIScrollView`, and
  of a view with a scale transform: screen rectangle of the bounds (transformed bounding box) or not. Unspecified: confirm
  with a probe.
- Q4. Writes on a `UIView`: after setting `accessibilityFrame` to a rectangle and then moving the view, does reading give
  the set rectangle or the moved one? After setting `isAccessibilityElement`, label, value and traits, does each read back
  exactly, and does setting the label back to nil read nil? Unspecified: confirm with a probe.
- Q5. Defaults of a `UILabel` with text "Hello" in a window: `isAccessibilityElement` (true or false), label (the text, or
  nil), value (nil or not), traits (the raw value; whether it is `staticText` alone). With nil text and with an empty
  string: label nil or empty, element true or false. After changing the text: does the label follow? With an explicitly
  set label and then a text change: which wins? With `attributedText`: label is its string or not. Unspecified: confirm
  with a probe.
- Q6. `UILabel` with `isEnabled` false: is `notEnabled` added to its traits? Unspecified: confirm with a probe.
- Q7. Controls in a window, each default and after one change: `UISwitch` off and on (element, label, value, traits),
  `UISlider` at 0.5 (value text, `adjustable`), `UISegmentedControl` with two segments (element true or false; as the tree
  shows false), `UITextField` empty and with text and with a placeholder (label, value, `searchField` or not),
  `UISearchTextField`, `UIRefreshControl`, a bare `UIControl`, `UIImageView` with and without an image, `UISearchBar`.
  Unspecified: confirm with a probe.
- Q8. A control with `isEnabled` false and one with `isSelected` true: are `notEnabled` and `selected` added? Unspecified:
  confirm with a probe.
- Q9. The title labels of a `UINavigationBar` pushed by a `UINavigationController` in the host app, with and without large
  titles: `isAccessibilityElement`, label, traits. The item's goal records that in the host app these labels report
  inactive elements while the app's recorded tree reports active headers; the cause (SwiftUI hosting, a running
  accessibility client in the app's recording, or the time of reading) is open. Unspecified: confirm with probes that
  record the same title labels of a UIKit `UINavigationController` and of a SwiftUI `NavigationStack` hosted in the
  host app's window, each read directly after layout and again after the next run-loop turn; what they cannot separate
  stays open in the gaps file. The target follows the app's recorded tree only by a rule a probe or the
  documentation states.
- Q10. A hidden view and a view with alpha 0 whose `isAccessibilityElement` was set true: does the property still read
  true? (The property, not exposure to VoiceOver.) Unspecified: confirm with a probe.
- Q11. `UIAccessibilityTraits` algebra: `[.button, .selected].rawValue` equals the or of the two raw values; `init(rawValue:)`
  keeps undocumented bits (round-trip of `1 << 53`). Unspecified: confirm with a probe.

## Oracle observation: refresh control setup

The first oracle run of `refresh_state` ended the process when a newly initialized `UIRefreshControl` was added directly
to the ordinary root `UIView`; the exception reported that the refresh control could not find an associated scroll view.
The probe now installs the control through the documented `UIScrollView.refreshControl` property (see
https://developer.apple.com/documentation/uikit/uiscrollview/refreshcontrol), then observes its initial and refreshing
states in the window. The refresh control requires an associated scroll view for this setup; the repaired probe awaits
an oracle answer.

## Probe coverage

The compile probes reference every declaration listed for this area in `api-docs/UIKit.json`. Thirty public behavior
probes cover Q1–Q11 and the tree entry. The first oracle run recorded the compile and behavior probes except `refresh_state`, which was repaired for a fresh run.

| Question | Public probes |
|---|---|
| Q1 | `trait_constants`, `trait_union`, `trait_removal` (all twenty constants) |
| Q2 | `view_defaults` (in the key window and after removal) |
| Q3 | `nested_frame`, `scrolled_frame`, `scaled_frame` |
| Q4 | `view_property_writes`, `frame_override` |
| Q5 | `label_defaults`, `label_empty_text`, `label_text_changes`, `label_attributed_text` |
| Q6 | `label_disabled` |
| Q7 | `switch_state`, `slider_value`, `segmented_selection`, `text_field_contents`, `search_text_contents`, `refresh_state`, `control_state`, `image_view_content`, `search_bar_contents` |
| Q8 | `control_state` |
| Q9 | `navigation_inline`, `navigation_large`, `hosting_navigation_inline`, `hosting_navigation_large` |
| Q10 | `view_visibility` |
| Q11 | `trait_union`, `trait_removal`, `trait_raw_round_trip` |
| Tree entry | `snapshot_accessibility` (the same child before and after deactivation) |

The host-window probes attach their views to the root controller of the key window and remove them before returning.
If the runner starts without a key window, the probe creates a temporary one and tears it down. The control value strings
use the oracle's pinned `en_US_POSIX` locale and UTC time zone (`oracle/ORACLE_ENV.json`); the probes leave the process
settings alone. The title probes attach a child controller for the two layout observations and remove it after reading.
They do not establish whether an accessibility client is active or why the first app's recorded titles differ.

The holdout covers raw-value round trips, view property writes and nil, frame overrides and nesting, label overrides,
switch state changes and text-field contents. The same behaviors are covered in the public set with other inputs.
The protected sources are under `conformance/holdout/`.
