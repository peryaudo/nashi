<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/AccessibilityBasics

Spec memo for the five accessibility properties a view reports — `isAccessibilityElement`, `accessibilityLabel`,
`accessibilityValue`, `accessibilityTraits`, `accessibilityFrame` — and the option set `UIAccessibilityTraits` with its
documented constants, for `UIView`, `UILabel` and the controls Nashi declares, and for the `accessibility` entry of a node
in the session's tree. "Documented behavior" holds own-words summaries of the cited pages. The host-window goldens settle the reported defaults and writes below.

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

Oracle material cited:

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
- **D1** (replaced 2026-12-25 by [ObjectAccessibility](ObjectAccessibility.md): the members are declared on `NSObject`
  and `UIView` overrides them). Nashi declared the five as `open` properties of `UIView`, not of `NSObject`. On Linux `NSObject` comes from
  swift-corelibs-foundation, and a member that Swift adds in an extension cannot be overridden without the Objective-C
  runtime; `UILabel`, the controls and app subclasses (which commonly write `override var accessibilityLabel`) must
  override them. The `api-docs` entries are therefore named `UIView.<property>` and link the `NSObject` page. Reading them
  on an `NSObject` that is not a view does not compile on the target; that is named in the gaps file.
- `accessibilityElements` (`[Any]?`, read-write; iOS 8.0), `accessibilityElementCount()` (returns `Int`) and `accessibilityElement(at:)` (returns `Any?`) are documented on `NSObject` too
  (N/accessibilityelements, N/accessibilityelementcount(), N/accessibilityelement(at:), read 2026-12-22). `api-docs` names them on `UIView` in the D1 form. What a new view answers is recorded by the
  accessibility probes of `SwiftUI/Sheet`; other container behavior stays out of scope. Their goldens record no list, a count of 0 and no element at index 0 for a new view. The target answers so for every view that
  has no elements of its own. It keeps a written list and answers the container members of a view given one
  from it while a session serves it ([ObjectAccessibility](ObjectAccessibility.md)), and ends the process on those of a view that lists its own
  elements (the segmented control under a session).
- The implementation keeps explicit writes, and reads the values of "Under an accessibility client" or the
  host-window defaults for a property the app has not written.

## The `accessibility` entry of a tree node

- [recorder]: a node carries `accessibility` exactly when its view's `isAccessibilityElement` is true at the time of the
  recording. The entry has four members: `label` (string or null), `value` (string or null), `traits` (the raw value as an
  integer), `frame` (`accessibilityFrame` as four numbers). The session's tree request on the target writes the same entry
  under the same condition, from the same five properties; nothing about the entry is computed apart from them.
- `accessibilityElements` (the container's list) is a separate member of the node. The members that declare containers are out of
  scope; the session tree writes the list only for the segmented control of a SwiftUI `Picker`
  ([FormControls](../SwiftUI/FormControls.md)).

## Seen in the app's recorded tree

What [tree] shows, as material for the probes; none of it settles a value of a probe of this area.

- No node of class `UIView`, `UIImageView` or `UIWindow` carries an `accessibility` entry.
- The `UILabel`s inside the navigation bar that show the inline title and the large title carry one: the label equals the
  text, the value is null, and the traits are either 65536 or 65600. Q1 identifies these as `header` and the union of
  `header` with `staticText`. The condition that adds `staticText` to some large titles remains unresolved.
- Every `UISwitch` carries one: label null, value `"0"` when off and `"1"` when on, traits 9007199254740993, which is
  2^53 + 1: one high bit set beside the lowest bit.
- `UISegmentedControl` carries no `accessibility` entry: it is not itself an element, against the documented default for
  controls. It lists one element per segment, the segment's title as label, an empty string as value, traits 1 or 9, the
  selected segment the 9.
- The frames of the entries agree with the screen positions of the views.
- Private-class nodes also carry entries for search, navigation back and individual segments. Their observed paths
  and fields, along with the title and switch entries, are listed in the known-gaps memo. The recorded tree does
  not establish what activates those properties.

## Host-window oracle answers

- Q1: `trait_constants` records all twenty raw values in declaration order: 0, 1, 2, 4, 1024, 9007199254740992,
  32, 64, 65536, 32768, 128, 8, 256, 4096, 8192, 512, 16384, 16, 2048, 70368744177664.
  In particular the recorded switch bit is `toggleButton` and the two title bits are `header` and `staticText`.
- Q2: `view_defaults` records false, nil, nil, zero traits and a zero frame, including the detached frame.
- Q3: `nested_frame`, `scrolled_frame` and `scaled_frame` all record zero frames. The host-window observations
  differ from the documented automatic screen frame.
- Q4: `view_property_writes` records explicit values, including clearing the strings and traits. `frame_override`
  records the assigned frame unchanged after a move.
- Q5: `label_defaults`, `label_empty_text`, `label_attributed_text` and `label_text_changes` record false, nil label,
  nil value, zero traits and zero frame where read. The explicit label survives a text change and nil clears it.
  The host-window observations differ from the documented derivation of labels from titles.
- Q6: `label_disabled` records zero traits in both enabled states.
- Q7–Q8: `switch_state`, `slider_value`, `segmented_selection`, `text_field_contents`, `search_text_contents`,
  `refresh_state`, `control_state`, `image_view_content` and `search_bar_contents` record false, nil strings,
  zero traits and zero frames throughout. The documented default for controls differs from these observations.
- Q9: `navigation_inline`, `navigation_large`, `hosting_navigation_inline` and `hosting_navigation_large` record
  inactive labels with nil labels and zero traits at both observation times. Inline has one matching label and
  large has two. The cause of the discrepancy with the recorded app tree remains open.
- Q10: `view_visibility` records true after writing true, hiding the view, and making it transparent.
- Q11: `trait_union`, `trait_removal` and `trait_raw_round_trip` record set algebra and raw-bit preservation.
- `snapshot_accessibility` records the four explicitly assigned accessibility fields while active and omits the
  entry after deactivation. The target ProbeKit recorder and the session tree provider both serialize these properties.
- The setup of `refresh_state` uses the documented refresh state transitions summarized in
  `docs/spec/SwiftUI/SearchableField.md`. `search_bar_contents` writes the documented `UISearchBar.text` property.
  The probes do not observe refresh indicator geometry or search bar text editing. A search bar text write
  is forwarded to its search text field; the bar getter remains unimplemented pending observations of its initial
  value and the relationship between bar and field reads.

## Under an accessibility client

`Tests/AccessibilitySessionApp` was recorded twice from one source: [launch]
(`src/recorded-launch.json`, a launch nothing drives) and [runner] (`recorded-trees.json`, the scenario runner's tree
and the app's own log under it).

- [launch] reads false, nil, nil, traits 0 and a zero frame on every sample, as the host window does.
- [runner] reads the values below from the same public properties, in the first sample already. An entry is in the tree
  exactly on the samples that read `isAccessibilityElement` true.

| Sample | Element | Label | Value | Traits | Frame |
|---|---|---|---|---|---|
| `UILabel` "Ordinary label" | true | the text | nil | 64 (`staticText`) | on screen |
| `UILabel` with empty text | false | `""` | nil | 64 | on screen |
| plain `UIView` | false | nil | nil | 0 | on screen |
| `UIImageView` without image | false | nil | nil | 4 (`image`) | on screen |
| `UISwitch`, on | true | nil | `"1"` | 9007199254740993 (`button`, `toggleButton`) | on screen |
| `UISlider` at 0.25 of 0...1 | true | nil | `"25%"` | 4096 (`adjustable`) | on screen |
| title labels of the three navigation bars | true | the text | nil | 65536 (`header`) | on screen |

The frame is the view's bounds in screen coordinates, also for the inline title in its transparent container. The
inline title, and the small title of a large-title bar, read 64 in the first sample and 65536 in the next; a large
title reads 65536 from the first. The switches of [tree] read `"0"` when off.

**D2.** While a session serves the app (`NASHI_SESSION_DIRECTORY`), a property the app has not written reads the value
above; without a session it reads the host-window default. A navigation title reads its settled traits at once. An
app launched by `nashi run` without a driving client therefore differs from [launch].

The hosted search field draws the prompt and the query in one label. It reads element while it shows the prompt and
not while it shows a query: [tree] holds a "Search" entry with traits 64 on the prompt at launch, and in the search
step only the field's entry (value "Canada"), "Clear text" and "Close".

The `UISlider` a SwiftUI `Slider` hosts is no element: [tree] holds no entry on it at `0/0/0/3/0` in any step, nor at
`1/1/1/0/0/3/0` in the flag step, while the switches beside it carry one. That slider is 10 points wide under a
transparent wrapper; no recording separates those conditions from the hosting.

**Search fields.** The accessibility entry of a search field in the recorded trees of
`apps/clean-architecture-swiftui` (prompt "Search"), on the text field's own node with the field's frame:

| State | Label | Value | Traits |
|---|---|---|---|
| empty, not editing ([launch] step) | "Search" | the placeholder "Search" | 263168 |
| editing with text ([search] and [back] steps) | "Search" | the text "Canada" | 2360320 |

263168 is `searchField` (1024) with bit 18, which no public constant names; 2360320 adds bit 21. The text field of
`Tests/KeyboardSafeAreaApp` reads bit 18 at rest and bits 18 and 21 while focused, with its placeholder as value,
so bit 21 goes with editing and not with text.

**D3.** Under a session a `UISearchTextField` is an element with label "Search", the text as value, or the
placeholder while the text is empty, bit 18 and `searchField`, and bit 21 while it is first responder.

## Not probed

Under an accessibility client, each of these needs another standalone recording of the five properties:

- A slider value that is not a whole percentage. Nashi rounds to the nearest percent; record 0.126 and 0.125 of 0...1,
  another range, and an empty range, where Nashi reads a nil value.
- A label with nil text, and a title that is empty.
- A SwiftUI `Slider` of an ordinary width, visible: the runner's tree and the app's read of its `UISlider`.
- The title label inside a back button, and the status label of a hosted refresh control. No recording holds either;
  Nashi reads them as any other label.
- A search field whose placeholder is not "Search": record its label and value, empty and with text. Nashi keeps the
  label "Search". A search field with neither text nor placeholder, where Nashi reads a nil value; one with text
  that is not editing; a disabled one.
- A `UIControl` or `UIButton` other than the switch and slider, a plain text field, a search bar, a refresh control and a
  segmented control. The documentation makes controls elements by default [e.isElement]; [tree] shows the segmented
  control is not one. Nashi reads the defaults apart from the frame.
- A disabled switch, slider or label; an image view with an image; a hidden or detached view; a transformed view or
  window.

In the host window:

- Whether activating accessibility services changes the default properties for a label with nonempty text, a switch
  in each state, or a transformed view in a window. Record all five properties with and without an active service.
- Whether explicitly enabling a label or a control without assigning the other fields derives a label, value,
  traits or frame. Record those fields before and after setting `isAccessibilityElement` true.
- Whether writing a frame with non-finite components preserves it on read. Record rectangles containing NaN and
  infinity separately. Session serialization diagnoses non-finite geometry consistently with other frame fields.

## Oracle observation: refresh control setup

The first oracle run of `refresh_state` ended the process when a newly initialized `UIRefreshControl` was added directly
to the ordinary root `UIView`; the exception reported that the refresh control could not find an associated scroll view.
The probe now installs the control through the documented `UIScrollView.refreshControl` property (see
https://developer.apple.com/documentation/uikit/uiscrollview/refreshcontrol), then observes its initial and refreshing
states in the window. The refresh control requires an associated scroll view for this setup; the repaired golden records the same
inactive defaults before and during refreshing.

## Probe coverage

The compile probes reference every declaration listed for this area in `api-docs/UIKit.json`. Thirty public behavior
probes cover Q1–Q11 and the tree entry. The first oracle run recorded the compile and behavior probes except `refresh_state`, which was repaired and recorded in the subsequent run.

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

## Own-source standalone fixture

`Tests/AccessibilitySessionApp` is a standalone app with a launch-only scenario. It mounts a nonempty and an empty
`UILabel`, a plain view, a switch that is on, a slider and an image view without an image, beside navigation bars
titled "UIKit inline", "UIKit large" and "SwiftUI large". It leaves the accessibility properties unwritten and logs
the five public reads, the root-relative frame and the visibility of each sample, and for the title labels the font
size too. The launch log repeats a changed sample, so the settled tree can be compared with the last one.

`Tests/app-recordings/UIKit_AccessibilityInSessionTree.json` names it for the flow's app-recording step: one
`app-scenario` of the first step and one `app-launch`; "Under an accessibility client" holds what they answer. The
fixture does not cover a segmented control, an inline SwiftUI title, an off or disabled switch, or a
window away from the screen origin.
