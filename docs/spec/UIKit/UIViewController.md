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

Each line cites the public golden that records it. A question of "Unspecified" below whose number stands here is answered;
the question stays there as the description of its probe. In a log, "A > B" means A came directly or later before B.

### Containment

- C1, C7. Inside the child's `willMove(toParent:)` the parent is already set and the child is already in `children`. Neither view is
  loaded by `addChild(_:)` (`add_child_order`).
- C2. Adding a child again to the same parent gives `willMove(nil)`, `didMove(nil)`, `willMove(parent)`; the child has one entry, now
  the last (`duplicate_child`).
- C3. Adding a child of another parent gives `willMove(nil)`, `didMove(nil)`, `willMove(new)` (`reparent_child`).
- C4. `removeFromParent()` alone gives only `didMove(nil)` (`remove_without_will`).
- C5. The child's view stays in its superview after `removeFromParent()` (`remove_attached_view`).
- C6. Removing the middle one of three leaves the other two in their order (`children_order`).
- C8. A child can be added in the container's `viewDidLoad()` (`child_during_load`).
- C9. When the container is released the child's `parent` is nil and the child hears nothing (`released_container`).
- C11. Outside a window, both forms return: the child's view put into the view of a controller that is not its parent
  (`wrong_view_parent`), and `addChild(_:)` after the view was put there (`wrong_controller_parent`). This is weaker than D7.
- C12. The raw value of `hierarchyInconsistencyException` is `UIViewControllerHierarchyInconsistency` (`exception_name`).
- C13. Explicit `didMove(toParent:)` after `addChild(_:)` without loaded views appends `did` to the previous `will` callback.
  Parent identity and membership remain set, and neither view loads (`did_move_without_view`).

### Appearance

- A1, A9. With a child, and with a grandchild: `viewWillAppear` from the outermost to the innermost; then for each level from the
  outermost its `viewIsAppearing` and its layout callbacks; then `viewDidAppear` from the outermost to the innermost
  (`child_during_load`, `three_levels`). Attaching an already-contained subtree to a visible container gives the same order,
  with moving flags true only for the newly attached controller (`attach_subtree_visible`).
- A2. Child added to a visible container: `viewWillAppear` comes inside `addSubview(_:)`; then, after `didMove(toParent:)`, the
  container's layout callbacks, the child's `viewIsAppearing`, its layout callbacks and its `viewDidAppear`. `isMovingToParent` is
  true in these three appearance callbacks (`child_after_appearance`).
- A3. Without `didMove(toParent:)` the sequence still runs to `viewDidAppear` (`child_without_did_move`).
- A4. `viewWillDisappear` comes inside `removeFromSuperview()` with `isMovingFromParent` true and the view still in the window. No
  `viewDidDisappear` is in the log by the return of `removeFromParent()`. After a run-loop turn the former container lays out,
  the removed controller receives `viewDidDisappear` with `isMovingFromParent` true and a second `didMove(toParent: nil)`.
  Descendants receive both disappearance callbacks with moving flags false (`child_removal`, `remove_subtree_visible`).
- A5. The view of a controller with no parent gets all the callbacks, with both moving flags false (`uncontained_view`).
- A6. A child whose view is not in the hierarchy hears nothing and its view is not loaded (`child_without_view`).
- A7. Hiding and showing the window sends no callback (`hide_show_window`).
- A8. Replacing a visible root: old `viewWillDisappear` > new from loading to its layout callbacks > old `viewDidDisappear` > new
  `viewDidAppear`. Setting nil then gives `viewWillDisappear`, `viewDidDisappear` (`root_replacement`). For a three-level old
  root, both disappearance phases run outermost first (`replace_root_subtree`).
  In A-to-B-to-C without a turn, B receives `viewIsAppearing` just before its `viewWillDisappear`, and A and B receive
  `viewDidDisappear` after C's layout and before C's `viewDidAppear` (`root_rapid_replacement`). In A-to-B-to-nil,
  B likewise receives `viewIsAppearing` before `viewWillDisappear`, and both disappearance completions follow the clear-return marker
  (`root_rapid_removal`).
- A15. Replacing A with B while A's `viewWillDisappear` assigns C: the root still reads A on entry to the callback, then C on return
  from the nested assignment. C loads and begins appearing first, followed by B before the outer assignment returns. The outer
  assignment selects B and both B and C stay attached. B runs `viewIsAppearing` and layout, then C runs those and `viewDidAppear`,
  followed by A `viewDidDisappear` and B `viewDidAppear` (`replace_root_from_will_disappear`).
  If the nested assignment instead occurs in A's `viewDidDisappear`, B is the root on callback entry and C on return. B has already
  received `viewIsAppearing` and layout. B `viewWillDisappear` precedes C's loading and `viewWillAppear`; after the nested assignment
  returns B gets `viewDidDisappear`, then C receives `viewIsAppearing`, layout and `viewDidAppear`. Only C remains attached
  and it is the final root (`replace_root_from_did_disappear`).
- A16. Replacing A with D while A presents full-screen B first dismisses B synchronously. B receives `viewWillDisappear` with
  `isBeingDismissed` true, A receives `viewWillAppear`, `viewIsAppearing` and `viewDidAppear` (the latter after clearing the two
  presentation references), then B receives `viewDidDisappear` with `isBeingDismissed` true. A then receives `viewWillDisappear`,
  followed by D's loading, `viewWillAppear` and safe-area callback before the assignment returns. D's `viewIsAppearing` and layout,
  A's `viewDidDisappear`, then D's `viewDidAppear` follow on the run loop (`replace_root_presented_fullscreen`).
  For `overFullScreen` the dismissal instead consists of B's two disappearance callbacks; A stays attached until the root replacement
  (`replace_root_presented_overfullscreen`). In both cases only D is attached when the assignment returns and afterward, with no
  presentation references among A, B and D. Calling `dismiss` on B after the full-screen replacement invokes its completion before
  returning, without appearance callbacks or attachment or reference changes (`dismiss_after_root_replacement`).
- A17. If B replaces the root with D in its `viewWillAppear`, the assignment loads and begins D's appearance and detaches A, while the
  presentation references remain. After the assignment returns, B receives safe-area callbacks with top 54 before attachment and
  (62, 0, 34, 0) when attached. D receives `viewIsAppearing` and layout, then B receives `viewIsAppearing`, layout, `viewDidAppear`
  and its presentation completion. If B makes the replacement from `viewDidAppear`, it is already attached when the assignment returns,
  and its completion precedes D's appearance and layout. In both cases the presentation completion sees B still attached with its
  presenter reference retained and `isBeingPresented` false. The original disappearance completion of A has not been sent. After D's
  layout and B's presentation completion, B receives `viewWillDisappear` with `isBeingDismissed` true, A receives `viewWillAppear`,
  `viewIsAppearing` and `viewDidAppear` with the references retained, then D receives `viewDidAppear`. A receives `viewWillDisappear`,
  then A and B receive `viewDidDisappear` with both references cleared. A's view still has a superview during that callback, but no
  window. B's view has neither. Only D is attached to the window and remains the root
  (`replace_root_from_presented_will_appear`, `replace_root_from_presented_did_appear`).
  If A makes the replacement from its original `viewWillDisappear`, D loads, starts appearing and is attached before B receives
  `viewWillAppear`. The old presentation references remain and A and B are detached when the nested assignment returns. B then receives
  `viewWillAppear` with zero insets, followed by the same safe-area changes, appearance and completion as the replacement from B's
  `viewWillAppear`. The subsequent dismissal and root callbacks have the same order and attachment state. Only D is attached and both
  presentation references are nil after the run loop. Explicit layout changes neither state nor the callback log
  (`replace_root_from_presenter_will_disappear`).
- A10. With forwarding off, begin and end calls send the child the matching callbacks (`manual_forwarding`).
  `forwarding_disabled_initial` records no automatic callbacks during the container's appearance, and records
  `willAppear`, `isAppearing`, `didAppear` in the subsequent manual transition.
  `manual_forwarding_subtree` records layout pairs for B and C on A's initial appearance even with appearance forwarding disabled.
  When B manually begins appearance, B and C get `viewWillAppear`; end gives B's `viewIsAppearing`, `viewDidAppear`, then C's matching pair.
  Explicit layout gives B and C their layout pairs; manual disappearance forwards both disappearance phases and A lays out after removal.
  Inserting B's view into an already visible A with forwarding disabled sends no appearance callbacks. After insertion A and B
  receive their layout pairs, while after removing the view only A lays out (`forwarding_disabled_visible_no_transition`).
  If B completes a manual appearance after insertion, removing its view still sends no automatic disappearance; only A's layout
  pair follows removal (`forwarding_disabled_visible_manual_appearance`). A manual disappearance after that removal sends B's
  `viewWillDisappear` and `viewDidDisappear` once each in the begin and end calls, while detached. Neither callback has a moving
  flag, and containment persists (`forwarding_disabled_visible_manual_disappearance`).
- A11. Outside a window, begin(true) loads the view and sends `viewWillAppear`; end sends `viewIsAppearing` and `viewDidAppear`.
  begin(false) sends `viewWillDisappear`, end sends `viewDidDisappear` (`manual_transition`).
  `manual_transition_outer_disabled` confirms that the outer controller alone receives the appearance callbacks when forwarding is false.
  A subsequent explicit layout outside a window gives the outer controller a top inset of 54 and one layout pair each for A, B and C.
- A12. begin(true) twice with two ends gives one appearance (`nested_transition_repeat`). begin(true), begin(false), end gives
  `viewWillAppear`, `viewIsAppearing`, `viewWillDisappear`, `viewDidDisappear` (`nested_transition_reverse`). An end alone sends nothing
  and loads nothing (`end_without_begin`).
- A13. The default is true (`default_forwarding`).
- A14. Resizing the window gives the container one pair of layout callbacks and the child none; its frame stays (`child_resize`).

- A18. Attaching B from A's `viewWillAppear` before A enters the window produces B's `willAppear` after attachment and `didMove`,
  with moving flags false, followed by the normal parent and child appearance and layout order (`child_from_will_appear`).
  Attaching from A's `viewIsAppearing`, `viewWillLayoutSubviews` or `viewDidLayoutSubviews` gives B `willAppear` during insertion, with `isMovingToParent`
  true. After A's layout completes, B receives `viewIsAppearing` with the moving flag true, then its layout callbacks, A's
  `viewDidAppear`, B's `viewDidAppear` with the moving flag true, and a second `didMove(toParent:)` (`child_from_is_appearing`,
  `child_from_will_layout`, `child_from_did_layout`). When attachment is from A's `viewDidAppear`, B's `willAppear` likewise comes during insertion, then
  B receives `viewIsAppearing`, `viewDidAppear` and a second `didMove` after the attachment callback returns, followed by A's and
  B's layout pairs (`child_from_did_appear`). In all five measured cases B is ultimately contained and attached.

- A19. When B is added to visible A and removed before its appearance completes, removal delivers B's `viewIsAppearing` with
  `isMovingToParent` true and then `viewWillDisappear` with `isMovingFromParent` true while its view is still attached. There is
  no `viewDidAppear` for the interrupted arrival. If B remains detached through a run-loop turn, A's layout pair precedes B's
  `viewDidDisappear` with the moving-out flag true and a second `didMove(toParent: nil)`. Reattaching B after settlement gives
  `viewWillAppear` during insertion, then A's layout pair, B's `viewIsAppearing`, layout, `viewDidAppear` and a second `didMove`
  (`child_remove_before_appearance_reattach_later`). Reattaching in the same turn instead omits the deferred disappearance and
  starts the second appearance normally (`child_remove_before_appearance_reattach_immediate`).
  When B was in A's view before initial appearance and received `viewWillAppear` from A, removing B immediately after showing
  the window produces no appearance or disappearance callbacks during removal or settlement. On later insertion B does not
  receive a second `viewWillAppear`; after A's layout pair B receives `viewIsAppearing`, layout, `viewDidAppear` and a second
  `didMove`, with the moving-in flag true during the two appearance callbacks (`child_remove_during_initial_appearance`).
  All three probes record successful removal and eventual containment and attachment.

- A20. Removing only B's view after adding B to visible A gives the same interrupted `viewIsAppearing` and `viewWillDisappear`
  as A19, including moving flags. Reattaching in the same turn cancels deferred disappearance and B's second `viewWillAppear`,
  `viewIsAppearing` and `viewDidAppear` all have the moving-in flag true, followed by `didMove(toParent: A)`
  (`child_view_only_visible_reattach_immediate`). If B remains detached through settlement, A lays out, B receives `viewDidDisappear`
  with the moving-out flag true, then `didMove(toParent: A)`. Later reattachment gives a new appearance with moving-in flag false
  in every callback, and no further `didMove` (`child_view_only_visible_reattach_later`).
  If B received its initial `viewWillAppear` from A, view-only removal before B's `viewIsAppearing` gives no disappearance callbacks,
  and neither immediate nor later reattachment repeats `viewWillAppear`. Both finish with B's `viewIsAppearing`, layout and
  `viewDidAppear`, without moving flags or another `didMove`. For immediate reattachment A's `viewDidAppear` precedes B's;
  for deferred reattachment A has appeared before B is inserted again (`child_view_only_initial_reattach_immediate`,
  `child_view_only_initial_reattach_later`). Removing B during its subsequent `viewWillLayoutSubviews` after its initial
  `viewIsAppearing` gives no disappearance callbacks either. B finishes that layout pair (its view is detached during
  `viewDidLayoutSubviews` if reattachment is delayed), then A receives another layout pair and `viewDidAppear`.
  If B has been reattached it receives `viewDidAppear` next. Otherwise A lays out again upon later reattachment, then B receives
  `viewDidAppear` without a second `viewIsAppearing`, child layout pair or `didMove` (`child_view_only_after_is_appearing_reattach_immediate`,
  `child_view_only_after_is_appearing_reattach_later`). All six probes record final containment and attachment, with no containment
  operations during the interruption.

- A21. When K adds M during K's `viewWillAppear` as K is inserted into appeared A, M's `viewWillAppear` comes after M's
  attachment and `didMove(toParent: K)` but before K's view enters the window. After K's insertion finishes, A lays out,
  K receives `viewIsAppearing` and layout, then M receives `viewIsAppearing` and layout. K's `viewDidAppear` and second
  `didMove` precede M's `viewDidAppear` (`nested_attach_to_visible_root`). If K's insertion occurs from A's first
  `viewDidAppear`, K receives `viewIsAppearing`, `viewDidAppear` and a second `didMove` after the insertion callback,
  followed by M's `viewIsAppearing` and `viewDidAppear`; the layout pairs of A, K and M follow in that order
  (`nested_attach_from_root_did_appear`). Only K's appearance callbacks have the moving-in flag true, and both levels
  of containment and view attachment are established at settlement in each probe.
- A22. Inserting a plain wrapper containing B's view into visible A sends B `viewWillAppear` during wrapper insertion,
  while B is in its wrapper but outside the window, with moving-in true. A's layout pair precedes B's `viewIsAppearing`,
  layout, `viewDidAppear` and a second `didMove`. Removing the wrapper after settlement sends B `viewWillDisappear`
  before its view leaves the window and `viewDidDisappear` after A's layout pair. Both disappearance callbacks have
  moving-out false, and B remains in the wrapper and in A's `children`. Reinserting the wrapper sends B `viewWillAppear`
  before entering the window, then `viewIsAppearing` inside insertion after B is in the window. A's layout pair and B's
  `viewDidAppear` follow, without a layout pair of B or `didMove` and with moving-in false throughout
  (`wrapped_child_visible_remove_reattach`). A wrapped child in the root's initial appearance receives the usual forwarded
  appearance and layout order, and its later wrapper removal gives the same disappearance order and flags
  (`wrapped_child_remove_after_initial_appearance`).

- A23. Exchanging a settled child B for new C in one turn gives C's `viewWillAppear` during insertion and B's
  `viewWillDisappear` during removal, with their respective moving flags true. If C is inserted first, A lays out,
  C receives `viewIsAppearing`, layout, `viewDidAppear` and a second `didMove`, then B receives `viewDidDisappear` and a
  second `didMove(toParent: nil)` (`settled_child_exchange_add_first`). If B is removed first, A lays out and C receives
  `viewIsAppearing` and layout, then B's disappearance and second `didMove` complete before C's `viewDidAppear` and second
  `didMove` (`settled_child_exchange_remove_first`). Removing only settled B's view and adding it back within the same
  turn sends `viewWillDisappear` during removal, then `viewWillAppear` and `viewIsAppearing` during reinsertion
  (`viewIsAppearing` after entering the window). A's layout pair and B's `viewDidAppear` follow; B receives neither
  `viewDidDisappear`, a layout pair nor `didMove`, and none of the appearance callbacks has a moving flag
  (`settled_child_view_reattach_immediate`). Moving M directly from settled K to settled L in the same window sends
  `willMove(nil)`, `didMove(nil)`, `willMove(L)`, and explicit `didMove(L)` with no appearance callbacks. L lays out before K
  and the final containment and attachment are with L. The initial appearance log in `settled_child_move_between_containers`
  records `viewWillAppear` and `viewDidAppear` in A, K, M, L order. Its appearing and layout phases run in A, L, K, M order.
  In `initial_sibling_opposite_view_order`, containment remains K, L and subviews remain L, K before showing and after settling.
  `viewWillAppear` and `viewDidAppear` are forwarded A, K, L, and the appearing and layout phases run A, K, L. Together the two
  probes distinguish reverse subview order for the layout phases from containment order for the will- and did-appearance phases.

### Presentation styles and stored values

- P1. In declaration order, `automatic` -2, `none` -1, `fullScreen` 0, `pageSheet` 1, `formSheet` 2, `currentContext` 3, `custom` 4,
  `overFullScreen` 5, `overCurrentContext` 6, `popover` 7. Every one round-trips, and so do -3 and 8, which have no name
  (`style_raw_domain`).
- P2. A new controller reads `formSheet`. After `automatic` is assigned it reads `formSheet` again; each of the other nine reads back
  as itself (`style_assignment`). So `automatic` is never read from the property.
- P3. `title` and `nibName` are nil and `nibBundle` is not; both flags are false and take an assignment
  (`stored_controller_properties`). Which bundle it is was not recorded.

### Presentation and dismissal

- P4. `fullScreen`, not animated: B is loaded before `present` returns. After the return: A `viewWillDisappear` > B `viewWillAppear` > B
  safe area, `viewIsAppearing`, layout > B `viewDidAppear` > A `viewDidDisappear` > completion (`present_fullScreen`).
- P5. Animated: the same order with the argument true, and more safe-area callbacks of B in between (`present_animated_fullScreen`,
  `present_animated_overFullScreen`).
- P6, P7. `overFullScreen`, `automatic`, `pageSheet` and `formSheet`: A hears nothing and its view stays in the window
  (`present_overFullScreen`, `present_automatic`, `present_pageSheet`, `present_formSheet`). For the last three `isBeingPresented` is
  already true while B loads; for the two full-screen styles it is still false there.
- P8, P21. `isBeingPresented` is true from the return of `present` to `viewDidAppear` and false in the completion. `isBeingDismissed` is
  true from the return of `dismiss` to B's `viewDidDisappear` and false in the completion. The references
  are set when `present` returns and stay through the completion. In a dismissal they are still set when `dismiss` returns and in A's
  `viewWillAppear` and `viewIsAppearing`, and nil from A's `viewDidAppear` on (`present_fullScreen`, `dismiss_fullScreen_a`).
- P9, P10. `dismiss` on A and on B give the same log. `fullScreen`: B `viewWillDisappear` > A `viewWillAppear`, `viewIsAppearing`,
  `viewDidAppear` > B `viewDidDisappear` > completion, with no layout callback of A. `overFullScreen`: only B's two callbacks and the
  completion (`dismiss_fullScreen_a`, `dismiss_fullScreen_b`, `dismiss_overFullScreen_a`, `dismiss_overFullScreen_b`). All come after
  the return. Animated, the order is the same (`dismiss_animated`).
- P11, P12. Both styles give B the window's whole bounds, 402 by 874, under a second child of the window. `fullScreen` takes A's view out of
  the window and the dismissal puts it back with its old frame; `overFullScreen` leaves it in (`hierarchy_fullScreen`,
  `hierarchy_overFullScreen`).
- P13. When the child K of A presents, B's `presentingViewController` is A, and `presentedViewController` of both A and K is B. Both A and K
  disappear, A first (`present_from_child`). Dismissal requested by K or by M, a child of B, clears the same presentation references
  and sends the same disappearance and appearance sequence as dismissal by their containers (`dismiss_from_presenter_child`,
  `dismiss_from_presented_child`).
- P14. `dismiss` on A with the stack A, B, C (`fullScreen` B, `overFullScreen` C): C and B `viewWillDisappear` > A `viewWillAppear`, `viewIsAppearing` > C `viewDidDisappear` > A
  `viewDidAppear` > B `viewDidDisappear` > completion, and all references are cleared (`dismiss_stack_a`). On B only C goes
  (`dismiss_stack_b`).
  With both presentations `fullScreen`, only C is attached before dismissal. Dismissing on A sends C `viewWillDisappear`, B
  `viewWillAppear`, B `viewIsAppearing`, B `viewWillDisappear`, A `viewWillAppear`, A `viewIsAppearing`, B `viewDidDisappear`,
  C `viewDidDisappear`, A `viewDidAppear`, then completion. Only A is attached afterward and all presentation references are nil
  (`dismiss_stack_fullscreen_a`). Dismissing on B sends C `viewWillDisappear`, B `viewWillAppear`, B `viewIsAppearing`, B
  `viewDidAppear`, C `viewDidDisappear`, then completion. Only B is attached afterward, and B's presentation of C is cleared
  (`dismiss_stack_fullscreen_b`).
- P15. A second controller presented on A is ignored: not loaded, not referenced, no completion (`present_second`). Presenting B again
  while it is presented returns and sends nothing (`present_again_while_presented`).
- P16. The completion runs, with no callback (`dismiss_unpresented`).
- P17. From a controller in no window nothing is presented and the completion does not run. The presenter's view is loaded, B's is not
  (`present_detached`).
- P19. `dismiss` directly after `present`: the whole presentation with its completion, then the whole dismissal with its completion
  (`present_then_dismiss_immediate`). The animated golden, `present_then_dismiss_animated`, ends in the middle of the dismissal even
  after waiting for completion with a 0.94-second bound (`completed` is false).
  Both companion probes, `present_animated_then_dismiss_immediate` and `present_immediate_then_dismiss_animated`, record completed
  dismissal, cleared references, and the full appearance and disappearance order, with the corresponding animated arguments.
  With both calls animated, the app recording `Tests/PresentThenDismissApp/recorded-launch.json` shows the order to the end: the
  whole presentation with its completion, then B `viewWillDisappear`, A `viewWillAppear`, `viewIsAppearing`, `viewDidAppear`,
  B `viewDidDisappear`, completion, with both references cleared afterwards.
- P20. Dismissal with children M of B and K of A: B, M `viewWillDisappear` > A, K `viewWillAppear` > K, then A, `viewIsAppearing` > A, K
  `viewDidAppear` > B, M `viewDidDisappear` (`presentation_children`).
- P22. Presented again, B keeps its view and gets no second loading, safe-area or layout callback (`representation`).
- P23. Present B again from A's `viewDidAppear` during dismissal of full-screen B. The second presentation sets the references and
  B's `isBeingPresented` immediately, with `isBeingDismissed` false on return from `present`. B's old `viewDidDisappear` then reads
  both flags true, retaining the new presenter reference. In the dismissal completion both flags are false and the new presenter
  reference remains. The second presentation's appearance and disappearance callbacks follow with both flags false, then its
  completion. Both completions run, and B is attached and presented by A (`present_from_dismissal_callback`).
- P24. In both full-screen styles, B's loading callbacks run with no presentation references or presenting flag. Presenting C from
  B's `loadView` or `viewDidLoad` takes the presentation slot, and the outer call returns with A presenting C. B remains loaded,
  detached and without a presenter. C's presentation and dismissal complete, and retrying B completes with the normal appearance
  callbacks and without loading B again; B's original completion never runs (`present_load_view_competing_full_screen`,
  `present_load_view_competing_over_full_screen`, `present_did_load_competing_full_screen`, `present_did_load_competing_over_full_screen`).
  Replacing A with C during either loading callback also abandons B's initial request without a completion or references. C
  appears as root and A disappears, and retrying B from C completes without loading B again (`present_load_view_replace_root_full_screen`,
  `present_load_view_replace_root_over_full_screen`, `present_did_load_replace_root_full_screen`,
  `present_did_load_replace_root_over_full_screen`). Removing A's view after `present` returns leaves the references set and B's
  presenting flag true. In both styles the initial presentation completes, B is attached, A is detached, and no retry is necessary.
  With `fullScreen`, A is attached and in the window during its `viewWillDisappear` and detached during `viewDidDisappear`.
  With `overFullScreen`, A receives no appearance callbacks (`present_queued_detach_full_screen`, `present_queued_detach_over_full_screen`).
- S1. The sheet begins 62 points below the top: B's view is 402 by 812 (`sheet_structure`).

### Safe area

- I1. Root view and window: top 62, left 0, bottom 34, right 0 (`root_safe_area`). A `fullScreen` B has the same
  (`presented_safe_area`).
- I2. Window (0, 100, 300, 600): root top 62, window all 0 (`window_below_top`). Window (0, 0, 300, 500): top 62, bottom 0 for both
  (`window_above_bottom`). Window (30, 140, 150, 200): all 0 for both, and no safe-area callback (`window_middle`).
  Moving the first window to x 40, then narrowing it to 150, preserves root top 62 and zero window insets (`window_horizontal_overlap`).
  `window_vertical_overlap` varies y from 0 to 274 at height 600, and the root top stays 62 while the window top falls from 62 to 42 to 0.
  At y 260 and 274 the window bottom is 20 and 34 respectively, while the root bottom remains zero.
  At y 100 the root top is zero at heights 200 and 400, and 62 at heights 600 through 790. At height 790 the window itself also reports top 62.
  The eight `window_height_sweep_y{100,140}_{400_450,451_500,501_550,551_600}` probes record every integer height from 400 to 600:
  root top is zero through 479 and 62 from 480 onward at both origins. Window top stays zero. The measured root and window bounds match
  the requested sizes, including the height 790 window in `window_vertical_overlap`.
  In the eight bottom-edge sweeps `window_bottom_sweep_b{860,874}_{600_640,641_680,681_720,721_760}`, every root bottom matches its
  window bottom (20 or 34 respectively). `window_top_origin_sweep` also preserves the root's original zero bottom during origin changes,
  even as the window's bottom changes. Together the measurements show the root retains system insets when only the window origin changes,
  and recalculates them when resized.
  The three `window_top_sweep_y{70,100,140}_774_790` probes and `window_top_origin_sweep` distinguish the window's top inset rule:
  it remains zero below the top strip with its bottom at or above the display bottom and becomes 62 when the window extends beyond it.
  At y 100 the transition is precisely between heights 774 and 775; at y 70 the entire sweep remains zero, and at y 140 it is 62 throughout.
  The rule the target takes from these, with a 62-point top strip and a 34-point bottom strip on the 402 by 874 screen: a
  window's top inset is 62 when its bottom is below the screen's, and otherwise 62 minus its y, held to 0 through 62; its bottom
  inset is its overlap with the bottom strip. A root's insets are its overlap with the strips, except that its top is 62 from
  height 480 on, and they are recalculated only when its size changes.
  This rule is inferred from the geometries above. The inputs listed as open in the gaps file are not verified against the oracle.
- I3. Hiding the window keeps the insets, and additional insets still count (`hidden_safe_area`). In no window before appearance they are zero,
  also with additional insets (`unattached_safe_area`). The detached manual-layout case A11 gives the observed exception.
- I4. Additional insets are added edge by edge, at once in the setter, and the sum can be negative (`additional_before_show`,
  `additional_after_show`, `additional_negative`).
  The sum may also exceed the root's dimensions: `additional_exceeds_dimensions` records (946, 422, 938, 442) immediately and after layout.
  Each of the twelve `additional_{top,left,bottom,right}_{nan,positive_infinity,negative_infinity}` probes records successful assignment,
  the nonfinite edge stored unchanged, and the same nonfinite value in the corresponding safe-area edge immediately and after layout.
- I5. First appearance: the root view's `safeAreaInsetsDidChange()`, followed by `viewSafeAreaInsetsDidChange()`, between
  `viewWillAppear` and `viewIsAppearing`. A setter that changes the value gives the same pair (`safe_area_callback_order` records
  `viewSafeArea` from the view subclass and `safeArea` from the controller subclass).
- I6. A subview that fills the root has the root's insets. One wholly inside has 0. One from y 20 has top 42. One that begins 30 above the
  root has top 62, not 92: the superview's inset is the limit. A frame change shows at once (`subview_safe_area`).
  A zero-height controller view at the root's origin has top 62 (`uncontained_view`).
  Laying out the root after adding ordinary subviews gives one controller layout callback pair (`subview_safe_area`, `transformed_safe_area`).
- I7. A child over the lower half has bottom 34. Container's and child's additional insets both count: (10, 20, 30, 40) and
  (5, 6, 7, 8) give the child (5, 26, 71, 48) (`child_safe_area`).
  An explicit layout after attaching the child's view gives the parent's layout pair, then the child's `viewIsAppearing` and layout pair.
  No `viewDidAppear` is recorded before the subsequent additional-inset assignments and explicit layout, which gives a layout pair for each controller.
- I8. `transformed_safe_area` records top insets 60.30127 for a rotated view, 52 for a shifted bounds origin, and 44 for its nested view.
  Both geometry changes precede attachment. For an attached child controller's view and its nested view, the initial top insets are
  42 and 32 in each of the five following probes; the other three edges stay zero.
  - `safe_area_after_center`: moving the center gives the child view top 22 immediately; the nested view retains 32 until layout,
    then has 12.
  - `safe_area_after_bounds`: changing the bounds origin and size gives the child top 52 immediately; the nested top remains 32
    until layout, then becomes 52.
  - `safe_area_after_frame`: assigning a new frame gives the child top 22 immediately and the nested top remains 32 until layout,
    when it becomes 12. `safe_area_after_additional`: assigning (15, 3, 5, 7) to the child controller's additional insets gives the
    child (57, 3, 5, 7) immediately, with the nested top remaining 32 until layout, when it becomes 47.
  - All four setters deliver the child view callback followed by its controller callback before returning. Layout delivers the nested
    view callback. Reading the insets at either point adds no callback.
  - `safe_area_after_transform` and `safe_area_after_anchor_point`: assigning an affine rotation or changing the anchor respectively
    leaves both insets unchanged immediately and after layout, with no callbacks.
  - `safe_area_after_transform3d`: assigning a 3D rotation leaves both insets unchanged immediately. On layout they become 12 and 2,
    with callbacks from the child view, its controller, then the nested view. Reading adds no callback.
  - In `safe_area_transform_then_center`, `safe_area_transform_then_bounds` and `safe_area_transform_then_additional`, the affine
    rotation preserves the child view's insets through a subsequent center, bounds or additional-insets setter and through layout.
    None of those setters delivers a callback. Only the bounds case changes the nested view on layout, increasing its top from 32 to
    42 because of the changed bounds origin. The other two leave the nested view's top at 32 and record no layout callback.
  - In `safe_area_anchor_then_center`, `safe_area_anchor_then_bounds` and `safe_area_anchor_then_additional`, the initial anchor change
    preserves both insets, but each second setter recalculates the child view's insets immediately. The center case changes its top to
    0, the bounds case to 17, and assigning additional insets (15, 3, 5, 7) produces (27, 3, 5, 7). In each case the nested view's top
    remains 32 in the setter and changes on layout to 0, 17 and 17 respectively. Each second setter calls the child view and controller,
    and layout calls the nested view. Reads add no callbacks.
  The target retains the current insets for a nonidentity affine transform assigned after attachment, and continues recalculating
  descendants from those retained insets. An anchor change preserves the geometric footprint until a subsequent center, bounds or
  additional-insets assignment, which recomputes the view immediately and its descendants on layout. A 3D transform assignment
  defers recalculation until layout.

### Edge insets values

The type's owner is `UIKit/UIScrollView`; these are what the probes of this area also record of it.

- E1. -0 equals 0, and a value with a NaN does not equal itself; a difference in any one edge makes two values unequal (`edge_values`).
- E2. Setting one field leaves the others (`edge_mutation`).
- E3. The encoded form is an array of four numbers: top, left, bottom, right. A short or empty array gives `valueNotFound`, an object
  `typeMismatch` (`edge_codable`).

## Tint behind a sheet

While a sheet presented by the window's root controller is up, everything in the root's view reads a dimmed tint;
the sheet's content keeps its own, and dismissal restores it. Observed in the step `flag` of
`apps/clean-architecture-swiftui/recorded-trees.json`, and the presenter's child view in the golden
`UIKit/UIViewController/sheet_structure`. The page
https://developer.apple.com/documentation/uikit/uiview/tintadjustmentmode-swift.property describes the dimmed mode as a
desaturated tint; it gives no formula.

| Resting tint | Dimmed tint |
|---|---|
| (0, 0.533333, 1, 1) | (0.524182, 0.524182, 0.524182, 0.8) |
| (1, 1, 1, 1) | (1, 1, 1, 0.8) |
| (0.7, 0.7, 0.7, 1) | (0.7, 0.7, 0.7, 0.8) |
| (0.235294, 0.235294, 0.262745, 0.298039) | (0.237062, 0.237062, 0.237062, 0.238431) |

The four fit one rule, which the target uses: the gray is the luminance of the linearized sRGB components under the
D50-adapted weights 0.2225045, 0.7168786 and 0.0606169, encoded again as sRGB, and the alpha is 0.8 of the resting one.
The red weight is that profile's and no recorded color separates it. When the change happens during an animated
transition, what nested sheets do, and window subviews outside the root's view are not observed.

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
- Safe area: `additionalSafeAreaInsets`, `viewSafeAreaInsetsDidChange()`, and of `UIView`
  `safeAreaInsets` and `safeAreaInsetsDidChange()`.
- Stored values without further effect here: `title`, `isModalInPresentation`, `definesPresentationContext`, `nibName` and
  `nibBundle` of a controller without a nib, `hierarchyInconsistencyException` as a name.

Every other member has an entry and, where its types exist, a declaration that traps.

## Declarations

- `api-docs/UIKit.json` holds every member that the class page and its page of deprecated symbols
  (U/uiviewcontroller-deprecated-symbols) list, with the nested types `Transition`, `ViewLoading` and
  `ShowDetailTargetDidChangeMessage`. A member is marked deprecated only if its page says so for iOS; some are deprecated for
  visionOS alone.
- `UIModalPresentationStyle` had no area and belongs to this one.
- `UIEdgeInsets` belongs to `UIKit/UIScrollView` (`docs/spec/UIKit/UIScrollView.md`, "Edge insets"), with its entries, its compile
  probes and its declaration: a C structure that `UIKit` gives its public name. This area declares no type of that name and no
  member of it, and only uses it, in `additionalSafeAreaInsets` and `UIView.safeAreaInsets`.
  Nine compile probes of the type stay in this area with their goldens and are compiled against the owner's declaration:
  `compile_type_UIEdgeInsets`, `compile_conformances_UIEdgeInsets`, and `compile_UIEdgeInsets_` followed by `init`,
  `init_top_left_bottom_right`, `zero`, `top`, `left`, `bottom` and `right`. No entry names them as its `compileProbe`; the
  owner's entries name the owner's probes. One that fails on the target is named in the gaps file.
- A public override that the target adds in a subclass is a symbol of its own, and has an entry under the subclass's name with the URL of
  the inherited member's page. `UIWindow.frame` is one: the page U/uiview/frame describes it, and no page under `UIWindow` does. Its
  compile probe is `compile_ownership_member_UIWindow_frame` of `UIKit/FirstAppInventory`, which has a golden.
  This area's own probe of both accessors, `compile_UIWindow_frame`, records successful compilation on the oracle.
- `parent` is weak on its page: a child does not keep its container.
- The pages show `hierarchyInconsistencyException` as `class let`, which Swift source can only write as a class property.
- `completion` of both `present` and `dismiss` defaults to nil.
- `UIModalPresentationStyle` is an enum with an `Int` raw value on its page, and no page gives the numbers. The oracle makes a value from
  numbers that have no case (P1), which a Swift enum with those cases cannot hold. The target therefore declares a structure with
  a raw value and a constant for each case, as `UIView.ContentMode` is. `blurOverFullScreen` is for tvOS only [styles].
- The public value types that this area declares with a `BitwiseCopyable` conformance are `@frozen`. Today that is
  `UIModalPresentationStyle` alone. This is a rule of Nashi's build and not a fact of the pages: without it the module's clients see a resilient type, and the
  compiler aborts without a diagnostic in a client that holds one in a `let` (ADR-0262, second amendment). Any value type added here
  with that conformance follows the rule, and its stored properties are then part of its fixed layout.
  `compile_immutable_value_fields` records successful compilation of a client aggregate with that type and `UIEdgeInsets` as
  immutable stored fields.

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
  A window with a root view controller that is lower than the screen's top exclusion still reports all of it: 62 at the top for windows 20 to 60
  points high (`SwiftUI/Layout/ignored_safe_area_low_window`).
- D24. For any other view it is the part of the view that is outside the safe area, so zero for a view wholly inside its superview's
  safe area [safeView].
- D25. `additionalSafeAreaInsets` enlarges the insets of the controller's root view by the given amounts [additional].
- D26. `viewSafeAreaInsetsDidChange()` is called when the insets of the root view change, when `additionalSafeAreaInsets` is
  set, and immediately before the view appears [safeVC]. `safeAreaInsetsDidChange()` is its counterpart on a view [safeView].

### Edge insets

- D27. Documented under D19–D23 of `docs/spec/UIKit/UIScrollView.md`, which owns the type.

### Title

- D28. Setting `title` also renames the controller's navigation item or tab bar item, where it has one [title]. Those items do not
  exist on the target yet.

## Unspecified: confirm with a probe

"Log" means an array of names that overrides append to, each with the controller's name and the value of its argument. Every
override calls super, as the pages require. "State" means, read inside each callback: `parent`, `view.superview` and
`view.window` as nil or not, `isMovingToParent`, `isMovingFromParent`, `isBeingPresented`, `isBeingDismissed`.

### Appearance against the main queue

- M1. Where `viewDidAppear` of a window's first root falls against blocks on the main queue: one queued before the root is
  set, the returns of `makeKeyAndVisible` and `layoutIfNeeded`, and a chain of three blocks queued after them. Probe
  `appearance_against_main_queue`.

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
- C13. Completing containment without a transition or loaded views (D2): after `addChild(_:)`, call
  `didMove(toParent:)` explicitly. Record the callbacks before and after the call, membership and parent identity,
  and whether either view loads (`did_move_without_view`).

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
  Start with visible A with forwarding disabled, add B as a child, insert B's view and call `didMove(toParent:)`, then settle.
  Remove only B's view and settle without any explicit appearance transition (`forwarding_disabled_visible_no_transition`).
  In a second probe after insertion and settlement, B calls `beginAppearanceTransition(true, animated: false)` and
  `endAppearanceTransition()`, settles, and then removes its view without explicit disappearance calls
  (`forwarding_disabled_visible_manual_appearance`). In a third probe repeat that sequence and, after removal and settlement,
  call `beginAppearanceTransition(false, animated: false)` and `endAppearanceTransition()` on B
  (`forwarding_disabled_visible_manual_disappearance`). Record both controllers' containment, appearance, layout and safe-area
  callbacks with moving flags and markers before and after each view operation and manual transition, plus attachment and
  parent membership at the boundaries. This distinguishes automatic insertion and removal with forwarding off from removal of
  a child whose appearance was completed manually, and whether explicit disappearance after removal still delivers callbacks.
  Answered in A10 under "Recorded answers".
- A11. `beginAppearanceTransition(true, animated: true)` on a controller in no window: which callbacks come in the call, which in
  `endAppearanceTransition()`; whether `viewIsAppearing(_:)` comes; whether the view is loaded. Then the same for `false`.
- A12. `begin(true)` followed by `begin(false)` and one `end`, and `end` without `begin`: the log. Also `begin(true)` twice.
- A13. The default value of `shouldAutomaticallyForwardAppearanceMethods` (D10 says true).
- A14. Child's root view after the container's view is resized by its window: how often the layout callbacks come for each; the
  child's frame when nothing sets it. Use an explicit frame for the child and no autoresizing mask.
- A15. Replace visible root A with B, then assign C once from A's `viewWillDisappear(_:)` or, in a separate probe, from A's
  `viewDidDisappear(_:)` (`replace_root_from_will_disappear`, `replace_root_from_did_disappear`). Record all three controllers'
  callback logs, the selected root on entry to and return from the nested assignment, and root identity and view attachment
  after the outer assignment returns and after the run loop.
- A16. With A as the visible root and B presented without animation, replace the root with D. Use `fullScreen` and `overFullScreen`
  in separate probes (`replace_root_presented_fullscreen`, `replace_root_presented_overfullscreen`). Record the callback order, selected
  root, presentation references and view attachment of A, B and D after the assignment and after the run loop. In a third probe,
  `dismiss_after_root_replacement`, dismiss full-screen B after that replacement has settled. Record its completion, the callbacks,
  references and attachment of all three to see whether A returns despite D being the selected root.
- A17. Present full-screen B without animation from visible root A. Assign D as the window's root once inside B's
  `viewWillAppear(_:)`, or separately inside B's `viewDidAppear(_:)` (`replace_root_from_presented_will_appear`,
  `replace_root_from_presented_did_appear`). Record the callbacks of A, B and D, the original presentation's completion,
  root identity, presentation references and attachment before and on return from the nested assignment, on return from
  `present`, and after the run loop.
  Use the same initial presentation and record the same boundaries when A assigns D once from A's `viewWillDisappear(_:)`
  (`replace_root_from_presenter_will_disappear`). Also record the state and callback log after explicit layout of the window and
  D's view, to observe any remaining attachment or callback changes.

- A18. Attach child B once during the first appearance of root A, from each of A's `viewWillAppear(_:)`,
  `viewIsAppearing(_:)`, `viewWillLayoutSubviews()`, `viewDidLayoutSubviews()` and `viewDidAppear(_:)`, in separate public probes
  (`child_from_will_appear`, `child_from_is_appearing`, `child_from_will_layout`, `child_from_did_layout`, `child_from_did_appear`).
  Record both controllers' containment, appearance, safe-area and layout callbacks with moving flags, including markers
  before and after attachment and on return from `addSubview(_:)` and `didMove(toParent:)`. This distinguishes callbacks
  forwarded as part of A's current appearance from a separate appearance of B after A's current callback, including
  whether either form repeats or omits a phase. Record final parent membership and attachment after the run loop.
  All five attachment points are answered in A18 under "Recorded answers".
- A19. Remove B before its appearance finishes, following the ordinary removal sequence of D4. Start with visible root A,
  attach B and immediately remove it in the same run-loop turn. In one probe let the removal settle before attaching B again
  (`child_remove_before_appearance_reattach_later`); in another reattach B immediately in that same turn
  (`child_remove_before_appearance_reattach_immediate`). In a third probe attach B in A's `viewDidLoad()`, remove it
  immediately after `makeKeyAndVisible()` returns, and reattach it after the run loop settles (`child_remove_during_initial_appearance`).
  Record both controllers' joint callback log, moving flags and view attachment at the same call boundaries as A4 and A18,
  including the final parent membership and attachment after reappearance. This distinguishes an interrupted appearance that
  completes before disappearance from one that omits its completion, and whether reattachment cancels a deferred disappearance
  or starts a new appearance. Answered in A19 under "Recorded answers".
- A20. Interrupt B's appearance by removing only its view, keeping B in A's `children` throughout. Use the A19
  attachment steps for visible A, then remove B's view and put it back in the same turn or after the run loop settles
  (`child_view_only_visible_reattach_immediate`, `child_view_only_visible_reattach_later`). Repeat both timings for B attached
  during A's `viewDidLoad()`, removing B's view immediately after showing the window (`child_view_only_initial_reattach_immediate`,
  `child_view_only_initial_reattach_later`). Finally repeat both timings during the initial appearance after B has received
  `viewIsAppearing(_:)`, from B's subsequent `viewWillLayoutSubviews()` before `viewDidAppear(_:)`
  (`child_view_only_after_is_appearing_reattach_immediate`, `child_view_only_after_is_appearing_reattach_later`).
  Record both controllers' joint callback log, moving flags, membership and attachment before and after view removal and
  reinsertion, at settlement when applicable, and after the final run-loop turn. No containment operations accompany the
  removal or reinsertion. This distinguishes interruption of the appearance phase from completion, renewed appearance,
  or deferred disappearance while containment persists. Answered in A20 under "Recorded answers".
- A21. Attach K to visible root A, with K adding its own child M and M's view once from K's `viewWillAppear(_:)`
  (`nested_attach_to_visible_root`). Repeat with the attachment of K itself made from A's first `viewDidAppear(_:)`
  (`nested_attach_from_root_did_appear`). Record the joint containment, appearance, safe-area and layout callbacks of all
  three controllers, moving flags, markers around both view insertions and final parent membership and attachment. This
  distinguishes forwarding of the outstanding phases to newly inserted descendants from independently completing their appearances.
- A22. Place B's view inside a plain UIView wrapper, add the wrapper to visible A's view, and complete B's containment in A.
  After the run loop settles remove only the wrapper, leaving B's view in it and B in A's `children`. After settling put the
  same wrapper back (`wrapped_child_visible_remove_reattach`). In a second probe set up the same wrapped child before A's
  initial appearance and remove the wrapper after A has appeared (`wrapped_child_remove_after_initial_appearance`). Record
  the joint callbacks of A and B with moving flags, markers before and after each view operation, and the wrapper and child
  attachment and containment at each settlement. This distinguishes appearance driven by changes in window membership of
  descendants from behavior that depends on direct subview insertion or removal. Answered in A21 and A22 under "Recorded answers".
- A23. With A and its child B already visible and settled, exchange B for a new child C using the containment steps of D4,
  all in one turn. Insert C before removing B (`settled_child_exchange_add_first`), then in a separate probe remove B before
  inserting C (`settled_child_exchange_remove_first`). Record the joint callback log to distinguish independent appearance
  completions from the outgoing controller's disappearance completing before the incoming controller's appearance.
  In a third probe remove only settled B's view and immediately put it back, keeping B in A's `children`
  (`settled_child_view_reattach_immediate`). Unlike A19 and A20 the initial appearance has completed, so this measures
  whether reattachment cancels the pending disappearance or completes it before beginning a new appearance.
  In a fourth probe, visible A has sibling containers K and L, and K contains M. After all have appeared, perform
  `L.addChild(M)`, `L.view.addSubview(M.view)` and `M.didMove(toParent: L)` in one turn, without separately removing M's view
  (`settled_child_move_between_containers`). This distinguishes appearance callbacks caused by a containment and superview
  change within one window from callbacks caused by entering or leaving that window. For all four probes record the initial
  appearance log, the subsequent containment, appearance, safe-area and layout callbacks with moving flags and markers around
  each view operation, and membership and attachment after the exchange, reattachment or move has settled. Answered in A23
  under "Recorded answers". An additional probe (`initial_sibling_opposite_view_order`) adds K, then L to A before showing
  its window, but inserts their views in L, K order. Record both orders before showing and after settling, the attachment state,
  and the joint initial appearance and layout callbacks. With these inputs a reverse containment traversal gives L then K,
  while a reverse subview traversal gives K then L. Answered in A23 under "Recorded answers".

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
  `viewWillDisappear(_:)`, the completion, and the state of the references after it (D19). With B `fullScreen` and C `overFullScreen`,
  then with both B and C `fullScreen` (`dismiss_stack_fullscreen_a`, `dismiss_stack_fullscreen_b`). The second pair records whether
  B, already offscreen before dismissal, receives disappearance callbacks on dismissal of the whole stack or appearance callbacks
  when only C is dismissed. Record view attachment before and after to distinguish these cases.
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
- P23. Dismiss full-screen B from A, and request presentation of B again exactly once from the returning A's
  `viewDidAppear(_:)` (`present_from_dismissal_callback`). Record the callback log, both completion callbacks and the presentation
  references and B's `isBeingPresented` on return from the dismissal call and after the run loop.

- P24. From visible root A, present B without animation with each of `fullScreen` and `overFullScreen`. From B's
  `loadView()` after setting its view, or separately from B's `viewDidLoad()`, call `A.present(C, animated: false)` with
  the same style. The four `present_load_view_competing_*` and `present_did_load_competing_*` probes record which
  request acquires the presentation references and which completion and appearance callbacks run. In four separate
  `present_load_view_replace_root_*` and `present_did_load_replace_root_*` probes, assign C as the window root from
  the same B callbacks, observing whether the initial presentation continues after root replacement.
  In `present_queued_detach_full_screen` and `present_queued_detach_over_full_screen`, remove A's view from its
  superview immediately after the initial `present` returns, leaving A as the window's root. Observe whether the
  queued presentation starts after that detachment.
  All ten probes record the joint callback log, root, presentation references, presenting and dismissing flags,
  attachment and load state at the nested calls and returns, completion callbacks, and settled run-loop boundaries.
  After settling, dismiss the competing C when it is attached and has a presenter, or restore A's original view attachment
  if B needs a retry in the detachment case. If B is detached or lacks a presenter, attempt presentation again from the visible root
  (C after root replacement, A otherwise). Record the retry, its completion and its final state; if B is still
  presented and attached, record that no retry was needed. This distinguishes a cleared abandoned transaction from
  one retaining stale references or preventing later presentation. Answered in P24 under "Recorded answers".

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
  After attachment, start with a child controller view crossing the top unsafe strip and a nested subview.
  In separate probes change only the child's `center`, `bounds` (origin and size), `transform`, `transform3D` or `anchorPoint`
  (`safe_area_after_center`, `safe_area_after_bounds`, `safe_area_after_transform`, `safe_area_after_transform3d`,
  `safe_area_after_anchor_point`). Record both views' insets before the change, immediately after it and after layout.
  Record the child view, controller and nested view safe-area callbacks at the setter and layout boundaries, including any
  callbacks caused by reading the insets themselves. This distinguishes recomputation in the setter from recomputation on read or layout.
  Use the identical initial hierarchy for two further independent changes: assign the child view's `frame` with a new origin and size
  (`safe_area_after_frame`, I6), or assign the child's `additionalSafeAreaInsets` with no preceding geometry change
  (`safe_area_after_additional`, I7). Record both views and the same callback boundaries to distinguish immediate descendant updates
  from updates deferred to layout.
  To measure the lifetime of retained safe-area geometry, repeat the attached affine transform and anchor-point cases, each followed
  by layout and then a separate center, bounds or additional-insets assignment. The six public probes are
  `safe_area_transform_then_center`, `safe_area_transform_then_bounds`, `safe_area_transform_then_additional`,
  `safe_area_anchor_then_center`, `safe_area_anchor_then_bounds` and `safe_area_anchor_then_additional`.
  Observe both views' insets and all three safe-area callbacks at the same boundaries for each of the two mutations. This distinguishes
  a later setter that recomputes the geometry from one that applies its change using the retained safe-area footprint.
- I9. `safeAreaInsets` of the view of a controller presented `fullScreen`, not animated, at the end.

### Edge insets values

Answered, and kept as the description of the existing probes. Further questions about the type go to `UIKit/UIScrollView`.

- E1. `zero`, `UIEdgeInsets()`, the four fields of a value made by the long initializer, and equality for values that differ in one edge,
  for -0 against 0, and for a NaN against itself.
- E2. Changing each field of a variable leaves the others.
- E3. `JSONEncoder` output of (1, 2, 3, 4), as text: an array of four numbers or a keyed object, and the order. `JSONDecoder` of it gives an
  equal value; decoding three numbers, an object in place of an array and an empty array: the kind of `DecodingError`.

## Target

- The target ends an animated presentation or dismissal at once on the virtual clock. The order of the callbacks with
  `animated: true` (P5, P9), the arguments, the completion and the point at which `present` returns have to match; the intermediate
  frames and the time do not exist on the target.
- The root view of a window filling the pinned device's screen must have the insets recorded in I1. Windows smaller than the screen
  or extending beyond it are covered by the retained I2 probes and the gaps file.
- A10: when a visible container disables automatic forwarding, the target schedules layout upon insertion or removal of its
  child's view without changing the child's appearance state or supplying appearance callbacks. Explicit begin and end calls
  remain responsible for appearance and disappearance, including removal through an ancestor view.
- A18: a container still performing its initial appearance forwards the remaining phases to children attached from its callbacks,
  including the moving flags of the newly attached child. An attachment made during `viewDidAppear` completes its appearance before
  the next layout pass. A separately scheduled attachment to an already appeared container completes its own phases (A2), and the
  container's forwarding pass does not complete it again. As required by AppLaunch D29, the target marks `viewIsAppearing` as sent
  before entering the callback, so a root replacement that interrupts the same appearance cannot deliver it twice.
- A19: the target invalidates queued appearance work when an attachment is interrupted. A pending attachment to a visible
  container delivers `viewIsAppearing` and begins disappearance before removal, and its deferred disappearance is superseded
  by a new attachment in the same turn. A child whose initial forwarded appearance had only delivered `viewWillAppear` resumes
  the appearance at the next attachment without repeating that callback.
- A20: the target preserves the interrupted attachment's moving-in flag if reinsertion cancels its deferred disappearance;
  a completed deferred disappearance delivers `didMove(toParent:)` with the current parent even when containment was retained.
  A suspended forwarded appearance keeps track of whether `viewIsAppearing` has already run. Interruption during its layout
  invalidates the container's layout, so another container layout pair occurs before `viewDidAppear`. Resumption continues the
  appearance without repeating phases already delivered.
- A21–A22: before sending an attaching controller's subsequently added descendants their `viewWillAppear`, the target prepares
  their outstanding attachment phases. Moving a plain view between window hierarchies notifies the outermost controller views
  in its subtree; those controllers forward to their own children. Removal of an ancestor leaves the moving-out flag false.
  When a wrapper is reinserted after its child's settled appearance and disappearance, the target sends `viewIsAppearing`
  after entering the window and before returning from insertion.
- A23: the target completes independent arrival and departure work in the order in which each was queued. A settled child
  reinserted into the same container before disappearance completion cancels that deferred disappearance and receives its
  appearing phase as soon as it reenters the window. Moving-out flags on direct removal reflect a pending containment removal
  or interrupted moving-in appearance. A same-window transfer between containers leaves appearance intact and schedules
  the destination's layout before the former container's. During initial appearance, the target forwards sibling layout
  in reverse view hierarchy order, while the will- and did-appearance callbacks use containment order (A23's two sibling-order probes).
- P24: the target revalidates the presentation slot, containment, window and original root after loading a full-screen or
  over-full-screen destination, preserving a competing presentation or replacement root. Detaching the original root's view after
  `present` returns does not cancel the queued presentation while its original container remains in the window. For `fullScreen`
  the target reattaches the view before its disappearance callbacks, and for `overFullScreen` it leaves the view detached. If the
  queued presentation still owns its references but cannot start in its original window, the target clears them and the presenting
  flag before removing the presentation container.
- During dismissal the target clears each old presentation relationship once before its completion callbacks, preserving any new
  presentation established by a callback (P23). During root replacement it invalidates the old appearance generation before sending
  the old root disappearance callbacks. The root property retains the old controller until the new assignment is installed. A nested
  assignment in `viewWillDisappear` and the outer assignment both finish their appearances (A15); an assignment in
  `viewDidDisappear` interrupts the current appearance and completes its disappearance before the next appearance.
  If the old root's presentation has settled, the target completes that dismissal synchronously first (A16). A dismissed controller
  may restore its presenter only while the original window root and the presenter's destination are still in place. During an in-progress
  presentation, root replacement preserves that transaction and its original container until the replacement's appearance completes.
  It finishes the presentation and balances the old root's callbacks in the deferred removal (A17).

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

Non-finite insets or frames get no further probes in this area. The points below are otherwise open; the gaps file says what
the oracle records and what the target gives for the probes that exist.

- The root's top threshold is established at integer heights 479 and 480 at two origins, both 300 points wide. Fractional
  heights around that boundary and other widths are unmeasured.
- Windows of height below 480 that overlap the top strip and are then moved or resized, and windows extending beyond the
  display bottom at heights below 600, are unmeasured, as are fractional offsets at the crossing of the bottom edge. Inputs:
  the root and window insets and frames of I2's sweeps at those origins and heights.
- D7 for a view that enters a visible window: both probes of C11 run without one. Inputs: the same two forms with the other
  controller's view in a visible window, each as a dangerous probe.
- How long the two-animation immediate pair takes is unmeasured: `present_then_dismiss_animated` reaches its 0.94-second
  completion bound before the dismissal is over, and R19 leaves no room for a longer one. Its callback order is recorded under
  P19.
- A18 does not measure insertion during an animated modal appearance or manual appearance. Use the same markers and
  callback records as A18 with those inputs.
- The detached manual-layout inset in A11 was observed for a zero-sized outer view. Other detached view sizes and additional insets
  during manual appearance are unmeasured.
- A16 measures root replacement after presentation has settled; A17 measures replacement from the presented controller's appearance
  callbacks and the presenter's `viewWillDisappear`. Replacement outside those callbacks while a presentation or dismissal is pending, or during a dismissal appearance
  callback, is unmeasured. The target invalidates old dismissal requests and checks that the presentation's
  original root still owns the window before restoring a covered presenter.
- I8 measures an affine rotation and one anchor change. Other affine matrices, and restoring identity after the rotation, are
  unmeasured. The target retains insets for a nonidentity affine transform assigned after attachment and resumes recomputation
  on a return to identity.
- Rotation and other devices. Inputs that would settle them: the probes of P12 and I1 on them.
- Interactive dismissal of a sheet by a drag, and `isModalInPresentation` during one.
- `currentContext` and `overCurrentContext` from a presented controller or with a defined context (from the root: `UIKit/ElevatedLevel`), and `popover` and `custom` presentations. Inputs: P4 with a child that defines the context; a delegate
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
