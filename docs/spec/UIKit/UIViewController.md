<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIViewController

Spec memo for a view controller beyond the launch: containment, disappearance and appearance in their order,
modal presentation and dismissal, and the safe area of the root view. Loading of the view, the first
appearance in a window, the root view's size in the window and replacement of the root are answered in
`docs/spec/UIKit/AppLaunch.md` (D16–D30, Q10–Q26) and are not asked again here.
What the area leaves out is in `docs/known-gaps/UIKit/UIViewController.md`.

"Documented behavior" is an own-words summary of the cited pages. Oracle
observations below refer to the public probes of this area.

## Recorded answers

- C1/C2: `add_child_order` records the parent and child list already updated
  at willMove. The views remain unloaded. `duplicate_child` and
  `reparent_child` record willMove(nil), didMove(nil), then willMove(new parent).
  `remove_without_will` records only didMove(nil) on removal.
- P1/P2: `style_raw_domain` records raw values -2 through 7 in declaration
  order and successful round trips at -3 and 8. `style_assignment` records
  formSheet (2) as the initial value and the readback of automatic.
- P3: `stored_controller_properties` records title and nib name nil,
  nib bundle nonnil, both flags false, and successful flag and title
  assignment. The identity of the default nib bundle is not recorded.
- P4/P6/P9: `present_fullScreen`, `present_overFullScreen` and
  `dismiss_fullScreen_a` record the return before appearance callbacks,
  reference changes before completion, and disappearance of the underlying
  controller only for fullScreen.
- I1/I3/I4: `root_safe_area` records 62 top and 34 bottom after attachment.
  `hidden_safe_area` retains those insets when hidden.
  `unattached_safe_area` records zero even with additional insets.
  `additional_negative` records signed addition without clamping.
- E3: `edge_codable` records an unkeyed top, left, bottom, right array
  and a round-trip equality. Short or empty arrays produce valueNotFound,
  while an object produces typeMismatch.

## Sources

Read 2026-12-19, one page at a time, in their JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`.
`U` stands for `https://developer.apple.com/documentation/uikit`, `V` for `U/uiviewcontroller`.

| Tag | Page |
|---|---|
| [VC] | V |
| [add] | V/addchild(_:) |
| [remove] | V/removefromparent() |
| [willMove] | V/willmove(toparent:) |
| [didMove] | V/didmove(toparent:) |
| [children] | V/children, V/parent |
| [moving] | V/ismovingtoparent, V/ismovingfromparent |
| [being] | V/isbeingpresented, V/isbeingdismissed |
| [inconsistent] | V/hierarchyinconsistencyexception |
| [forward] | V/shouldautomaticallyforwardappearancemethods |
| [begin] | V/beginappearancetransition(_:animated:), V/endappearancetransition() |
| [container] | U/creating-a-custom-container-view-controller |
| [display] | U/displaying-and-managing-views-with-a-view-controller |
| [appear] | V/viewwillappear(_:), V/viewisappearing(_:), V/viewdidappear(_:) |
| [disappear] | V/viewwilldisappear(_:), V/viewdiddisappear(_:) |
| [present] | V/present(_:animated:completion:) |
| [dismiss] | V/dismiss(animated:completion:) |
| [presented] | V/presentedviewcontroller, V/presentingviewcontroller |
| [style] | V/modalpresentationstyle |
| [styles] | U/uimodalpresentationstyle and the pages of its cases |
| [context] | V/definespresentationcontext |
| [modal] | V/ismodalinpresentation |
| [showing] | U/showing-and-hiding-view-controllers |
| [additional] | V/additionalsafeareainsets |
| [safeVC] | V/viewsafeareainsetsdidchange() |
| [safeView] | U/uiview/safeareainsets, U/uiview/safeareainsetsdidchange() |
| [safe] | U/positioning-content-relative-to-the-safe-area |
| [insets] | U/uiedgeinsets and its members |
| [title] | V/title |

## Scope

In scope, with behavior to implement on the target:

- Containment: `children`, `parent`, `addChild(_:)`, `removeFromParent()`, `willMove(toParent:)`, `didMove(toParent:)`,
  `isMovingToParent`, `isMovingFromParent`.
- Appearance: `viewWillDisappear(_:)`, `viewDidDisappear(_:)` beside the callbacks of AppLaunch, forwarding to children,
  `shouldAutomaticallyForwardAppearanceMethods`, `beginAppearanceTransition(_:animated:)`, `endAppearanceTransition()`.
- Presentation: `present(_:animated:completion:)`, `dismiss(animated:completion:)`, `presentedViewController`,
  `presentingViewController`, `isBeingPresented`, `isBeingDismissed`, `modalPresentationStyle` with the enum, for the styles
  `fullScreen` and `overFullScreen`, and for `automatic`, `pageSheet` and `formSheet` on the pinned iPhone in portrait as far as
  "Sheets" below says.
- Safe area: `UIEdgeInsets`, `additionalSafeAreaInsets`, `viewSafeAreaInsetsDidChange()`, and of `UIView`
  `safeAreaInsets` and `safeAreaInsetsDidChange()`.
- Stored values without further effect here: `title`, `isModalInPresentation`, `definesPresentationContext`, `nibName` and
  `nibBundle` of a controller without a nib, `hierarchyInconsistencyException` as a name.

Every other member has an entry and, where its types exist, a declaration that traps.

## Declarations

- `api-docs/UIKit.json` holds every member that the class page and its page of deprecated symbols
  (U/uiviewcontroller-deprecated-symbols) list, with the nested types `Transition`, `ViewLoading` and
  `ShowDetailTargetDidChangeMessage`. A member is marked deprecated only if its page says so for iOS; some are deprecated for
  visionOS alone.
- `UIModalPresentationStyle` and `UIEdgeInsets` had no area and belong to this one.
- `parent` is weak on its page: a child does not keep its container.
- The pages show `hierarchyInconsistencyException` as `class let`, which Swift source can only write as a class property.
- `completion` of both `present` and `dismiss` defaults to nil.
- `UIModalPresentationStyle` is an enum with an `Int` raw value. No page gives the numbers, so the declaration has cases without
  numbers and traps in `rawValue` and `init(rawValue:)` until P1 is answered. `blurOverFullScreen` is for tvOS only [styles].
- `UIEdgeInsets` is `Codable`. No page says in what form it is encoded (E3).

## Documented behavior

### Containment

- D1. `addChild(_:)` makes the receiver the child's parent. A child that already has another parent is first removed from that
  parent [add].
- D2. `addChild(_:)` calls the child's `willMove(toParent:)` with the container before it adds the child [willMove]. It does not call
  `didMove(toParent:)`: the container does, after its transition, or at once if it has none [didMove].
- D3. `removeFromParent()` calls the child's `didMove(toParent:)`, with nil, after the removal [didMove]. It does not call
  `willMove(toParent:)`: the container does that before, with nil [willMove].
- D4. The order for a container that adds a child: `addChild(_:)`, the child's view into the container's view, its geometry,
  `didMove(toParent:)`. To remove it: `willMove(toParent: nil)`, the view out of its superview, `removeFromParent()` [container].
- D5. `children` does not contain presented controllers [children]. `parent` is nil without a container, also for a presented
  controller [children].
- D6. `isMovingToParent` and `isMovingFromParent` tell whether the controller is just being added to or removed from a
  parent [moving]. The pages do not say during which callbacks.
- D7. When a controller's view enters a view hierarchy, the nearest superview that belongs to a controller has to belong to the
  controller's parent. Otherwise the exception named by `hierarchyInconsistencyException` is raised. The check is also made by
  `addChild(_:)`. A controller with no parent at all is allowed [inconsistent].

### Appearance

- D8. The order of an appearance is D28 of AppLaunch [display]. `viewSafeAreaInsetsDidChange()` belongs to the step that
  brings the geometry up to date, so before `viewIsAppearing(_:)` [display].
- D9. `viewWillDisappear(_:)` comes before the view is removed and before animations are set up, `viewDidDisappear(_:)` after the removal.
  The argument tells whether it is animated [disappear].
- D10. Appearance callbacks of a container are passed on to its children by default, since
  `shouldAutomaticallyForwardAppearanceMethods` is true. A container whose override gives false tells its children itself, with
  `beginAppearanceTransition(_:animated:)` and `endAppearanceTransition()` [forward].
- D11. `beginAppearanceTransition(true, animated:)` stands for a view about to be added and `false` for one about to be
  removed; a container uses the pair in place of calling the four appearance callbacks itself [begin].

### Presentation

- D12. `present` first gives the presented view the size its style asks for, then shows it, animated or not. `completion` runs after the
  presented controller's `viewDidAppear(_:)` [present].
- D13. Afterwards `presentedViewController` of the controller that presented is the presented one, and its
  `presentingViewController` is that controller [presented]. `presentedViewController` also answers for an ancestor's
  presentation, and `presentingViewController` for that of an ancestor of the receiver [presented].
- D14. The controller that is asked need not be the one that presents. A full-screen presentation is made by a controller that itself
  covers the screen; another passes the request up to its parent [present].
- D15. `modalPresentationStyle` is `automatic` by default [style]. For most controllers this is `formSheet` from iOS 18 on and
  `pageSheet` before [styles].
- D16. Full screen: the presented view covers the screen, and the presenting controller's views are removed once the presentation
  is complete. Over full screen: the same, but the views beneath stay in the hierarchy [styles].
- D17. A page or form sheet on an iPhone in portrait covers all but a strip at the top. Because something of the
  presenting controller stays visible, its `viewWillDisappear(_:)` and `viewDidDisappear(_:)` are not called [styles].
- D18. The presenting controller dismisses what it presented. Called on the presented controller, which presents nothing itself,
  `dismiss` is handed to the presenting one [dismiss].
- D19. `dismiss` on a controller low in a stack of presentations dismisses everything above it. Only the topmost is animated
  [dismiss].
- D20. `completion` of `dismiss` runs after the presented controller's `viewDidDisappear(_:)` [dismiss].
- D21. `none` is for an adaptive delegate and not for presenting [styles].
- D22. `definesPresentationContext` and `isModalInPresentation` are false by default [context], [modal].

### Safe area

- D23. `safeAreaInsets` is zero for a view that is in no hierarchy or not yet visible. For a controller's root view it is made of the
  system's bars and the controller's `additionalSafeAreaInsets` [safeView].
- D24. For any other view it is the part of the view that is outside the safe area, so zero for a view wholly inside its superview's
  safe area [safeView].
- D25. `additionalSafeAreaInsets` enlarges the insets of the controller's root view by the given amounts [additional].
- D26. `viewSafeAreaInsetsDidChange()` is called when the insets of the root view change, when `additionalSafeAreaInsets` is
  set, and immediately before the view appears [safeVC]. `safeAreaInsetsDidChange()` is its counterpart on a view [safeView].

### Edge insets

- D27. `UIEdgeInsets()` and `zero` have 0 on each edge. A positive value shrinks a rectangle, a negative one enlarges it [insets].

### Title

- D28. Setting `title` also renames the controller's navigation item or tab bar item, where it has one [title]. Those items do not
  exist on the target yet.

## Unspecified: confirm with a probe

"Log" means an array of names that overrides append to, each with the controller's name and the value of its argument. Every
override calls super, as the pages require. "State" means, read inside each callback: `parent`, `view.superview` and
`view.window` as nil or not, `isMovingToParent`, `isMovingFromParent`, `isBeingPresented`, `isBeingDismissed`.

### Containment, with no window

- C1. `addChild(_:)` on an empty container: the log, `children` and `parent` after it, and both of them read inside
  `willMove(toParent:)`. Already set there, or set later.
- C2. `addChild(_:)` of the same child to the same parent twice: one entry in `children` or two, its place among two
  siblings, and whether `willMove(toParent:)` comes again.
- C3. `addChild(_:)` of a child of another parent: the log of D1, that is, whether the move out of the old parent gives
  `willMove(nil)`, `didMove(nil)`, both or neither, and whether before or after `willMove(new)`.
- C4. `removeFromParent()` without a preceding `willMove(toParent: nil)`: the log, `children` of the parent, and `parent` read inside
  `didMove(toParent:)`. On a controller with no parent: is `didMove(toParent:)` called at all.
- C5. `removeFromParent()` while the child's view is still in the container's view: does the view stay.
- C6. The order of `children` after three additions and the removal of the middle one.
- C7. Whether `addChild(_:)` loads the view of the container or of the child.
- C8. Whether `children` can be used while the child is added in the container's `viewDidLoad()`, the usual place.
- C9. A container released while the child is kept: `parent` is nil (D1, weak), and whether the child hears
  `willMove` or `didMove` then.
- C10. Adding the container to itself, and adding an ancestor to its descendant: may end the process; a dangerous probe each.
- C11. D7, once by adding the view of a child of A into the view of B, once by `addChild(_:)` while the view is already in the
  view of another controller: does the process end. Dangerous probes; record only whether the end is reached.
- C12. `hierarchyInconsistencyException.rawValue`, whole.

### Appearance in a visible window

The window has an explicit frame and is shown with the container as its root; the child's view is put into the container's view.

- A1. Child added in the container's `viewDidLoad()`: the joint log of container and child from showing to the end of `viewDidAppear(_:)`,
  layout callbacks included. For each step, the container first or the child first.
- A2. Child added to a container that has already appeared, by the steps of D4: which callbacks come inside `addSubview(_:)`, which inside
  `didMove(toParent:)`, and which at a turn of the run loop; with State.
- A3. The same without `didMove(toParent:)`: does `viewDidAppear(_:)` still come.
- A4. Child removed by the steps of D4: at which of the three calls `viewWillDisappear(_:)` and `viewDidDisappear(_:)` come, with State.
- A5. A view of a controller with no parent, added to a visible hierarchy and removed: are the appearance callbacks sent.
- A6. `children` with the view not in the hierarchy while the container appears: does the child hear anything, and is its view loaded.
- A7. The window hidden by `isHidden = true` after the first appearance, then shown again: does the root controller disappear and appear, and
  with which callbacks, before the call returns and after the run loop. (AppLaunch leaves this open.)
- A8. Replacing the root controller of a visible window, after it has appeared, by another and by nil: the disappearance log of the old
  one interleaved with the appearance log of the new one.
- A9. A grandchild: the order across three levels, for appearance and for disappearance.
- A10. A container that overrides `shouldAutomaticallyForwardAppearanceMethods` with false: the child's log when the container appears and
  when the child's view is added and removed, without and with the explicit begin and end calls.
- A11. `beginAppearanceTransition(true, animated: true)` on a controller in no window: which callbacks come in the call, which in
  `endAppearanceTransition()`; whether `viewIsAppearing(_:)` comes; whether the view is loaded. Then the same for `false`.
- A12. `begin(true)` followed by `begin(false)` and one `end`, and `end` without `begin`: the log. Also `begin(true)` twice.
- A13. The default value of `shouldAutomaticallyForwardAppearanceMethods` (D10 says true).
- A14. Child's root view after the container's view is resized by its window: how often the layout callbacks come for each; the
  child's frame when nothing sets it. Use an explicit frame for the child and no autoresizing mask.

### Presentation styles

- P1. `rawValue` of each of the ten cases: the domain must be recorded whole. `init(rawValue:)` for each recorded number, and for
  one below and one above them: nil, or a value whose `rawValue` is the same.
- P2. `modalPresentationStyle` of a new controller. It may read `automatic`, or the style `automatic` stands for. What is
  read after `automatic` is assigned, and after each of the other nine is.
- P3. `definesPresentationContext`, `isModalInPresentation`, `title`, `nibName`, `nibBundle` as nil or not, of a new controller, and the
  first three after being set.

### Presentation and dismissal

The presenting controller A is the root of a visible key window of the screen's size and has appeared. B is presented.

- P4. `present(B, animated: false)` with `fullScreen`: the joint log of A and B with the completion, split into what came before `present`
  returned and what after a turn of the run loop; State; the argument of each callback.
- P5. The same with `animated: true`. The order alone counts; the elapsed time is not recorded.
- P6. The same two with `overFullScreen`: do `viewWillDisappear(_:)` and `viewDidDisappear(_:)` of A come.
- P7. `automatic`, `pageSheet`, `formSheet`, not animated: the log (D17).
- P8. `presentedViewController` and `presentingViewController` of A and B: before, directly after `present` returns, inside B's
  `viewWillAppear(_:)`, in the completion; after `dismiss` returns, inside B's `viewDidDisappear(_:)`, and in its completion.
- P9. `dismiss(animated: false)` on A, then in another probe on B, for `fullScreen` and for `overFullScreen`: the joint log with the
  completion, and what is before the return. Once with `animated: true`.
- P10. `viewIsAppearing(_:)` and the layout callbacks of A when it comes back after a full-screen B: are they sent.
- P11. After `fullScreen`: is A's view still in the window, and is it back after the dismissal, with which frame. After
  `overFullScreen`: is it still there.
- P12. The frame of B's view in the window and the structural snapshot of the window, during `fullScreen` and `overFullScreen`, and after
  the dismissal. Record both with the number of the window's children.
- P13. Presenting from a child: A contains K, and K presents B with `fullScreen`. Which of A and K is B's
  `presentingViewController`, and what `presentedViewController` of both reads (D13, D14).
- P14. A stack A, B, C: `dismiss` on A, and in another probe on B; the logs of all three, which of B and C hear
  `viewWillDisappear(_:)`, the completion, and the state of the references after it (D19). With B `fullScreen` and C `overFullScreen`.
- P15. Presenting a second controller on A while B is presented: is it ignored, does its completion run, is its view loaded.
- P16. `dismiss` on a controller that neither presents nor is presented: does the completion run, and does any callback come.
- P17. Presenting from a controller whose view is in no window: the log, the references, the completion.
- P18. Presenting B while it is already presented by A, presenting A on itself, and presenting a controller that has a parent: may end the
  process; a dangerous probe each.
- P19. `dismiss` called directly after `present` has returned, both not animated and then both animated: the log and the final references.
- P20. Children of A and of B when B is presented full screen: do they get the same callbacks (D10), and in which order.
- P21. Whether `isBeingPresented` is true in B's `viewWillAppear(_:)`, `viewIsAppearing(_:)` and `viewDidAppear(_:)`, and what it reads in
  the completion; likewise `isBeingDismissed` while B disappears; and both for a child of B.
- P22. Dismissing B and presenting it again: is the view loaded once, and is the log the same.

### Sheets

- S1. Structural snapshot and the frame of B's view in the window for `automatic` on the pinned device. The private views around it
  and the frame depend on system drawing. The probes record them; the target may leave them as a gap, but the log (P7), the references
  (P8) and the fact that A's view stays attached are in scope.

### Safe area

- I1. `safeAreaInsets` of the root view of a window with the screen's frame, read in `viewDidLoad()`, `viewWillAppear(_:)`,
  `viewIsAppearing(_:)`, `viewDidAppear(_:)` and after a settled run loop, and of the window itself. These are numbers of the pinned
  device: record all four edges.
- I2. The same for a window that begins below the top of the screen, for one that ends above its bottom, and for a small one in the middle:
  are the insets those of the overlap with the screen's unsafe strips, or the screen's whatever the window's frame.
- I3. The same for a window that is hidden, and for a view in no window, before and after `additionalSafeAreaInsets` is set.
- I4. `additionalSafeAreaInsets` (10, 20, 30, 40) as top, left, bottom, right, set before showing and after: the root view's
  insets, and whether they change in the setter or at the next layout. With negative values: can the sum be below the
  system's insets, and below zero.
- I5. How often `viewSafeAreaInsetsDidChange()` is called from loading to the end of the first appearance, and where in the log;
  after setting `additionalSafeAreaInsets` to another value, and to the same value. Where `safeAreaInsetsDidChange()` of the root view
  comes relative to it.
- I6. Subviews of the root view: one that fills it, one wholly inside the safe area, one that crosses the top edge in part, one
  that reaches beyond the root view's bounds. A subview of the second one. After a subview's frame is changed: at once or at the next layout.
- I7. A child controller's view that covers the lower half of the container: its insets; and with the container's and its own
  `additionalSafeAreaInsets` both set, which of the two count.
- I8. A subview that crosses an edge under a transform, and one inside a view with a bounds origin that is not 0.
- I9. `safeAreaInsets` of the view of a controller presented `fullScreen`, not animated, at the end.

### Edge insets values

- E1. `zero`, `UIEdgeInsets()`, the four fields of a value made by the long initializer, and equality for values that differ in one edge,
  for -0 against 0, and for a NaN against itself.
- E2. Changing each field of a variable leaves the others.
- E3. `JSONEncoder` output of (1, 2, 3, 4), as text: an array of four numbers or a keyed object, and the order. `JSONDecoder` of it gives an
  equal value; decoding three numbers, an object in place of an array and an empty array: the kind of `DecodingError`.

## Target

- The target ends an animated presentation or dismissal at once on the virtual clock. The order of the callbacks with
  `animated: true` (P5, P9), the arguments, the completion and the point at which `present` returns have to match; the intermediate
  frames and the time do not exist on the target.
- Insets of the pinned device are a property of the screen (I1), not of a probe's window. A window elsewhere follows whatever rule I2 shows.
- Changes made from inside one of the callbacks of this memo, such as presenting from `viewWillAppear(_:)` or removing the container from a
  child's callback, are not asked for. The four reference reads and State only observe.

## Advice to the probe author

- Use the host and window rules of AppLaunch: strong references, hide the window, set its root to nil at the end. Dismiss
  what is still presented, not animated, before that.
- Let a loop over the run loop end when the completion has run or a bound is reached, and record which of the two. An animated transition takes part
  of the one second a probe may last, so use at most one animated transition in a probe and prepare with `animated: false`.
- Take a structural snapshot after the logs are recorded, since it can drive layout.
- Do not call `UIView.setAnimationsEnabled(_:)`, constraints, `autoresizingMask` or the other trapping members of `UIView`.
  Give child views explicit frames.
- A dangerous question (C10, C11, P18) gets a probe of its own. If the process ends, record only that.
- The compile probes for members whose types have no area yet run on the oracle and fail on the target; the gaps file lists the types.
- Probe names of the inventory entries are in `api-docs/UIKit.json` as `compileProbe`.

## Not probed

- The root controller's top inset can differ from its window's inset
  (`window_below_top` records 62 and 0 respectively).
  Vary the window's x origin and width independently of its y origin
  and height to establish the root controller rule.
- Additional safe-area insets containing NaN or infinity, and insets
  larger than the root view's dimensions. Record the resulting values
  or whether the setter ends the process.

- Rotation and other devices. Inputs that would settle them: the probes of P12 and I1 on them.
- Interactive dismissal of a sheet by a drag, and `isModalInPresentation` during one.
- `currentContext`, `overCurrentContext`, `popover` and `custom` presentations. Inputs: P4 with a child that defines the context; a delegate
  that supplies a presentation controller.
- Adaptation through a presentation controller's delegate.

## Ended the process

Oracle request 001797722966702-8f451a36 observed these calls ending the process:

- C10, `self_containment`: a newly created controller without a window calls
  `addChild(_:)` with itself. C10, `ancestor_containment`: a newly created
  controller adds another as its child, and that child calls `addChild(_:)`
  with the first controller. Containment must remain acyclic.
- P18, `present_self`: a controller installed as the root of a visible key
  window presents itself with animation false. P18, `present_contained`:
  the same root first adds a second controller as a child and then presents
  it with animation false. The oracle raised an invalid-argument exception
  in both cases. The presented controller must be distinct from its presenter
  and have no containment parent.

The nearby valid containment cases are measured by the addition and
reparenting probes. The nearby valid modal cases are measured by the
full-screen presentation and child-presentation probes. Additional boundary
probes observe the state immediately before the rejected operations and
presentation following removal from a parent.
