<!-- SPDX-License-Identifier: Apache-2.0 -->
# SwiftUI/AccessibilityModifiers

Spec memo for `accessibilityIdentifier`, `accessibilityLabel`, `accessibilityValue`, `accessibilityHint`,
`accessibilityAddTraits`, `accessibilityRemoveTraits`, `accessibilityHidden` and `accessibilityElement(children:)`,
with `AccessibilityTraits`, `AccessibilityChildBehavior` and `AccessibilityAttachmentModifier`.

The public goldens answer the area in a host window without an accessibility client ("Host-window answers") and the
recordings of `Tests/AccessibilityModifiersApp` and `Tests/ElementsOfRowsApp` answer it under one ("Under an accessibility client"). "Documented behavior" holds own-words summaries of the cited pages.

## Sources

Read 2026-12-23, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`S` stands for `https://developer.apple.com/documentation/swiftui`.

| Tag | Page |
|---|---|
| [index] | S/view-accessibility |
| [identifier] | S/view/accessibilityidentifier(_:), S/modifiedcontent/accessibilityidentifier(_:) |
| [label] | S/view/accessibilitylabel(_:) and `-9ek2h` (`LocalizedStringKey`), `-5f0zj` (`Text`), `-1d7jv` (`StringProtocol`); S/modifiedcontent/accessibilitylabel(_:) and `-4hfls`, `-2gu84`, `-13e9w` |
| [value] | S/view/accessibilityvalue(_:) and `-8esl7`, `-z9mo`, `-2bwuz`; S/modifiedcontent/accessibilityvalue(_:) and `-6n7us`, `-1esu1`, `-cz8b` |
| [hint] | S/view/accessibilityhint(_:) and `-3i2vu`, `-3rdgs`, `-6gek2`; S/modifiedcontent/accessibilityhint(_:) and `-9youc`, `-cuvd`, `-xrn9` |
| [traitsMod] | S/view/accessibilityaddtraits(_:), S/view/accessibilityremovetraits(_:), and the same two under S/modifiedcontent |
| [hidden] | S/view/accessibilityhidden(_:), S/modifiedcontent/accessibilityhidden(_:) |
| [element] | S/view/accessibilityelement(children:) |
| [behavior] | S/accessibilitychildbehavior and its `ignore`, `combine`, `contain` pages |
| [traits] | S/accessibilitytraits and the page of each of its seventeen constants |
| [modifier] | S/accessibilityattachmentmodifier |
| [set] | https://developer.apple.com/documentation/swift/setalgebra |

## Declarations

- The modifiers named above other than `accessibilityElement` return
  `ModifiedContent<Self, AccessibilityAttachmentModifier>` on `View`. On a `ModifiedContent` whose modifier is
  `AccessibilityAttachmentModifier` the same names return the same type, so a chain of them does not nest
  [identifier] [label] [value] [hint] [traitsMod] [hidden]. `accessibilityElement(children:)` returns `some View` and its
  argument defaults to `.ignore` [element].
- Label, value and hint each take `LocalizedStringKey`, `Text`, a `StringProtocol` value (iOS 14) or a
  `LocalizedStringResource` (iOS 16). Nashi marks the last two disfavored so that a literal picks the key.
- `AccessibilityAttachmentModifier` is a `ViewModifier` [modifier]. `AccessibilityChildBehavior` is `Equatable` and
  `Hashable` [behavior]. `AccessibilityTraits` is `SetAlgebra`, `ExpressibleByArrayLiteral`, `Equatable` and `Sendable`,
  and is not documented as an `OptionSet` and has no documented raw value [traits] [set]. `isToggle` and `isTabBar`
  arrived in iOS 17, the other fifteen constants in iOS 13.
- The static constants are declared on the target as read-only static properties.

## Documented behavior

- [index]: SwiftUI gives its standard elements (navigation views, lists, text fields, sliders, buttons and so on) labels
  and values by itself; these modifiers add to or change that.
- [identifier]: a string that identifies the view for testing; the user does not see it.
- [label]: names what the view shows, mainly for views without text such as an icon; it should not repeat what a trait
  already says (a button's label does not say "button").
- [value]: describes the value the view holds, when that differs from the label (a volume slider's "60%").
- [hint]: a short phrase for what happens after the view's action. On macOS only, a container without an action takes the
  hint as its description [hint].
- [traitsMod]: adds the given traits to the view, or takes them away.
- [hidden]: says whether the view is hidden from the system's accessibility features.
- [element]: makes a new accessibility element, or changes the child behavior of an element the view already has.
- [behavior] `ignore`: the children become hidden; a new element is always created and starts with no properties, so
  label and value come from further modifiers.
- [behavior] `combine`: the properties of all children that are not hidden are merged into the new element; some are
  changed or dropped (not every trait is merged, and a child's default action may become a named action). A new element
  is created when the view holds several elements or none, or wraps a representable view; otherwise the existing
  element's behavior changes.
- [behavior] `contain`: the child elements become children of the new element, which is a container. A new element is
  created when the view holds several elements or none, or a single element without children; otherwise the existing
  element's behavior changes.
- [traits]: each constant says what the element is or does: button, header, link, image, search field, keyboard key,
  static text, toggle, tab bar, summary element, selected, modal (siblings that are not modal are ignored while it shows),
  plays a sound, starts a media session, updates often, allows direct touch, turns the page.

## What a tree records

- The recorder writes a node's `accessibility` entry (`label`, `value`, `traits`, `frame`) when its view is an element,
  and on the oracle an `accessibilityElements` list when the view lists elements of its own
  ([AccessibilityBasics](../UIKit/AccessibilityBasics.md#the-accessibility-entry-of-a-tree-node)). Neither entry has a
  member for an identifier or a hint.
- The recorder's build for the target does not read `accessibilityElements` (`conformance/ProbeKit/Sources/UIKitSnapshot.swift`,
  the `NASHI_TARGET_PROBE_HOST` branch).
- A UIKit host window reads inactive defaults for standard views, and a launch under the scenario runner reads other
  values (AccessibilityBasics, "Under an accessibility client"). Whether the same split holds for what these modifiers
  write is not known.

## Unspecified: confirm with a probe

Each needs the answer in both settings: without a client (a probe in the host window) and under one (a standalone
app recorded by the scenario runner).

- **U1, carrier.** For a modified `Text`, `Image`, `Color` or shape, stack, `Button`, `Toggle`, `Slider` and
  `UIViewRepresentable`: whether the result is on the node of the content's own view, in the `accessibilityElements`
  of an ancestor (which class and child path), on a node that exists only because of the modifier, or nowhere. Record
  the whole tree for each, beside the unmodified view.
- **U2, without a client.** Whether a written label, value, traits or identifier can be read in the host window at all.
  Record one modified and one unmodified view before any client.
- **U3, element from nothing.** Whether a label, value, hint, trait or identifier alone on a view that has no element
  (a `Color`, a plain stack) makes one, and whether a modifier on a stack goes to the stack or to each child.
- **U4, override or append.** Label and value written on a `Text`, a `Button` with a text and a `Toggle`: replaced or
  joined with the built-in string. Two writes of the same kind on one view: the inner or the outer wins, or both join.
  An empty string.
- **U5, strings.** For each of the four overloads, the recorded string for a key with and without a table entry, an
  interpolated key, a plain `String` variable, a styled and a concatenated `Text`.
- **U6, traits.** The bits each of the seventeen constants adds, recorded for all seventeen (R68: no rule generates the
  mapping), on a `Text` and on a `Button`, including which of them add nothing to the number. Removing a built-in trait
  (`isButton` from a `Button`, `isStaticText` from a `Text`); add then remove, and remove then add.
- **U7, hidden.** `true` on a leaf and on a stack (are descendants gone, or present and not elements); `false` below a
  hidden ancestor; `true` then `false` on one view; a hidden `UIViewRepresentable` (its own `isAccessibilityElement`,
  and the ancestors'). Frames of the views are expected to stay; record them.
- **U8, ignore.** The element's class, path, frame, traits and label after `ignore` with no further modifier, with a
  label added, and a label written before the `accessibilityElement` call instead of after it.
- **U9, combine.** For two texts, a text and a button, and an image and a text: the order and separator of the joined
  labels, where values and hints go, which traits survive, and how a hidden child counts. For one child and for none.
- **U10, contain.** The container's entry and its children's, its label, and the one-child and no-child cases.
- **U11, identifier.** How it is read back (the public `UIAccessibilityIdentification` property of a view or of a listed
  element), and whether one written on a stack reaches the children.
- **U12, frames.** The frame of an element that is not a view, under padding, offset and in a scroll view.
- **U13, updates.** A label, value, trait or hidden flag that depends on `@State`: the tree after the state changes.

## Host-window answers

Without an accessibility client:

- A written label, value, hint, trait, identifier, hidden flag or element behavior reaches no view: the views under the
  hosting view read as they do unmodified (`carrier_toggle`, `carrier_slider`, `single_property_on_toggle`,
  `element_ignore`, `element_contain`, `hidden_leaf_and_stack`). A `UIViewRepresentable`'s view keeps the properties
  it set itself (`representable_written_properties`, `representable_trait_bits`,
  `representable_hidden_and_elements`), and hosted controls read no identifier or hint
  (`identifier_and_hint_read_back`). This answers U2, and U1 and U3 to U13 for this setting only.
- The seventeen trait constants are distinct, none empty or containing another (`trait_constants_relations`), and
  `union`, `intersection`, `symmetricDifference`, `subtracting` and `contains` behave as on a set
  (`trait_set_operations`). `ignore`, `combine` and `contain` are three distinct values (`child_behavior_equality`).
- `remove(_:)` takes the argument's traits out and answers what is left, not nil: with an absent trait that is the
  unchanged value (`trait_remove_absent`, `trait_remove_present`, `trait_remove_several`). `insert(_:)` and
  `formUnion(_:)` put a removed trait back. `formUnion`, `formIntersection` and `formSymmetricDifference` behave as on a
  set (`trait_form_operations`). The documented set behavior [set] is contradicted for `remove(_:)`.
- `update(with:)` adds nothing: it keeps only the value's traits that the argument also has, and answers them, or nil
  when there are none. An absent trait empties the value (`trait_update_absent`, `trait_update_present`,
  `trait_update_partial`; `trait_set_mutations` agrees). The documented set behavior [set] is contradicted.
- `remove(_:)` that leaves nothing answers the empty value, not nil, also on an empty value
  (`trait_remove_only_member`, `trait_remove_all_members`, `trait_remove_from_empty`).

## Under an accessibility client

Read from `Tests/AccessibilityModifiersApp/recorded-trees.json`, whose log lines also hold
hints and identifiers, which a tree does not, and from `Tests/ElementsOfRowsApp/recorded-trees.json`. "Pages" below are
those of the first app; "rows 5" is page 5 of the second.

- **Carrier.** The hosting view lists one element for each text, button, toggle, image and element written from
  nothing (pages 1, 2); a slider's view is listed itself. A toggle's element has the toggle's frame,
  value `"0"`/`"1"` and `button` with `toggleButton`; a text's has its frame and `staticText`; a button's has its
  label's frame and `button`. The `UISwitch` keeps its own entry, unwritten.
- **Order.** The elements go in reading order, not in the order of the views: line by line from the top, and along a
  line from the left, so three columns of groups read a row at a time (rows 1 to 4). The target takes elements whose
  vertical centres lie within the height of a line's first element as one line, from the trailing side under a
  right-to-left layout; elements at one place keep the drawing order.
- **Nothing.** A color or shape is no element until any modifier reaches it, an empty label, `hidden(false)` or a
  removed trait among them (page 4).
- **Groups.** A modifier on a stack reaches each element in it (page 5). The outer of two writes wins, and an empty
  string stays empty (page 8). Colors, shapes and empty texts among what a modifier reaches add no element beside other
  content. A color or shape beside one element joins it and widens its frame to the union, whatever the element is: a
  text, button, image, symbol, toggle, slider, segmented picker or indicator (page 29, rows 1, 2, 14). Beside several
  elements, behind or next to them, it leaves each its own frame (rows 3, 4, 14). An empty text widens nothing
  (rows 14). Several colors or shapes alone are one element over their union. Under `ignore`, `contain` and `combine`
  the shape only widens the frame (page 29, rows 1 to 4).
- **Symbols.** `Image(systemName: "star")` is labelled `Favorite` and `chevron.right` `Forward`, both with `image`
  (page 2, rows 2 and 5); a written label replaces it.
- **Traits.** The bit each constant adds: `allowsDirectInteraction` 8192, `causesPageTurn` 16384, `isButton` 1,
  `isHeader` 65536, `isImage` 4, `isKeyboardKey` 32, `isLink` 2, `isModal` none, `isSearchField` 1024, `isSelected` 8,
  `isStaticText` 64, `isSummaryElement` 128, `isToggle` 2^53, `playsSound` 16, `startsMediaSession` 2048,
  `updatesFrequently` 512, `isTabBar` 32768; added and removed in the order written (pages 6, 10 to 12, 22, 24). An
  element with the toggle bit and no value reads `"0"` (pages 10, 11). A slider drops an added trait (pages 2, 7). A
  modal element is listed without its siblings, and several modal elements are all listed (pages 10, 11, 22, 28).
- **Disabled.** A text, button, toggle or slider adds 256; a toggle's switch and a slider's view read it too (pages 24,
  27).
- **Labels of several parts.** A button or toggle joins its texts with `", "`. A button's frame is the union of its
  texts, images, colors and shapes; an image made from a `UIImage` adds no label (page 27, rows 14). A button whose
  label is a toggle is listed as that toggle (rows 14).
- **Images.** An image made from a `UIImage` has no label and the trait `image` (page 24).
- **Hidden.** The element leaves the list, the outer write winning; a hidden slider's view is no element, a hidden
  toggle's switch stays one (page 13). `hidden(false)` written around a view hidden further in lists it again
  (page 29).
- **`ignore`, `contain`.** One element over the union of the children's frames with no label, value or trait; later
  writes reach it. `contain` drops an added trait and keeps what was written to a view among the children, `ignore`
  drops both (pages 14, 17).
- **`combine`.** A child that is hidden, or an image without a label, adds nothing; an image alone keeps the trait
  `image` (rows 1). The labels of the other content join with `", "`; a button, toggle, segmented picker or
  `ProgressView` beside labelled content gives up its label, a control's becoming a custom action, and without such
  content the first of them gives the label and, among them alone, the value. Otherwise the values join. With one of
  them and no slider the traits are theirs; with a slider they are the slider's, with `button` added if there is one;
  else those of the content (pages 15, 16, 23, rows 14). Beside a control or slider the content's `staticText`, `image`
  and 256 are dropped and its other traits stay (`isSelected`, rows 14); a header among it takes the place of the
  controls' traits, without `button`, `staticText` or 256 (page 27), and joins a slider's (rows 14). Several sliders
  join their values and give the first one's traits (page 27). A modal child makes the result modal (page 30). The frame
  covers hidden children too. On a `Group` each child takes the behavior by itself, and `combine` of an `EmptyView`
  makes nothing (rows 14).
- **Lists.** The hosting view has one entry for a whole `List` or `Form`, with no label, value or trait and the list's
  frame. A row lists its elements on its cell's content view. A row of one element gives it the cell's frame (a text,
  button, toggle, link, image, indicator, or what `combine` or `ignore` makes); a slider, a text field, a segmented
  picker and what `contain` makes keep their own, and so do several elements side by side (pages 18, 26, rows 5 to 10,
  15, 16). A color or shape in a row is no element beside other content, and a row of nothing else is one empty element
  (rows 16). A link or button row joins its texts, images adding nothing (rows 5). In a section header the first element
  adds `header` and no other does (rows 5, 13, 16). A modifier inside a row, on the whole row or elsewhere on the screen
  only lists the rows the same way, in a plain list and a grouped form (rows 5 to 10). A hidden row lists an empty list
  (page 26).
- **Writes on a list.** On a `List`, a label or value is written on the hosting view's entry and `hidden` removes it;
  added traits and `ignore`, `contain` and `combine` leave it as it is. The rows are listed unchanged, whatever is
  written (rows 11). The same holds for a `NavigationStack`'s entry and its content (rows 12).
- **Writes on rows.** A modifier on a `ForEach`, `Section` or `Group` of a list goes to each row by itself, and on a
  `Section` to its header too (rows 13).
- **Navigation.** The hosting view has one entry for a `NavigationStack`, as for a `List`; its content's elements are
  listed by a hosting view of their own (page 25). A modal element hides only the siblings of its own hosting view
  (page 30). A `NavigationLink` outside a stack is a disabled button (page 26). The target has no hosting view for the
  content: its elements follow the others on the outer view, each set filtered for modals apart. The navigation bar's
  list of its title is UIKit's and is not on the target.
- **Picker and ProgressView.** The hosting view lists a `ProgressView()` with value `"1"` and `updatesFrequently`,
  adding 256 when disabled, and a segmented `Picker` as one entry with no trait, the written label and value if there
  are any and the control's frame in the layout, modified or not and disabled or not. Added traits are dropped. Neither
  label reaches the segments or the indicator's view (pages 29, 30, rows 14).

The target lists these elements only on a hosting view whose content has one of the modifiers or is texts and symbols
alone; every other SwiftUI screen lists none. `Tests/NashiBuildTests/test_accessibility_modifiers.py` drives pages 2
and 4 to 30 of the first app on the target under a client and compares the trees with the recording, and
`test_accessibility_rows.py` the sixteen pages of the second. It also drives a disabled switch that is
enabled again, which loses bit 256.

## Not probed

The target takes the nearest rule in each case below, except where it says the process ends.

- Symbols other than `star` and `chevron.right`: listed with `image` and no label. The symbol of a `Label` is not listed
  and its title is read alone.
- A trait removed from a `Picker`: dropped, as an added one. `ignore` or `contain` around one: as around other content.
- The order of elements that overlap, or of a tall element beside several lines.
- A header whose first element is a button.
- A button labelled by a slider, text field or segmented picker: listed as that control, as for a toggle. A spinner in a
  button's label adds nothing.
- An element behavior on a stack that holds a `List` or navigation stack: it covers the other content only.
- `combine` of a `TextField` ends the process.
- `accessibilityElement(children:)` on nothing, other than the `combine` above: nothing is made.
- What the hosting view lists for a `NavigationView`, which page 30 hides: the target lists one entry, as for a
  `NavigationStack`.

Outside a client, `insert(_:)` with an argument that overlaps the set in part is not probed: it answers as on a bit set.

## Probe coverage

The public probes are under `conformance/probes/SwiftUI/AccessibilityModifiers/`. They all run in a host window without
an accessibility client. The answers under a client come from the standalone app recording; no probe gives them.

Each behavior probe records, per variant, every view under the hosting view that has a tag, is an element or holds a
label, value, trait or element list, with its frames; some also record the snapshot of the hosting view. The target
declares no `UIViewRepresentable`, so written values are read from the views that SwiftUI hosts for `Toggle` and `Slider`.
The four `representable_…` probes read a `UIView` of their own and wait for that type
([known gaps](../../known-gaps/SwiftUI/AccessibilityModifiers.md)).

| Question | Public probes |
|---|---|
| Declarations | the seven `compile_…` probes |
| U1, U2 | `carrier_text`, `carrier_image`, `carrier_color`, `carrier_shape`, `carrier_stack`, `carrier_button`, `carrier_toggle`, `carrier_slider`, `representable_written_properties` |
| U3 | `single_property_from_nothing`, `single_property_on_toggle` |
| U4 | `repeated_writes_on_toggle`, `writes_over_builtin_strings`, `modified_content_chain`, `representable_written_properties` |
| U5 | `label_string_overloads`, `value_string_overloads`, `hint_string_overloads_on_text`, `representable_string_values` |
| U6 | `trait_bits_on_text`, `trait_bits_on_button`, `trait_bits_on_toggle`, `representable_trait_bits`, `trait_removal`, `trait_add_remove_order` |
| U7 | `hidden_leaf_and_stack`, `hidden_false_overrides`, `representable_hidden_and_elements` |
| U8 | `element_ignore` |
| U9 | `element_combine_pairs`, `element_combine_counts` |
| U10 | `element_contain` |
| U11 | `identifier_and_hint_read_back` (waits for `UIView.accessibilityHint`) |
| U12 | `element_frames_under_layout` (its scrolling container is a `List`) |
| U13 | `state_dependent_writes` |
| Value types | `trait_constants_relations`, `trait_set_operations`, `trait_set_mutations`, `trait_remove_absent`, `trait_remove_present`, `trait_remove_several`, `trait_form_operations`, `trait_update_absent`, `trait_update_present`, `trait_update_partial`, `trait_remove_only_member`, `trait_remove_all_members`, `trait_remove_from_empty`, `child_behavior_equality` |

The holdout covers repeated and empty writes, hint strings, trait addition and removal, the trait bits of seven
constants, hidden flags, the three child behaviors, a state change, the set operations, removal of an absent and of a present trait, removal of all members, an update with a partly present argument and writes on a shape, a padded
control and a `Text`.
