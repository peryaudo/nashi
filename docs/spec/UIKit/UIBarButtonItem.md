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

## Unspecified: confirm with a probe

Read every answer as a public property; a probe needs no layout, text measurement or system image.

Fresh items

1. `UIBarItem()`: does it return an object, and with the defaults of B1?
2. For each of `UIBarButtonItem()` and the initializers: `style`, `width`, `isEnabled`, `isSelected`, `isHidden`, `tintColor`,
   `possibleTitles` (nil or empty), `customView`, `target`, `action`, `changesSelectionAsPrimaryAction`, `isSymbolAnimationEnabled`,
   `badge`, `buttonGroup`, `isPaddingRemoved`.
3. System items: is `title` nil or a string, and `image` nil or an object (only nil-ness), for each case? Is `style` `.plain` for every
   case, `.done` and `.cancel` included? Is `width` 0?
4. Spaces: the same for `flexibleSpace()`, `fixedSpace()`, `fixedSpace(10)`; does a fresh call give a new object; does `fixedSpace(-5)`
   or a non-finite width keep, clamp or replace the value; on a subclass, is the result the subclass?
5. `init(customView:)`: is `customView` the same object, what are `title`, `image` and `width`, does the view's `superview` or frame
   change, is the view retained?
6. The image initializers: are `image` and `landscapeImagePhone` the objects passed (identity)?

Assignment

7. `target`: is it released when nothing else holds it (weak as declared)? Is a value-type or non-object `target:` accepted?
8. `width` negative or non-finite: kept or changed? `width` on an item that is not a space: kept?
9. `title`, `image`, `action`, `style` assigned to a system item, a space or a custom view item: does the value read back, and do the
   others stay? Does assigning `customView` to a titled item keep the title?
10. `style = .done`: does it read back as `.done`, and is `.done == .prominent`, `== .plain` or `== .bordered`? Does assigning
    `.bordered` read back as `.bordered`?
11. `isEnabled` false on a custom view item: does the view's `isUserInteractionEnabled` or a control's `isEnabled` change?
12. `tintColor` assigned then set to nil: nil or a default colour? Does it change for a custom view?
13. `possibleTitles`, `identifier`, `tag`, the insets, `largeContentSizeImage`: do they read back unchanged?

Equality and groups

14. Are two items with equal properties unequal (`isEqual`, `==`)?
15. Do the group methods give a group whose `barButtonItems` holds the item and whose `representativeItem` is nil? (The group's members
    other than its initializer are not declared, so this is read through `buttonGroup`: identity with the returned group, nil before,
    and the second group after a second call.) Does releasing the group empty `buttonGroup`?

Badge

16. `stringValue` of `count(n)` for n = 0, 1, 1000 and a negative n, of `indicator()` and of `string("")` and `string("a")`; which of the
    three style properties are nil on each.
17. `==`: `count(1)` with `count(1)`, `count(2)`, `string("1")`; `indicator()` with `count(0)`; two values that differ in one colour.

Navigation item

18. With nothing assigned, and after assigning nil: are the arrays nil or empty?
19. After assigning `[]`: is the array `[]` or nil, and the single property nil?
20. Assigning the single property on a nil array: `[item]`? On `[a, b]`: `[c, b]`? Nil on `[a, b]`: `[b]`; nil on `[a]`: nil or `[]`?
    Assigning `b` on `[a, b]`: `[b]` (moved onto the first) or `[b, a]`?
21. An array holding one item twice: kept, or deduplicated? One item as both left and right, or in two navigation items: kept in both?
22. Do the `set…(_:animated:)` methods leave the same state as assignment, with `animated` true or false?
23. Are the items retained by the navigation item, and is the array a copy?
24. `leftItemsSupplementBackButton` on an item with no bar: reads back.

## Not probed

No golden of this area exists. The compile probes of `UIBarButtonItem` and `UIBarButtonItem.init()` under `UIKit/UINavigationController`
establish compilation only. No public call taps a bar button item in the oracle's host app, so B5, B8 and B12 are not observed there.

## Ended the process

On a plain `UIBarItem()` (the object is made; its class is `UIBarItem` itself), the oracle host ended with an
unrecognized-selector `NSInvalidArgumentException` at the `title` getter (`base_item_defaults`) and at the `image` setter
(`image_slots_and_insets_readback`). Precondition: the receiver is the abstract base class rather than a concrete subclass
of the system, which answers these accessors [BI]. The other accessors were not called on it. `base_item_defaults` now stops
one step short, asking `responds(to:)` for each accessor without calling it; `image_slots_and_insets_readback` uses a
`UIBarButtonItem` typed as `UIBarItem`, the nearest input. Item 1 under "Unspecified" is read from these.
