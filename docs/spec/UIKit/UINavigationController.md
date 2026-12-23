<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UINavigationController

Spec memo for a navigation stack: `UINavigationController` with its `UINavigationBar` and the `UINavigationItem` of each
controller, pushed and popped, with the frames of bar and content for inline and large titles, the title and the back button.
What the area leaves out is in `docs/known-gaps/UIKit/UINavigationController.md`.

"Documented behavior" is an own-words summary of the cited pages. Oracle observations used by the implementation are recorded below.

## Sources

Read 2026-12-20, one page at a time, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `N` for `U/uinavigationcontroller`, `B` for `U/uinavigationbar`,
`I` for `U/uinavigationitem`.

| Tag | Page |
|---|---|
| [NC] | N |
| [init] | N/init(rootviewcontroller:), N/init(navigationbarclass:toolbarclass:), N/init(nibname:bundle:) |
| [stack] | N/viewcontrollers, N/topviewcontroller |
| [set] | N/setviewcontrollers(_:animated:) |
| [push] | N/pushviewcontroller(_:animated:) |
| [pop] | N/popviewcontroller(animated:) |
| [popTo] | N/poptorootviewcontroller(animated:), N/poptoviewcontroller(_:animated:) |
| [visible] | N/visibleviewcontroller |
| [show] | N/show(_:sender:) |
| [bar] | N/navigationbar |
| [NB] | B |
| [items] | B/items, B/topitem, B/backitem |
| [barPush] | B/pushitem(_:animated:), B/popitem(animated:) |
| [barSet] | B/setitems(_:animated:) |
| [large] | B/preferslargetitles |
| [NI] | I |
| [itemInit] | I/init(title:) |
| [itemTitle] | I/title |
| [mode] | I/largetitledisplaymode-swift.property, I/largetitledisplaymode-swift.enum, with /automatic, /always, /never, /inline |
| [back] | I/backbuttontitle, I/backbarbuttonitem |
| [backMode] | I/backbuttondisplaymode-swift.property, I/backbuttondisplaymode-swift.enum, with /default, /generic, /minimal |
| [hides] | I/hidesbackbutton, I/sethidesbackbutton(_:animated:) |
| [vcNav] | U/uiviewcontroller/navigationcontroller |
| [vcItem] | U/uiviewcontroller/navigationitem |
| [vcTitle] | U/uiviewcontroller/title |
| [edges] | U/uiviewcontroller/edgesforextendedlayout, U/uiviewcontroller/extendedlayoutincludesopaquebars |
| [inherited] | U/uiviewcontroller/loadview(), U/uiview/init(frame:), U/uiview/init(coder:), U/uiview/layoutsubviews() |
| [label] | U/uilabel, with /text, /font |
| [sample] | U/customizing-your-app-s-navigation-bar |
| [barTypes] | U/uibarmetrics, U/uibarposition, U/uibarstyle, U/uibehavioralstyle, with the pages of their deprecated members |
| [barClasses] | U/uibarbuttonitem, U/uibarbuttonitemgroup, U/uinavigationbarappearance, U/uibaritem, U/uibarappearance, with their initializers |
| [behavior] | U/uiscrollview/contentinsetadjustmentbehavior-swift.enum/automatic |

The other member pages of the three classes and of their nested types were read for their declarations only, or for what the gaps
file says of them. Each is the `url` of its entry. The pages describe the current iOS; where they speak of iPhone Duo and of bars on
a vertical axis (from iOS 27) they say nothing about the pinned iOS 26.2.

## Scope

- Behavior specified here:
  - `UINavigationController`: `init(rootViewController:)`, the inherited `init()` and `init(nibName:bundle:)` without a nib,
    `viewControllers`, `topViewController`, `visibleViewController`, `setViewControllers(_:animated:)`, push, the three pops,
    `show(_:sender:)`, `navigationBar`, and the geometry of its view.
  - `UINavigationBar`: `items`, `topItem`, `backItem`, `prefersLargeTitles`, and the item stack of a bar without a controller.
  - `UINavigationItem`: `init(title:)`, `title`, `largeTitleDisplayMode`, `backButtonTitle`, `backButtonDisplayMode`,
    `hidesBackButton`, `setHidesBackButton(_:animated:)`.
  - `UIViewController.navigationController` and `UIViewController.navigationItem`, whose entries stand under `UIKit/UIViewController`.
- An animated change ends at once on the target. What lies between start and end is not specified.
- `api-docs/UIKit.json` holds under this area every member the three class pages list, the members on
  `U/uinavigationbar-legacy-customizations`, the nested types with their members, and the conformances (ADR-0186).
- `UINavigationControllerDelegate` is a name without members, since `delegate` needs the type; its entry stands under
  `UIKit/UINavigationControllerDelegate` with `membersTranscribed` false.
- `UILabel` is declared with `text`, `font` and its two initializers, with entries under `UIKit/UILabel` and `membersTranscribed` false.
  No public API says what text the bar shows or where. A probe can find the label among the bar's subviews by a
  cast to `UILabel` and read both. The bar makes its label through an internal initializer. TextInput R1 also supports
  constructing the label with `init(frame:)`; the coder initializer still traps. Single-line navigation title drawing uses the owner-supplied label color and the existing font outline backend, clipped to its bounds.

- Seven types that members of the bar and the item name are declared without behavior: see "Types declared for the members that name them".

## What must match exactly, and what the system font decides

Exact on the target:

- the stack, the children, the bar's items and the callbacks after each completed push, pop and replacement (N7 to N22);
- the frames of bar and content, and the content's insets, for inline and large titles (N24 to N29);
- the texts of title and back button as public values (`title`, `backButtonTitle`, `items`, and the text of a label that is shown), and
  which item is asked for the back title (D23, N30);
- what follows from no text width: the height and vertical place of a label, its centering, the origin and height of the back button,
  and the square button when no explicit back title is supplied.

Decided by the advance widths of the system font, which the replacement face does not share:

- the frame and the measured width of the title and back labels;
- the width of the back button's hit frame when it holds a text;
- the bar width or the inline title at which a back title is taken or dropped.

The companions named `navigation_font_*` in `UIKit/SystemFont` judge these within that area's tolerance (PROMPT.md §7.3). A
difference there is named in the gaps file and is no defect of this area. The layout rule itself (margins, gaps, padding) is the
oracle's and is to be followed with the widths the target's own face gives.

Outside the target's scope: a stack or view hierarchy read while the oracle's animated transition is unfinished, and label text inside a
structural snapshot, which the target's recorder does not write.

## Declarations

- All three classes and the delegate protocol are isolated to the main actor [NC] [NB] [NI].
- Public overrides have an entry of their own: `UINavigationController.loadView()`, and `init(frame:)`, `init(coder:)` and
  `layoutSubviews()` of `UINavigationBar`, with the URL of the inherited page [inherited]. The class pages do not list these four; the
  entries say what the subclass offers a caller, not that Apple's class overrides the member. Work that needs another
  override belongs in an internal type or an internal hook, since a public one needs an entry first.
- `tintColor` is on the page of the bar and is inherited from `UIView` on the target. It has an entry but no declaration of its own.
- The page gives `delegate` as weak: the implementation must not retain it.
- The three pops that return something, and `popItem(animated:)`, are declared `@discardableResult`. The pages do not show the attribute; it
  only silences a warning for a caller that drops the result.
- `UINavigationItem.encode(with:)` carries out `NSCoding`; its entry cites the requirement's page.
- `UINavigationItem.SearchBarPlacement.inline` is a deprecated static property, not a case.
- The pages give every nested enumeration an initializer from `Int` and no numbers. Each raw-value domain is data of its own and must be
  recorded whole (N1).

## Types declared for the members that name them

These declarations let the members of `UINavigationBar` and `UINavigationItem` that name them build. Every body traps, theirs and that
of those members; nothing here is behavior to match, and each entry gets a compile probe and no value probe.

| Type | Meaning | Entries |
|---|---|---|
| `UIBarMetrics` | which bar metrics a customization applies to: the default or the compact (phone idiom) ones, each with or without a prompt | whole |
| `UIBarPosition` | where a bar sits in its container: not said, bottom, top, or top and joined to the screen's edge | whole |
| `UIBarStyle` | the default look or the dark one | whole |
| `UIBehavioralStyle` | whether a control behaves as on iPad or as on the Mac, or the system decides | whole |
| `UIBarButtonItem` | a button for a bar | type and `init()` |
| `UIBarButtonItemGroup` | several such buttons, with one that can stand for them | type and `init(barButtonItems:representativeItem:)` |
| `UINavigationBarAppearance` | the look of a navigation bar as one object | type and `init()` |

- Sources: [barTypes] [barClasses]. The entries of each type stand under the area with its name, `UIKit/UIBarMetrics` and so on; the three
  classes have `membersTranscribed` false. The area that implements a type takes its entries over and completes them.
- The enumerations are imported ones with a raw type: `Int` for the first three, `UInt` for `UIBehavioralStyle`. `landscapePhone` and
  `landscapePhonePrompt` (deprecated in iOS 8) and `blackOpaque` (iOS 13) are static properties; `blackTranslucent` (iOS 13) is a case.
  The pages point to `compact`, `compactPrompt` and `black` as the replacements; that a static property equals its replacement is not said.
- `UIBarButtonItem` derives from `UIBarItem` and `UINavigationBarAppearance` from `UIBarAppearance`. Neither superclass is declared: the
  item's goal names the types it declares, and these are not among them. The page of `UINavigationBarAppearance` lists no initializer; its
  `init()` is the convenience initializer of `UIBarAppearance`, and the entry has that page as its URL. The target
  declares it as a designated one, since it overrides the initializer of `NSObject`.
- The appearance properties are `@NSCopying` on their pages and in their entries. The target's declarations leave the attribute out,
  since they are computed and store nothing; an implementation must copy on assignment.
- The 39 compile probes for the seven types have oracle goldens and pass on the target. The 31 existing compile probes for
  navigation members that name these types also now pass. These observations establish compilation only.

## Documented behavior

The stack

- D1. A navigation controller is a container that shows one controller at a time. The array is the stack: index 0 is the root, the last
  one is the top and is what is shown [NC] [stack].
- D2. `init(rootViewController:)` makes the controller and pushes the root [init].
- D3. A push makes the controller the top and embeds its view in the interface; without animation the view is simply in its final
  place. The bar is updated with it [push].
- D4. `popViewController(animated:)` removes the top and returns it; the one below becomes active. With only the root on the stack it does
  nothing [pop].
- D5. `popToRootViewController` leaves the root only, `popToViewController` stops at the given controller; both return the controllers
  removed [popTo]. The order of that array is not said.
- D6. Assigning `viewControllers` is `setViewControllers` without animation [stack].
- D7. `setViewControllers` replaces the stack whole. Animated, it makes one transition: a pop if the new last one is in the stack below the
  top, none if it is the top already, a push if it is not in the stack. After it the stack is the new array [set].
- D8. `visibleViewController` is the top, or a controller presented modally over the navigation controller [visible].
- D9. `show(_:sender:)` pushes, much as `pushViewController` does [show]. The page does not say whether with animation.
- D10. `UIViewController.navigationController` is the nearest ancestor that is a navigation controller, nil where there is none [vcNav].

Items

- D11. Each controller has one `UINavigationItem` of its own, made at the first access. It is independent of the view, and the default one
  shows the controller's title [vcItem].
- D12. Assigning `UIViewController.title` updates the title of its navigation item where it has one [vcTitle]. A title
  assigned to the item takes the place of the controller's in the bar [NC].
- D13. `UINavigationItem.title` is nil by default [itemTitle]; `init(title:)` is the designated initializer [itemInit].
- D14. The bar keeps a stack of items: the last is the top item, the one before it the back item, nil when there is only one [items].
- D15. A controller's bar gets its items from the controllers on the stack [NC] [NI]. The controller makes the bar, is its delegate, and
  an app must not change the bar's frame, bounds, alpha or subviews [bar] [NB].
- D16. On a bar without a controller, push and pop change the item stack, pop returns the item removed [barPush], and `setItems` follows the
  same rule as D7 [barSet].

Title

- D17. The title of the top item stands in the center of the bar [NC] [barPush].
- D18. `prefersLargeTitles` lets the bar put the title out of line in a larger font; false keeps every title inline, whatever the item
  says [large] [mode].
- D19. With it true, `largeTitleDisplayMode` decides for the item: `always` large, `never` small, `automatic` (the default) the same as
  the item before it [mode]. What `automatic` gives for the root item is not said.
- D20. `inline`, from iOS 17, is described as a large title for the topmost item that turns into `always` when there is a back button
  [mode]. The wording leaves the layout open.
- D21. With a scroll view in the content, the large title stands at the top of the content and moves into the bar as a person
  scrolls [sample].

Back button

- D22. Every item but the root's gets a back button at the leading edge, unless leading items replace it [NC].
- D23. The text of the back button comes from the item below the top: `backBarButtonItem` first, then `backButtonTitle`, then `title`, then
  a generic word [back] [itemTitle].
- D24. `backButtonDisplayMode` of that lower item: `default` tries its own title, the generic one, then none, as space allows; `generic`
  skips its own; `minimal` shows the indicator alone [backMode]. The overview of the class says instead that the default back
  button shows an image [NC]. The two do not agree on whether a text is seen; N30 decides.
- D25. `hidesBackButton`, false by default, hides the button while its own item is the top [hides].
- D26. A tap on the back button pops the top controller [NC]. No probe can tap in the oracle's host app (ADR-0262). On the
  target a unit test written after this point shows it, and the gaps file names it as not verified.

Geometry

- D27. A navigation controller's view holds the bar and the view of the top controller [NC]. No page gives a height or frame.
- D28. The bar is translucent by default and the content extends under it: `edgesForExtendedLayout` is all edges by default
  [edges]. The content learns what is covered from its safe area.
- D29. `automatic` inset adjustment always adjusts vertically for the content scroll view of a controller in a navigation controller
  [behavior] (D14 of `docs/spec/UIKit/UIScrollView.md`).

The label

- D30. `UILabel.text` is nil at first; `font` is the system font at 17 points at first and after nil is assigned [label].

## Unspecified: confirm with a probe

A, B, C and D are plain controllers with a colored view of class `UIView`. "The log" is the order of `loadView`, `viewDidLoad`, the appearance
callbacks with their argument, the layout callbacks, `willMove(toParent:)`, `didMove(toParent:)` and the safe-area callback, over all
controllers and the return of the call. "Shown" means that the navigation controller is the root of a visible window of the screen's size.

Values

- N1. The raw value of each case of `LargeTitleDisplayMode`, `BackButtonDisplayMode`, `ItemStyle`, `SearchBarPlacement`, `Operation` and
  `NSToolbarSection`, each domain whole, and `init(rawValue:)` one below and one above it: nil, or a value.
- N2. Defaults of a new `UINavigationItem(title:)` and of a new controller's item: `title`, `largeTitleDisplayMode`, `backButtonTitle`,
  `backButtonDisplayMode`, `hidesBackButton`. And of a new bar: `items` (nil or empty), `topItem`, `backItem`, `prefersLargeTitles`, `frame`.
- N3. `backButtonDisplayMode` and `largeTitleDisplayMode` read back after each case was assigned; `setHidesBackButton` with both flags read
  back at once.

Titles and items of a controller

- N4. The controller's title and the item's in each order: title set before the first access of the item, after it; item title set, then the
  controller's title set, then set to nil. Whether the item's assignment changes `UIViewController.title`. Copy at the moment of assignment
  or a live fallback gives different results for "item title set, then nil".
- N5. The same item object from each access, and the same object in `navigationBar.items` after a push.
- N6. `navigationController` of: the navigation controller itself, the root, a child of the root, a controller in two nested containers where only
  the outer is in a navigation controller, a popped controller after the pop, and a pushed one inside its `viewDidLoad` and
  `willMove(toParent:)`.

Stack

- N7. After `init(rootViewController:)` and no view: `viewControllers`, `children`, `topViewController`, `visibleViewController`, the
  root's `parent`, `isViewLoaded` of both, and the log so far.
- N8. `UINavigationController()` with no root: the same properties, then a first push, before and after it is shown.
- N9. Two pushes before anything is shown, then shown: which views are loaded, and the log. Only C loads, or A and B too.
- N10. A push without animation while shown: what has changed when the call returns (`viewControllers`, `topViewController`, `children`, bar
  items, the views in the hierarchy), and what comes only after a layout or a run-loop turn. The log, with `isMovingToParent` in B and in A.
- N11. The same for each pop: the returned value, the returned order for two or more controllers, the log, `isMovingFromParent`, and whether the
  popped view is out of the hierarchy and the popped `parent` nil at the return or later.
- N12. A pop with only the root, popping to the root at the root, and popping to the top itself: nil or an empty array, and no callback.
- N13. Animated push and pop, read at the return and after the run loop has settled: end state equal to the case without
  animation or not, and the log's order with the argument true.
- N14. Two pushes in one turn without animation; a push followed by a pop in one turn; an animated push followed at once by one
  without animation. The end state and which controllers appeared.
- N15. `setViewControllers` without animation for: [D, A, B] over [A, B, C] (the case of the page), the same array again, the same
  top with another array below, a reversed stack, and the empty array. The stack, the bar items, the log, and whether a controller that was
  never the top loads its view.
- N16. The same [D, A, B] with animation, after it settled.
- N17. Assigning `viewControllers` gives the log of N15 or another.
- N18. `show(_:sender:)` on the navigation controller while shown: the stack, and whether the callbacks carry true or false.
- N19. `visibleViewController` while a full-screen controller is presented by the navigation controller, by the top controller, and after its
  dismissal. And when the presented one is a navigation controller itself: it, or its top.
- N20. A push from the root's `viewDidLoad`, `viewWillAppear` and `viewDidAppear`: the end state and the log.
- N21. The navigation controller taken out of the window by replacing the root of the window: only the top gets callbacks, or all.
- N22. Children's order in `children` against `viewControllers` after N15's reversed stack.

Bar without a controller

- N23. `items`, `topItem`, `backItem` after two pushes, one pop, a pop with one item, a pop with none, `setItems(nil)`, `setItems([])`, and an
  assignment to `items`. Whether a pop of the last item succeeds.

Geometry. The pinned device is 402 by 874 with root insets 62, 0, 34, 0 (`docs/spec/UIKit/UIViewController.md`, I1, golden `root_safe_area`).

- N24. Shown with one controller and a title, inline: the bar's frame in the navigation controller's view; its `bounds`; the frame of the
  content's view in the window; `safeAreaInsets` of the content, of the navigation controller's view and of the bar.
  The insets tell whether the content's top is the bar's lower edge.
- N25. The same with `prefersLargeTitles` true and the item `automatic`, `always`, `never` and `inline`, each a probe.
- N26. With large titles: a pushed second item in each mode over a root in each of `automatic`, `always` and `never`, then popped. This shows what
  `automatic` takes over, and from which item: the one below in the stack, or the one shown last. `setViewControllers` with several
  at once tells these two apart.
- N27. Changes while shown: `prefersLargeTitles` switched on and off, `largeTitleDisplayMode` changed, the title set from nil to a text and
  back. Read at once, after `layoutIfNeeded()`, and after a run-loop turn. Whether a large bar keeps its height without a title.
- N28. The content's view as a `UIScrollView` with its default adjustment, with small and with tall content, inline and large: `contentOffset`,
  `adjustedContentInset` and `safeAreaInsets` after showing; and a scroll view as a subview filling a plain content view. A large title may
  change the top inset or not. Then the same after a push over it and the pop back.
- N29. The geometry outside a shown window: the navigation controller's view given a size and laid out with no window (bar frame, content
  frame, insets); in a window of 320 by 600 at the origin; and as a child of a plain controller, filling it, and as a child that starts 100
  points below the top, where the status-bar inset may or may not count.

Title and back button as seen. For the labels, walk the subviews of the bar depth first, take each `UILabel`, and record its text,
`font.pointSize`, its bounds converted to the bar, and whether it or an ancestor up to the bar is hidden or has alpha 0.

- N30. Labels for: a root with a title; B pushed over A with both titled; with A's `backButtonTitle` set before the push; with A's
  `backButtonDisplayMode` in each case; with A untitled. The answers to tell apart: a back text exists and which, or the button has the
  indicator alone.
- N31. Labels with a large title, and for the same item shown inline after a push of a `never` item. Both labels may exist at once, one
  of them hidden or transparent: the record of visibility decides which counts.
- N32. Titles of unequal length at the inline size, one too long for the bar, with and without a back button: the label's frame is centered in
  the bar, or shifted, or limited. Text with a composed character and a title of the empty string, against nil.
- N33. The title after `navigationItem.title` and after `UIViewController.title` changes while shown, read at once and after a layout.
- N34. The place of the back button through `navigationBar.hitTest(_:with:)` on a grid of points in the bar: the result is the bar, nil, or another
  view, and for another view its bounds converted to the bar. For a root, for B over A, and for B with `hidesBackButton` true, set before
  the push, after it, and through `setHidesBackButton` with each flag. A hit view is recorded by these relations, never by its class.
- N35. The back button's hit region for a short, a long and an absent back title: it grows with the text or stays.

Structural snapshots

- N36. By `r.snapshotCurrent` of the navigation controller's view while shown, each a probe: an untitled root inline; an untitled root large; B
  over A, both untitled, with `hidesBackButton` true; the same with the back button; a titled root inline; a titled root large; after a pop.
  Order of bar and content among the subviews is part of the answer.

Each as a probe of its own, since the process may end. If it does, only that fact and the precondition are recorded (R66).

- N37. A push of a controller that is on the stack already; a push of a navigation controller; `setViewControllers` with one controller twice;
  `popToViewController` with a controller that is not on the stack; `navigationBar.pushItem` and `setItems` on a controller's own bar.

## Notes for the probes

- Set window frames explicitly and hide the window at the end. Drive the run loop less than one second in all.
- Read model values, never `presentation()`, and no intermediate value of an animation.
- The bar's private subviews have no documented structure. Nothing may depend on a private class name; N30 to N35 use public types only.
- A snapshot leaves nodes of private classes out of the comparison but keeps their public descendants. `UILabel` and `UIImageView` have entries,
  so on the oracle the labels and any image of the back button are nodes of the record. When these probes were written the target
  recorded no label text and had no `UIImageView`, so the snapshots without labels or a back button are apart from those with
  them; the values of N30 to N35 are what compares the titles and the button.
- Whether the glyphs of the title are drawn is not asked: no probe samples pixels of the bar.
- `isNavigationBarHidden`, the toolbar members, `prompt`, `titleView` and the subtitles trap on the target; no behavior probe touches them.

## Not probed

- The raw values of `UIBarMetrics`, `UIBarPosition`, `UIBarStyle` and `UIBehavioralStyle`, and which case `landscapePhone`,
  `landscapePhonePrompt` and `blackOpaque` equal. No rule generates them, so whoever implements a type must record its domain whole:
  `rawValue` of every case and deprecated name, and `init(rawValue:)` one below the least and one above the greatest value.
- The nodes of a back button that shows a text: a snapshot of B over A with A's `backButtonTitle` set would settle them. The image
  views' `image`, its rendering mode and the chevron's shape, and the white tint under a dark interface style: reading `image?.size`,
  `image?.renderingMode` and the snapshot in dark style would.
  Neither was asked in the item `UIKit/NavigationBackButtonTree`, raised there as two review findings: its goal adds and changes no
  probe, keeps main's behaviour for what the goldens and the recorded tree leave open (a button with a text draws no indicator) and
  names it in the gaps file. Later probes would need the following. For the button with a text, a short and a long title that still
  fits, each a probe of its own: the frames, tint and hidden ancestors of the `UIImageView` and `UIView` nodes under the bar. Widths
  that follow the title belong to the system face (see "What must match exactly"), so the strict record takes only what no text
  width decides. For the image views of a button without a text: `image?.size`, `image?.scale` and `image?.renderingMode.rawValue`
  of the hidden and of the visible one, and the same screen under `overrideUserInterfaceStyle = .dark` for the white tint and the
  white view.
- The behavior of the trapping members that name the seven declared types, their defaults included.
- A tap on the back button, a swipe back, and the menu of a long press (D26). Only a person's touch settles them.
- Two or more windows, rotation, and any device but the pinned one.
- Where the leading margin changes between 402 and 403 points for fractional widths: a bar of 402.5 points would settle it.
- Titles with characters outside the repertoire of the test faces.
- A push, pop or replacement made from inside a callback of another one: the callback order when `willMove(toParent:)` or
  `didMove(toParent:)` assigns a new stack, and two consecutive pops asked from the appearance callback of the incoming or of the outgoing
  controller. The invariants stated below hold on the target and are the target's choice until a probe records these calls.

### Reentrant changes on the target

Stack assignment can call client code from willMove and didMove. A replacement superseded by a nested replacement stops reconciling its old array; containment is reconciled against the actual children. The target unit test `testReentrantNavigationStackReplacementKeepsContainmentConsistent` checks insertion and removal reentrancy and consecutive pops requested from the incoming or outgoing appearance callback. Finishing an outgoing controller’s removal must preserve a second removal scheduled by either callback, so each detached controller receives its own moving-from-parent disappearance flags and completion. The nested-pop journals are target unit-test invariants; no oracle probe records them yet.

If an app pops the displayed controller without animation and transfers it directly to another container in the same window before layout, the deferred navigation transition leaves the transferred controller's view, containment and appearance intact. This is a target invariant tested by `testDeferredPopPreservesReparentedControllerAndView`, including the appearance of a child subsequently added to the transferred controller. The general same-window transfer observation A23 in `docs/spec/UIKit/UIViewController.md` (`settled_child_move_between_containers`) records no appearance callbacks during a direct transfer between settled containers. The navigation-specific pop followed by transfer in one turn has no oracle observation.

If a second navigation controller accepts the popped controller before the first navigation controller lays out, but its view remains in the first controller, the first controller still delivers disappearance when removing the view. Appearance is delivered again when the second controller shows it. `testDeferredPopDisappearsBeforeJoiningAnotherNavigationStack` checks this target invariant with both a visible and an offscreen destination. The exact inter-stack callback order has no oracle observation.

## Probe coverage

The compile probes reference the entries with a `compileProbe` assigned to this area, including the delegate and label declarations.
The public behavioral probes cover N1–N37: enum domains, item defaults and round trips, title assignment and identity, containment,
stack replacement and lifecycle callbacks, modal visibility, standalone bar operations, detached and window geometry, scroll insets,
label text and visibility, hit relations and snapshots. The calls in N37 have separate probes because a rejected call could end the process.
Animation probes record the state at return and after a bounded run-loop interval. The label observations use the bar's own labels;
the standalone frame initializer is covered for responder behavior by TextInput R1, and the coder initializer remains outside the implemented behavior.

The back-title source is also observed before and after replacing the controller below an unchanged top controller
(D14, D23, N15 and N30). The public probe `back_title_after_replacement` records the identity and explicit title of the
bar's back item and the visible label texts, with short, distinct titles. The holdout coverage includes the same replacement
behavior with different titles. Neither observation records label widths or frames. All public probes have goldens.
The `back_title_after_replacement` golden confirms that the bar's back item changes to the replacement predecessor, the
top item keeps its identity, and the requested back title and visible back label change from "Oak" to "Bay" while
the visible top title remains "Map". The target updates the bar's item stack and lays out its labels even when the displayed
top controller's identity does not change.

### Landing pass-rate comparison

This record predates the declaration of the seven bar types. The planner's decision of
2026-12-20 in `DECISIONS.md` asked for them; 31 of the 43 compile probes counted here name only types that are declared now, and twelve still wait.

The repeated public judge reported 277/321 PASS. The 44 failures consist of the 43 compile probes awaiting types
and the pushed-back structural snapshot listed in the gaps file. These make up 13.7% of the public denominator.
The protected coverage samples navigation behavior and has no compile probes. Reapplying the existing comparator
to the cached landing results confirms the rejected comparison and that the public failure fraction is the larger one.
The coverage imbalance accounts for the rejection. The protected observations are under
`conformance/holdout/` and `conformance/goldens/_holdout/`.

The item's goal preserves the gaps and their probes and goldens. Adding observations of unavailable
types to the protected sample would duplicate excluded behavior to affect the pass-rate comparison. The original
compile inventory and behavioral observations remain necessary for their later implementation. The comparison identified
no additional in-scope behavior requiring correction.

After the declarations and their compile-probe goldens, the build succeeded and the public judge reported 347/360 PASS and
13 FAIL. All twelve compile probes waiting for further types and `snapshot_pushed_back` remain as named in the gaps file.
The public failure fraction is now 13/360. The landing judge must evaluate the new result.

## Ended the process

Oracle request `001797759264156-dbb49288` observed the following calls terminating the app with an uncaught exception.
All receivers were in a visible window with a navigation controller containing one plain root controller A.

- `nav.navigationBar.pushItem(b.navigationItem, animated: false)` and `nav.navigationBar.setItems([b.navigationItem], animated: false)`
  terminated for a controller-managed bar. Precondition: mutate the item stack directly only on a standalone bar.
  `managed_bar_before_mutation` records the managed bar immediately before either call. `bar_push_pop` and `bar_replace_items`
  exercise the corresponding valid operations on a standalone bar, and `push_shown` and `replace_stack` exercise controller-mediated changes.
- `nav.pushViewController(a, animated: false)` terminated when A was already on the stack. Precondition: the pushed controller
  must be absent from the stack. `push_duplicate_before` observes the occupied stack before the call, and `push_shown` pushes a distinct B.
- `nav.pushViewController(UINavigationController(rootViewController: b), animated: false)` terminated with a nested navigation controller
  as the argument. Precondition: a pushed controller must not itself be a navigation controller. `push_navigation_before` observes
  the two separate stacks before the call, and `push_shown` exercises a plain controller instead.
- `nav.setViewControllers([a, b, a], animated: false)` terminated with duplicate controller identities. Precondition: every member
  of a replacement stack must be distinct. `replace_duplicate_before` observes the proposed stack before replacement,
  and `replace_distinct_boundary` uses a distinct final controller.


Oracle request `001797763376785-7c1352c5` also terminated the process when a navigation controller with a titled root
was shown with `navigationBar.prefersLargeTitles = true` and the root's `largeTitleDisplayMode` set to
`UINavigationItem.LargeTitleDisplayMode(rawValue: -1)` or raw value 4. Precondition: use a documented large title display mode when laying out a bar
with large titles enabled. Merely constructing and storing the unknown value succeeds, as `large_title_unknown_raw`
records. `large_unknown_before_negative` and `large_unknown_before_above` observe the controller's stored mode and
stack before enabling large titles or showing the window. `large_known_layout_lower` and `large_known_layout_upper`
show the nearest valid raw values (0 and 3) with the same title and record the labels. Those four public probes have goldens that confirm the observation.

## Oracle observations used

- N1: the six `*_raw_values` goldens record consecutive raw values beginning at zero in declaration order, except search placement: automatic 0, integrated (and inline) 1, stacked 2, integratedCentered 3, integratedButton 4. The initializers preserve both neighboring unknown raw values; the target uses the same open-raw-value representation as UIModalPresentationStyle.
- N2, N3: `item_defaults`, `bar_defaults`, `item_mode_roundtrip`, and `item_hide_flags` show the default automatic large-title mode, default back display mode, nil back title, visible back button flag, and empty non-nil standalone bar items.
- N4–N6: `title_after_item`, `title_before_item`, `ancestor_navigation` show independent item identity and propagation of controller title assignments, including nil; navigation ancestry is nil for the navigation controller itself.
- N7–N9: `root_initialization`, `empty_initialization`, `push_before_show` show that a root or pushed controller is contained before its view loads. Only the top loads when shown.
- N11–N12: `pop_to_root`, `pop_root_boundary`, `pop_missing` show removal order from lower to higher stack index and nil when no controller is removed.
- N19: `visible_presented_navigation` records the top of a presented navigation controller as visible.
- N23: `bar_pop_last` and `bar_replace_items` show that a standalone bar can pop its last item and nil assignment becomes an empty array.
- N24–N26: `geometry_inline`, `geometry_large_always`, `geometry_large_automatic`, `geometry_large_inline`, `geometry_never_to_inline`, `geometry_never_to_automatic` show 54-point inline and 106-point expanded bars. Inline mode is small at the root and large with a previous item. Content fills the root and its safe-area top is the bar's bottom. The offscreen fallback in `geometry_offscreen` is 44 points at y=10, without a content safe-area adjustment. `geometry_child_100` gives y=10 for a visible child with no top safe inset.
- N30–N35: `labels_back_default`, `labels_back_generic`, `labels_back_minimal`, `labels_large_to_inline`, `labels_empty`, `labels_nil`, `hits_back` show no implicit back-title label, 17-point inline title and 34-point large title with hidden inline title, no inline labels for nil or empty text (`snapshot_root_untitled_large` records a single space in the large label), and a 44-by-44 back hit region at x=16 when no explicit back title is supplied. `labels_custom_back_title` also records a 17-point back title label when one is supplied explicitly; `hits_short_back` and `hits_long_back` record wider buttons of 81.333333 and 205.666667 points respectively. This contradicts the documentation's suggestion that the default mode displays back text. The oracle font widths are not established by the available system font substitute.

- N10–N14: `push_shown`, `pop_shown`, `push_pop_one_turn`, `two_pushes_one_turn` observe a committed stack before attachment and appearance callbacks, with nonanimated attachment occurring on the next layout turn. The revised `push_animated`, `pop_animated`, and `show_controller` goldens record completed appearance callbacks with the animated flag true. `replace_animated` and `mixed_pushes_one_turn` also record an intermediate return stack while animation is still active, which differs from the target scope.
- N28: `scroll_root_200_inline`, `scroll_root_200_large`, `scroll_root_1400_inline`, and `scroll_root_1400_large` confirm that the content scroll view adjusts vertically even when its content is shorter than the viewport.

- N32: `labels_long_title` records the text without its trailing space and caps the rendered label to the bar's margins. `labels_long_title_pushed` leaves 72 points on the leading side for the back button.

### Follow-up oracle observations

- The inline title under a large title is transparent at rest: `value_root_titled_large` and `labels_large_to_inline` record the
  17-point label as invisible, while an inline-mode bar records it visible (`labels_root`). The tree of
  `SwiftUI/NavigationStack/append_three_batch` puts alpha 0 on the label's outer title container, three levels above the
  `UILabel`, with the label and every other ancestor at alpha 1 and nothing hidden; step `launch` of
  `apps/clean-architecture-swiftui/recorded-trees.json` shows the same container. The target's container is the label's direct
  superview, and it carries that alpha.
- N30–N33: each label record now retains its text, visibility and frame and adds the font's ascender, descender and line height, the
  text size measured with `NSString.size(withAttributes:)`, the bar's safe rectangle and the label container's frame. The leading,
  trailing and center offsets and the differences between measured size and label size distinguish alignment and clipping from font-dependent
  widths. The measurement API and metrics are documented in `docs/spec/UIKit/UIFontTextStyles.md` (D10, D11, D17). These are observations
  of the system font selected by the bar, so absolute widths may still differ with the target's substitute face.
- N35: the explicit back-title probes use a one-character title, short and medium titles, and successively longer titles. They record
  the matching label's font metrics, measured width and frame, and the union of descendant hit frames sampled in the leading half of the bar.
  The measured title widths and combined hit widths distinguish fixed padding from a maximum width or loss of the textual label.
- N13–N18: the animated push, pop, replacement, mixed push and show probes retain the returned model stack and record the full state and
  callback journal after the destination appears and the outgoing controller disappears, with a bounded run-loop wait. In a mixed push the
  destination is the actual top controller, since the earlier oracle result had only B on the stack. The completion flag exposes any timeout.
  The intermediate attachment and appearance observations remain covered by the nonanimated probes. The new goldens confirm completion. Push and show send isAppearing and layout before didDisappear and didAppear. Pop back to an already laid-out controller sends no additional layout callbacks. `replace_animated` records the departing controller receiving didMove(toParent:) with a non-nil parent before willDisappear and reporting isMovingFromParent false during both disappearance callbacks, then didMove(toParent:) with nil. This is the animated replacement of a displayed controller when an existing controller becomes the top, distinct from the prefix pop in `pop_animated` and nonanimated `replace_stack`.
- N28: the subview scroll cases explicitly set the scroll view's frame to the controller's bounds. They no longer assign an autoresizing mask; their new goldens confirm the same navigation content insets for both short and tall scroll subviews.
- N36, back button: `snapshot_pushed_back`, and the pushed screens of `SwiftUI/NavigationStack` (`push_untitled`, `value_link`,
  `initial_multiple`, untitled, titled and under a large title), record below a 44-by-44 back button without a text, after the bar's
  plain `UIView` of 402 by 54 points: under a hidden ancestor an image view at (0, 8 1/3) of 19 2/3 by 28 points with a white tint and a
  white view at (44, 0) of 0 by 44; then, in a 44-by-23 container at y 10 2/3, an image view at x 13 2/3 of 16 1/3 by 23 points with the
  inherited tint. A root records none of them. No snapshot records a back button with a text, and none records an image or its shape.
- N36: separate public value probes repeat the snapshot setups for titled, untitled-large and popped roots and record the label values. The original
  structural snapshots remain intact, including their label nodes and text fields. The target snapshot recorder's missing text support is a known gap.
- N32 and N1: leading whitespace, an embedded newline and whitespace-only titles have distinct label probes. For both title and back-button
  display modes, unknown raw values immediately outside the domain and 42 are tested for construction and assignment; neighboring unknown raw values
  also have individual shown-layout probes when construction succeeds. The oracle confirmed construction and storage for both modes; the unknown back-button modes were accepted in the shown layout. The unknown large-title layouts ended the process, as recorded above.

The new `labels_leading_whitespace`, `labels_embedded_newline` and `labels_whitespace_only` goldens show that surrounding whitespace is trimmed, embedded line breaks remain in the label text with a single-line frame narrower than the full measured string, and a whitespace-only title is quoted with curly quotation marks. `large_known_layout_upper` shows a 34-point title within the inline bar for a root in inline mode. `back_unknown_layout_negative` and `back_unknown_layout_above` show only the top title label even with an explicit back-button title and an unknown display mode.

The goldens `hits_one_character_back`, `hits_short_back`, `hits_medium_back` and `hits_long_back` give minimum explicit-title button width 81 1/3, then a total width of label width plus 51 1/3 points. The short label is centered in the additional minimum-width space, and explicit titles which are too wide are omitted (`hits_wide_back`, `hits_very_long_back`). Those probes do not give the fit boundary, which the `navigation_font_fit_*` goldens below bracket.

The title containers are observed in `labels_root`, `labels_large_to_inline`, `labels_custom_back_title`, `labels_long_title_pushed` and `large_known_layout_upper`: a centered inline label has a centered container, the expanded large title has a full-width lower container of height 52, and the explicit back-title container begins at y=6 with height 32 1/3. The absolute font-dependent measurements still differ between the configured substitute face and the oracle despite the new measurement records.


### Split navigation layout and system font measurements

The absolute widths and font metrics of title labels and explicit leading buttons depend on the system face. Their companion probes
in `UIKit/SystemFont` use `TextMeasurement` records, to which the SystemFont tolerance in PROMPT.md §7.3 applies. The navigation probes
record label text, visibility, point size, vertical position and container height, and the geometric relations of centering, clipping,
measured width and margins. Absolute label sizes, margins, container sizes and font metrics are in the companion measurements. The strict navigation records use the ordinary geometry tolerance for coordinates
and exact comparison for strings, flags and point size.

The explicit back-title measurements now include the requested 17-point system-font width even if the label is absent, and the width
of the inline title when present. The combined button frame starts from a hit inside the leading control and unions intersecting hit
frames narrower than the bar, excluding the full-width background. The new fit cases keep three back titles fixed across a short, long
and nil inline title, bracketing the earlier observed acceptance and rejection. Their navigation probes record text visibility, the
label's relation to the measured width and button, and the button's origin, height and square shape. The SystemFont companions record
requested width, label width and button width, including the minimum-width cases and dropped labels. These separate the fit boundary
from font substitution and preserve the inputs needed to derive padding.

The mixed animated push and animated replacement now record the completed journal and state only. The intermediate model arrays
from the previous goldens are historical observations outside the item's specified end state.

The titled, untitled-large and popped-root structural probes now record the order of the actual bar and content in the mounted
hierarchy, attachment, bar visibility and geometry, and the actual content subtree with `snapshotCurrent`. The explicit label value
records and their SystemFont companions cover text and font-dependent label frames. Full snapshots of a title label cannot use the
SystemFont tolerance for their text and frame fields, because the comparator applies that tolerance to `TextMeasurement` records
only. The full, untitled inline pop snapshot records the whole mounted navigation hierarchy with no title labels. The prior full
snapshot observations remain in the oracle history. The existing untitled inline and hidden-back-button snapshots also remain.

The latest `UIKit/SystemFont/navigation_font_hits_fit_short_near_high` and `navigation_font_hits_fit_nil_near_high` goldens show a 288 2/3-point button for a requested title measured at 231.317871 points using the plain system font, including a 237 1/3-point label. With an inline title measured at 33.319336 points the explicit button is present; `navigation_font_hits_wide_back` rejects the same requested title with a 61.143555-point inline title. All three long-inline-title cases omit the explicit back title. The target uses a fit rule reserving the observed 16-point outer margins and 12-point content spacing on both sides of the inline title, so the leading button plus inline title must fit into the remaining width. This is a layout rule consistent with these observations; the fit goldens cited below bracket the rejection boundary. The label uses the bar's 17-point back-title font and back-label padding observed in N35. The newer descriptor observations below refine the font selection. Button sizing and centering use whole display pixels at the pinned scale.

### Boundary and font-selection follow-up oracle observations

- `labels_embedded_newline` now observes balanced margins, centered placement, and whether the label frame matches the width and height
  measured for its first line using the label's own font. It retains the full label text and clipping relation. The absolute margins
  remain in `UIKit/SystemFont/navigation_font_labels_embedded_newline`.
- N35: the new `UIKit/SystemFont/navigation_font_fit_*` probes hold the requested back title fixed at the same text whose earlier
  shown button was 288 2/3 points wide. At width 402 they vary the inline title across the observed short/long transition, including
  successive small changes in glyph widths. With inline titles "Map" and "Chapter" they vary the window and bar width in small steps,
  including one-point steps around the provisional budget inferred from the earlier measurements. They record actual bar width,
  both requested title widths using the regular and semibold system fonts, the actual inline label's measured and frame sizes, the
  presence and geometry of the back label and leading button, and the labels' descriptor traits. They can distinguish a fixed title
  limit from dependence on the inline title and the available bar width. Absolute font measures remain in the SystemFont area.
- The four SystemFont companions identified by the latest judge now also record the actual label font's `fontDescriptor.symbolicTraits`
  and descriptor point size. They compare the traits and font equality to regular, medium, semibold and bold system font candidates
  of the same point size, using the public descriptor operations documented in `docs/spec/UIKit/UIFontTextStyles.md` (D4, D14–D15).
  No literal face name is compared. Symbolic traits alone need not distinguish adjacent weights, so the candidate comparison can help
  identify selection of a different font separately from a difference in substitute-face measurements. The new fit probes record
  the same observations. The new goldens show that both back-label descriptor traits and actual font equality are distinct observations.

### The fit rule and the label fonts

The latest `UIKit/SystemFont/navigation_font_fit_map_fine_379` and `navigation_font_fit_map_fine_380` goldens bracket the transition between rejection and acceptance at 379 and 380 points for the 288 2/3-point leading button and 34.470595-point inline title. `navigation_font_fit_width_414` rejects and `navigation_font_fit_width_418` accepts the same leading button with a 64.16101-point inline title. The leading origin is 16 at 402 and below, and 20 from 403 onward (`navigation_font_fit_width_402`, `navigation_font_fit_chapter_fine_403`), so the fit budget is consistent with two outer margins and two 12-point title gaps. The target uses the wider margin when the bar exceeds the pinned screen width; the transition for fractional widths or other screens is not established. The inline-width series at 402 accepts 53.192547 points and rejects 59.105364 points (`navigation_font_fit_inline_3`, `navigation_font_fit_inline_4`), consistent with the same budget. These binary decisions depend on the actual font widths, so a one-point oracle boundary need not be a one-point boundary for another font face.

`navigation_font_hits_medium_back`, `navigation_font_labels_custom_back_title`, and `navigation_font_fit_map_fine_380` give the explicit back-label font no bold symbolic trait, matching the descriptor traits of regular and medium and differing from semibold and bold. The actual 17-point font compares unequal to all four ordinary factory candidates, while its measured width is between plain and semibold in the fit examples. The target selects a medium-weight substitute face for the distinct navigation configuration. The inline label uses the bold symbolic trait and measured semibold size; the 34-point label also has the bold trait (`navigation_font_value_root_untitled_large`). Both have inequality to the four ordinary factory candidates in their respective probes. The configuration is preserved by font copies and descriptor construction. Exact back-title weight, tracking and the effect of the configuration on arbitrary glyph advances are not established by descriptor-trait equality alone.


### Font-relative back-title acceptance

The earlier width sweeps established the boundary for the simulator's face, with the actual label fonts and button widths recorded
in the goldens cited above. A substitute face can have a different boundary even when the same fit rule is applied. The strict
`hits_wide_back` now uses the same explicit back title over a much longer inline title, so its combined width is well beyond the
pinned bar's capacity. Its prior near-boundary inputs remain in `UIKit/SystemFont/navigation_font_hits_wide_back`.

Each SystemFont fit probe now first shows the same explicit back title over "Map" at the pinned width, where prior goldens establish
that the label is present. It retains both actual label fonts and the leading button's measured width from that calibration. It then
shows the original inline title in the original test window and records the test bar width, ordinary system-font measurements,
calibrated descriptor traits and label/button sizes, and the actual inline label's measurement and geometry. The required width
is the measured calibrated button width plus the inline title measured with the calibrated inline font, twice the observed leading
margin of the test button, and two 12-point gaps. The SystemFont record of the required width preserves the measured threshold;
the exact boolean compares the actual visible back-label count with the sign of available width minus required width. Additional
relations check the button width (calibrated width if the title fits, square if omitted), and check any shown label against the
calibrated label's font traits, measurement, and frame size. The calibration records exist regardless of the later decision.
The original raw decisions and measured boundaries remain in the previous oracle results. 

Both windows are hidden and detached at the end of their respective observations; every probe drives the run loop for a total of
0.24 seconds. No font name or private class is needed to calculate the fit. A failure to calibrate or find the leading control is
recorded explicitly. The fresh oracle goldens record the calibrated fit relations. The target public judge passes all of the revised font-relative fit probes and `hits_wide_back`, in addition to the revised `labels_embedded_newline` probe.

### Layout rule of the title and back labels

Points at scale 3; `ceil3(v)` is `ceil(v * 3) / 3` and `floor3(v)` is `floor(v * 3) / 3`. `W` is the bar's width and `M`
its side margin; y is measured from the bar's top. Large-title mode is the state with the 106-point expanded bar (N24–N26).
Margins and widths are cited from `UIKit/SystemFont/navigation_font_*`, vertical positions from `UIKit/UINavigationController`.

- `M` is 16 on a bar no wider than the pinned 402-point screen and 20 on a wider one (`fit_width_402`, `fit_chapter_fine_403`).
- Inline title: the label is `ceil3(text width)` wide, at most `W - left - M`, and 62/3 high. Its y is 35/3, or 80/3 in large-title
  mode (`value_root_titled_large` records 26 2/3), where its container is transparent. `left` is `M`, or with a back
  button its trailing edge plus 12. The label's x is `floor3((W - width) / 2)`, moved to lie between `left` and `W - M - width`.
  `labels_root` records margins 172 2/3 and 173 for a 56 1/3 label, `labels_custom_back_title` 168 2/3 and 169 for 64 1/3, and
  `labels_long_title_pushed` margins 72 and 16 for a 314 label.
- Large title: x is `M` (`value_root_titled_large`: leading margin 16), the label is `ceil3(text width)` wide within the margins and
  122/3 high. In large-title mode its y is 173/3 (`value_root_titled_large`: 57 2/3 in the 106-point bar) and its container is the
  bar's width and 52 high, at the bar's bottom. A large title in an inline bar (a root whose item's mode is inline, with
  `prefersLargeTitles`) is at y 5/3 (`large_known_layout_upper`: 1 2/3).
- Back button without a shown title: 44 by 44 at x `M`.
- Back button with a title: with `w = ceil3(text width)` in the 17-point back font, the button is `max(81 1/3, w + 51 1/3)` wide.
  The label is `w` wide at x `34 1/3 + e` within the button, `e` being half the width the 81 1/3 minimum adds, rounded up to a third
  (`hits_one_character_back`, `hits_short_back`, `hits_long_back`; `labels_custom_back_title` records a leading margin of 50 1/3).
  The label is 61/3 high at y 12, in a container at y 6 of height 97/3 (`labels_custom_back_title`).
- The title is shown only if `button width + inline title width + 2 * (M + 12) <= W`; otherwise the button is the 44-point square
  and no back label exists. The `fit_*` goldens bracket this as given under "The fit rule and the label fonts".

The rule takes text widths as inputs. Where the replacement face's advances differ from the system font's, the label widths, the
centered x, the button width and the fitting decision differ with them; the two probes where that exceeds the tolerance are listed
in the known gaps.

Not probed: whether a back title is taken under a large title, where the inline title is transparent (push a controller with
`backButtonTitle` onto a large-title bar and record the back label at widths around the rule's boundary), and which string the fit
rule reserves for an inline title that is shown quoted or cut to its first line (the same fit with a whitespace-only title and with
one that holds a line break).

### Label drawing

The launch of `clean-architecture-swiftui` creates a large title label in the
list hierarchy. The earlier `UILabel` stored its text and font but supplied no
layer contents, so the session screenshot renderer had no glyphs to composite.
The bar and SwiftUI list title owners assign the label drawing color. The
label then renders the first line into its own bounds at the screen scale
using the selected font and the light appearance of `UIColor.label` (the
semantic palette recorded in `docs/spec/UIKit/UIColor.md`, U33–U35). No view
geometry is changed. Ordinary labels, back-button titles, search labels and
refresh status labels still await their drawing behavior and color.
The scene rendering unit test checks the color inside the title's frame and
the absence of that color outside its horizontal extent.

Not probed: exact raster placement and truncation for long single-line labels,
multiline labels, and dark appearance. These require comparing the rendered
glyph bounds, colors and line breaks of labels with a constrained width,
embedded newlines, and light and dark traits.
