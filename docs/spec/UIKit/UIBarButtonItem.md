<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIBarButtonItem

`UIBarItem`, `UIBarButtonItem` with its nested types, and the left and right items of a `UINavigationItem`, as objects. How a bar draws
or lays out its items, and what a system item looks like, are outside the area. Entries: `api-docs/UIKit.json`. Declarations:
`Sources/UIKit/UIBarButtonItem.swift` (the navigation item's in `Sources/UIKit/UINavigationItem.swift`, whose entries stay under
`UIKit/UINavigationController`). Left out: `docs/known-gaps/UIKit/UIBarButtonItem.md`. Pages read on 2026-12-23.

## Sources

Short names; `…/` is `https://developer.apple.com/documentation/uikit/`.

- [BI] …/uibaritem, and its member pages …/uibaritem/<member>
- [BBI] …/uibarbuttonitem, and its member pages …/uibarbuttonitem/<member>
- [SI] …/uibarbuttonitem/systemitem and its case pages
- [ST] …/uibarbuttonitem/style-swift.enum and its case pages
- [BA] …/uibarbuttonitem/badge-swift.struct and its member pages
- [NI] …/uinavigationitem/leftbarbuttonitem, …/leftbarbuttonitems, …/rightbarbuttonitem, …/rightbarbuttonitems,
  …/leftitemssupplementbackbutton and the four `set…BarButton…(_:animated:)` pages

## Declarations

- `UIBarItem` derives from `NSObject` and is the superclass of `UIBarButtonItem`; both belong to the main actor and conform to
  `NSCoding` [BI] [BBI]. [BI] calls it abstract and also lists a public `init()`.
- The title, image, system item and custom view initializers are convenience initializers; `init()` and `init(coder:)` are the others
  [BBI]. `UIBarItem.encode(with:)` carries out `NSCoding`.
- `target` is declared weak [BBI]. `UIViewController` and `UINavigationItem` members that hand out items now name a full class.
- The pages give `SystemItem`, `Style` and `AxisBehavior` an `init?(rawValue: Int)` and no numbers. `SystemItem` and `Style` are data of
  their own and each domain must be recorded whole (R68): every case's raw value, and which integers in a range around them give a value.

## Documented behavior

Common properties

- B1. `title` and `image` are nil by default [BI title, image]; `landscapeImagePhone` and `largeContentSizeImage` are nil by default
  [BI]. The three inset properties are zero by default [BI]. `isEnabled` is true, `tag` is 0 [BI].
- B2. The system derives the drawn images from the alpha of `image` [BBI initializer pages]. Drawing is outside the area.
- B3. A disabled item is drawn dimmed [BI isenabled].

Bar button items

- B4. `style` is `.plain` by default, and `.plain` is the default case [BBI style] [ST]. `.prominent` (iOS 26) marks a button that
  completes a task [ST]. `.bordered` is deprecated in iOS 8, `.done`, a static property, in iOS 26 [ST].
- B5. `target` and `action` are nil by default. A nil action sends no message. A nil target sends the message up the responder chain
  [BBI target, action].
- B6. `init(title:style:target:action:)`, `init(image:style:target:action:)` and the form with `landscapeImagePhone` make an item with
  what they are given: title or image (nil shows none), style, target, action [BBI]. `landscapeImagePhone` is the image for landscape
  bars in the phone idiom.
- B7. `init(barButtonSystemItem:target:action:)` makes the item of that system item, with target and action [BBI]. Of `.flexibleSpace`
  the other properties are ignored and the space is shared equally; of `.fixedSpace` only `width` is used [SI].
- B8. `init(customView:)` makes an item around the view. Such an item does not send its action; the view handles the interaction
  [BBI init(customview:)].
- B9. `flexibleSpace()` and `fixedSpace(_:)` make a new space item, flexible or of the given width; `fixedSpace()` (iOS 26) one of width
  zero [BBI]. All three return `Self`.
- B10. `width` is 0.0 by default; a positive value is used as the item's width [BBI width].
- B11. `tintColor` behaves as the property of `UIView`, though an item is not a view [BBI tintcolor].
- B12. `isSelected` says whether the button is selected [BBI]. With `changesSelectionAsPrimaryAction` true, a tap toggles it [BBI].
- B13. `isHidden` hides the item [BBI]. `possibleTitles` is a sizing hint [BBI]. `hidesSharedBackground` is false and
  `sharesBackground` true by default; `identifier` is nil by default [BBI].
- B14. `creatingFixedGroup()`, `creatingMovableGroup(customizationIdentifier:)` and `creatingOptionalGroup(…)` return a new group
  holding only this item; an item belongs to one group, and joining a new one takes it out of the old [BBI]. `buttonGroup` is the
  item's group, nil with none, and is not retained.
- B15. `badge` and the `Badge` type (iOS 26) have `count(_:)`, `indicator()`, `string(_:)`, three optional style properties and a
  read-only `stringValue`. Their pages say nothing of behavior [BA].

Navigation item [NI]

- N1. `leftBarButtonItem` is always the first element of `leftBarButtonItems`; `rightBarButtonItem` likewise of the right array.
- N2. Assigning the single property replaces the first element. Assigning nil removes the first element. An item already in the array is
  moved from where it is to the front.
- N3. The right array is drawn from the trailing edge inwards, so its first element is the rightmost; the left array is drawn left to
  right (drawing, outside the area).
- N4. `leftItemsSupplementBackButton` is false by default. When false the left items take the back button's place.
- N5. The `set…(_:animated:)` methods set the items, with or without a transition. An item shared by two navigation items stays in
  place during a push or pop (drawing).

## Oracle answers

Probes are under `conformance/probes/UIKit/UIBarButtonItem/`; "documented" means the pages above.

Fresh items

1. `UIBarItem()` is an object whose class is `UIBarItem`. It responds to the accessors of `largeContentSizeImage`, its insets and
   `tag`, and not to those of `title`, `image`, `landscapeImagePhone`, the other two insets or `isEnabled` (`base_item_defaults`; see
   "Ended the process"). Two are unequal (`equality_of_equal_items`).
2. An empty button and the initializers give the defaults of B1, B4, B10 and B13: style raw value 0 unless one is passed, width 0, no
   tint colour, `possibleTitles` nil, no badge or group, every Boolean false except `isEnabled` and `sharesBackground`
   (`empty_button_*`, `title_initializer_*`, `image_initializer_*`, `custom_view_initializer`). `isPaddingRemoved` is not recorded.
3. Every system item has nil `title`, `image` and `landscapeImagePhone` and width 0; its style is plain except `.done`, which is
   `.prominent` (`system_items_*`).
4. `flexibleSpace()`, `fixedSpace()` and `fixedSpace(_:)` give new items with `hidesSharedBackground` true, unlike other items. The
   width passed is kept, also negative, infinite, NaN or 1000000. On a subclass they give the subclass (`flexible_space_state`,
   `fixed_space_*`, `space_factories_on_subclass`).
5. `init(customView:)` keeps and retains the view and changes neither its superview, frame nor interaction
   (`custom_view_initializer`, `custom_view_retention`).
6. The images passed are the images read (`image_initializer_identity`, `landscape_initializer_*`).

Assignment

7. `target` is weak; a value passed as `target:` reads nil afterwards (`target_weak_reference`, `target_value_type`).
8. An ordinary item keeps any width. A flexible space and the `.add` item ignore an assigned width; a fixed space keeps it
   (`width_assignment_range`, `width_on_spaces_and_system_item`).
9. A system item ignores assigned `title` and `image` and takes `style` and `action`; so does a flexible space the title, which
   contradicts nothing documented. A custom view item keeps all four, and assigning a view keeps the title (`assignment_to_*`,
   `custom_view_assigned_to_titled_item`).
10. `.done` equals `.prominent`. Assigning `.bordered` reads back `.plain` (`Style_done_equality`, `style_assignment_readback`).
11. A disabled item disables a `UIControl` that is or becomes its custom view; `isUserInteractionEnabled` stays
    (`disabling_custom_view_item`, `custom_view_added_to_disabled_item`).
12. `tintColor` reads nil until assigned and after nil; it does not change the custom view's (`tintColor_*`).
13. `possibleTitles` (also empty), `identifier`, `tag`, the images and insets read back (`possibleTitles_readback`,
    `tag_title_identifier_readback`, `image_slots_and_insets_readback`).
- Selection and hiding are kept on spaces and custom view items too (`selection_on_space_and_custom_view`).
- The vertical adjustments are kept per metrics, the background and the back button apart. After setting `.default` or `.compact`
  alone, the prompt metric of the same size reads the same value; the other size does not change (`*_vertical_adjustment_per_metrics`).

Raw values

- `SystemItem` is 0 to 25 in the order `done`, `cancel`, `edit`, `save`, `add`, `flexibleSpace`, `fixedSpace`, `compose`, `reply`,
  `action`, `organize`, `bookmarks`, `search`, `refresh`, `stop`, `camera`, `trash`, `play`, `pause`, `rewind`, `fastForward`, `undo`,
  `redo`, `pageCurl`, `close`, `writingTools`. `Style` is plain 0, bordered 1, prominent 2. Both give a value for every integer, as
  imported enumerations do (`*_raw_value*`); Nashi declares them as `RawRepresentable` structures.

Equality and groups

14. Items with equal properties are unequal, but two flexible spaces are equal, and two fixed spaces of one width
    (`equality_of_equal_items`, `equality_of_spaces`).
15. A group method makes a group that `buttonGroup` reads, a second call moves the item, the group retains the item and the item does
    not retain the group (`*_group_membership`, `group_release_and_item_retention`).

Badge

16. `stringValue` is the count with digit grouping ("1,000", "-7"), nil for the indicator, the string itself for a string. The three
    style properties are nil (`badge_factory_values`).
17. Badges are equal when made the same way with the same value and the same three properties (`badge_equality_between_factories`,
    `badge_style_properties`, `badge_on_item_readback`).

Navigation item

18. Both arrays are nil until assigned and after assigning nil (`navigation_initial_and_nil_assignment`).
19. An assigned `[]` reads `[]` (`navigation_empty_array`).
20. Assigning the single property gives `[item]` on a nil array and replaces the first element; an item already in the array is moved
    to the front, the others kept. Nil removes the first element, and removing the last leaves nil (`navigation_single_*`).
21. An item may repeat in an array and be in both sides and in two navigation items (`navigation_duplicate_items`).
22. The `set…(_:animated:)` methods leave the state of assignment (`navigation_*_with_animation_flag`).
23. The navigation item retains its items; the array is a value (`navigation_item_retention`, `navigation_array_copy`).
24. `leftItemsSupplementBackButton` reads back with no bar (`navigation_supplement_back_button_flag`).

Further inputs of the items above

25. System space items against the factories: `hidesSharedBackground`, and `==` with `flexibleSpace()` and `fixedSpace(0)`
    (items 4 and 14). `isEqual` of spaces that differ in width, kind, `tag`, `tintColor` or `isEnabled`, and of two `.add` items.
26. `width` assigned to `.done`, `.save` and `.close`; `title` and `image` assigned to a `.fixedSpace` item, the other two image
    slots to `.add`; the style read after the title initializer is given `.bordered`.
27. Vertical adjustments with only prompt metrics set, and with a prompt metric set before its base metric.
28. A custom-view control after its item is re-enabled; a disabled control given to an enabled item.
29. `leftBarButtonItem = b` on `[a, b, b]`, and `= nil` on `[]`.

## Not probed

What Nashi does is in brackets; each is settled by reading the same property on the inputs named.

- Spaces made by `init(barButtonSystemItem: .flexibleSpace / .fixedSpace, …)`: `hidesSharedBackground` and equality [as the factories].
- `isEqual` of fixed spaces of different widths, of a space with differing `tag`, `tintColor` or `isEnabled`, and of two equal
  non-space system items [unequal widths unequal; other properties not compared; system items by identity].
- `width` assigned to system items other than `.add`, `.flexibleSpace` and `.fixedSpace` [ignored, as `.add`]; `title` and `image`
  assigned to a fixed space [ignored]; `landscapeImagePhone` and `largeContentSizeImage` assigned to a system item [kept].
- `style: .bordered` passed to an initializer [plain, as assignment].
- A prompt metric set on its own, or before its base metric [it keeps its own value].
- Enabling a disabled item with a control, or giving an enabled item a disabled control [enabling enables; assigning leaves it].
- `Badge.stringValue` of larger counts, and in another locale [the locale's integer format].
- The single property assigned on an array holding the item twice [the first occurrence moves]; nil assigned on `[]` [stays `[]`].
- No public call taps a bar button item in the oracle's host app, so B5, B8 and B12 are not observed.

## Ended the process

On a plain `UIBarItem()` (the object is made; its class is `UIBarItem` itself), the oracle host ended with an
unrecognized-selector `NSInvalidArgumentException` at the `title` getter (`base_item_defaults`) and at the `image` setter
(`image_slots_and_insets_readback`). Precondition: the receiver is the abstract base class rather than a concrete subclass
of the system, which answers these accessors [BI]. The other accessors were not called on it. `base_item_defaults` now stops
one step short, asking `responds(to:)` for each accessor without calling it; `image_slots_and_insets_readback` uses a
`UIBarButtonItem` typed as `UIBarItem`, the nearest input. Nashi traps on those accessors of the base class, and on the others
it does not respond to.
