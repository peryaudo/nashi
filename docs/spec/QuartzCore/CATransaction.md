<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/CATransaction

Spec memo for `CATransaction` without animation. Statements under "Documented behavior" are own-words
summaries of the cited pages. What the oracle answered is under "Oracle answers", with the public probe
that records it.

## Sources

Read 2026-12-22, one page at a time. `Q` stands for `https://developer.apple.com/documentation/quartzcore`,
`T` for `Q/catransaction`, `F` for `Q/camediatimingfunction`, `G` for
`https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreAnimation_guide`.

| Tag | Page |
|---|---|
| [T] | T |
| [begin] [commit] [flush] | T/begin(), T/commit(), T/flush() |
| [dur] | T/animationduration(), T/setanimationduration(_:) |
| [tim] | T/animationtimingfunction(), T/setanimationtimingfunction(_:) |
| [dis] | T/disableactions(), T/setdisableactions(_:) |
| [comp] | T/completionblock(), T/setcompletionblock(_:) |
| [kv] | T/value(forkey:), T/setvalue(_:forkey:) |
| [lock] | T/lock(), T/unlock() |
| [K] | Q/transaction-properties and the four pages Q/kcatransaction… |
| [F] | F, F/init(name:), F/init(controlpoints:_:_:_:), F/init(coder:), F/getcontrolpoint(at:values:) |
| [N] | Q/camediatimingfunctionname, its init(rawvalue:) and five constant pages, Q/predefined-timing-functions |
| [CFTI] | https://developer.apple.com/documentation/corefoundation/cftimeinterval |
| [Ladv] | G/AdvancedAnimationTricks/AdvancedAnimationTricks.html |
| [Lbasic] | G/CreatingBasicAnimations/CreatingBasicAnimations.html |
| [Llay] | Q/calayer/setneedslayout(), Q/calayer/layoutifneeded() |
| [Ldisp] | Q/calayer/setneedsdisplay(), Q/calayer/displayifneeded() |
| [V] | https://developer.apple.com/documentation/uikit/uiview/setneedslayout(), …/layoutsubviews() |

## Scope

- `CATransaction` with all members its page lists, and the four key constants.
- `CAMediaTimingFunction` and `CAMediaTimingFunctionName`, which the timing function members take and
  return, with all members their pages list. No animation uses them here.
- `CFTimeInterval`, the CoreFoundation name of `Double` [CFTI], in the signature of the duration members.
  No other Nashi module declares it, so this area does.
- Animations, actions and `CALayer`'s presentation tree are outside. No probe plays an animation.
- The compile probes are shared by group (six for the whole inventory) to stay within the item's
  forty public probes.

## Documented behavior

Transactions
- Every change of a layer tree belongs to a transaction, which gathers changes into one atomic update of
  the render tree. Transactions nest [T].
- A change made with no transaction open creates an implicit one, committed when the thread's run loop next
  iterates [T]. The guide says Core Animation makes it whenever an explicit or implicit animation is added [Ladv].
- `begin()` opens an explicit transaction on the current thread, nested in the current one if there is one
  [begin]. Each `begin()` is matched by a `commit()`; animations start only when the outermost commits [Ladv].
- `commit()` commits the changes of the current transaction and raises an exception when there is none
  [commit]. Exercise that precondition only in an isolated probe.
- `flush()` flushes an implicit transaction that exists, waiting for nested explicit ones to complete. It
  happens by itself at the end of the run loop turn in every mode; a thread without a run loop has to call it
  [flush].
- `lock()` and `unlock()` take and release a recursive spin lock that keeps layer values valid between
  reading and writing them [lock] [T].

Values
- Each transaction has its own scope of keyed values. `setValue(_:forKey:)` writes the innermost scope;
  `value(forKey:)` searches the innermost and then the enclosing ones [kv].
- `setAnimationDuration(_:)` sets the duration of the group's animations; `animationDuration()` returns the
  duration used [dur]. The value under `kCATransactionAnimationDuration` is an `NSNumber` [K].
- `animationTimingFunction()` and its setter are conveniences over the value under
  `kCATransactionAnimationTimingFunction`, a `CAMediaTimingFunction` [tim] [K]; the setter takes nil.
- `setDisableActions(_:)` stores an `NSNumber` holding the flag under `kCATransactionDisableActions`, and
  `disableActions()` returns that value's `boolValue`. True suppresses the implicit actions of property changes
  in the group [dis] [K].
- The completion block takes and returns nothing and runs on the main thread once all animations added later
  by the group have finished or been removed. When none is added before the group commits, or before the block
  is replaced by another, it is called at once [comp] [K]. `kCATransactionCompletionBlock` names it [K].

Timing functions
- A `CAMediaTimingFunction` is one cubic Bézier segment from (0,0) to (1,1) with two further control points,
  given as four `Float`s to `init(controlPoints:_:_:_:)` [F].
- `getControlPoint(at:values:)` writes the x and y of point 0 to 3 into the two floats at the pointer; the
  index has to be in that range [F].
- The control points c1, c2 of the named functions [N]:

| Name | c1 | c2 |
|---|---|---|
| `linear` | (0, 0) | (1, 1) |
| `easeIn` | (0.42, 0) | (1, 1) |
| `easeOut` | (0, 0) | (0.58, 1) |
| `easeInEaseOut` | (0.42, 0) | (0.58, 1) |
| `default` | (0.25, 0.1) | (0.25, 1) |

Layout and drawing
- A layer marked by `setNeedsLayout()` gets `layoutSublayers()` in the next update cycle; `layoutIfNeeded()`
  lays out at once, from the highest ancestor that needs it [Llay]. A layer marked by `setNeedsDisplay()` is
  displayed in the next cycle unless `displayIfNeeded()` asks earlier [Ldisp].
- A view marked by `setNeedsLayout()` is laid out in the next update cycle [V].
- Animations normally start after the current run loop cycle ends, and need a run loop [Lbasic].
- None of these pages says that `flush()` or `commit()` performs that layout or drawing.

## Oracle answers

Recorded by goldens of other areas (public probes).

- In a shown window a marked drawing view draws once on `CATransaction.flush()`, at scale 3, with no call
  before it; a detached view and a view in a hidden window draw nothing on flush
  (`UIKit/DrawRect/first_shown_window_flush`, `first_detached_flush`, `first_hidden_window_flush`;
  [DrawRect](../UIKit/DrawRect.md) Q8).
- With view 0, its children 1 and 2 and child 3 of 1, the window flush draws in the order 0, 2, 1, 3
  (`UIKit/DrawRect/hierarchy_order_window_flush`, Q16).
- A child attached to a parent is alive after a flush, and released once removed from it. A parent that only
  a child points to is alive before a flush and released after one
  (`QuartzCore/CALayer/sublayers_lifetime_flushed`, `sublayers_lifetime_repeated_commits`,
  `superlayer_lifetime_flushed`, each flush in its own autorelease pool; [CALayer](CALayer.md) U31).
  Without a flush such a layer is still alive after the pool drains (`sublayers_lifetime`,
  `superlayer_lifetime`).

## Answered by the probes of this area

Probe names are under `QuartzCore/CATransaction/`.

- U1, U2. Outside and inside a transaction the duration is 0.25 and disable-actions false; `value(forKey:)`
  gives 0.25 and 0 under those two keys and nil under the other two and under an unset key; the timing function
  and the block are nil (`duration_default`, `values_default`, `custom_key_storage`).
- U3, U4. The constants are "animationDuration", "disableActions", "animationTimingFunction" and
  "completionBlock". The setters' values are `NSNumber`s, the function object itself, and a non-nil block; the
  getters read what `setValue` stored, a non-zero number being true (`setters_under_keys`, `values_to_getters`).
- U5. The string "2" under the duration key reads back as the number 2. An `Int` under the timing key is stored,
  and the getter returns it, not nil (`wrong_type_strings`, `wrong_type_timing`).
- U6. -1, infinities and NaN are stored as given (`duration_unusual_values`).
- U7. An arbitrary key keeps the object (`custom_key_storage`).
- U8, U9. An inner transaction reads the outer values; what it sets is gone after its commit. Setting nil in it
  hides the outer value until that commit: the duration reads 0 (`nesting_inner_reads`,
  `nesting_outer_restored`, `nil_in_inner_scope`).
- U10, U11. A setter with no transaction opens one that `begin()` nests in, that `flush()` and a run loop turn
  commit, and that a flush inside an explicit transaction commits with the outermost commit
  (`implicit_value_lifetime`, `implicit_from_layer_change`, `flush_with_explicit_open`).
- U12. The simulator contradicts [commit]: `commit()` with no transaction returns, and with only the implicit
  one commits it (`commit_without_transaction`, `commit_of_implicit`).
- U13, U14, U16. A block is not called during `commit()` or `flush()`; it is called on the main thread by a
  later run loop turn, an inner transaction's before the outer's. A block set inside a block is called too
  (`completion_timing`, `completion_nested_order`, `completion_implicit_and_reentrant`).
- U15. A block that is replaced, also by nil, is still called, before the one that replaced it. An inner
  transaction's `completionBlock()` gives the outer block (`completion_replaced`).
- U17. `lock()` nests and changes no value (`lock_nested_around_setter`).
- U18, U19. The outermost `commit()`, a `flush()` with no explicit transaction, and a run loop turn lay out and
  then draw a shown window; an inner commit and a flush inside an explicit transaction do not. A plain layer
  added to the window's layer after a view is laid out before that view. A new layer is laid out without
  `setNeedsLayout()`. Detached layers and views, and those in a hidden window, are neither laid out nor drawn
  (`layout_*`).
- U20. A marked plain layer in a shown window gets `display()` once (`layer_display_shown_on_flush`).
- U21. The getter returns the instance that was set (`timing_function_identity`).
- U22. Points 0 and 3 are (0,0) and (1,1); 1 and 2 are the floats given, also outside 0...1
  (`control_points_named`, `control_points_outside_unit`).
- U23. The raw values are the names; `init(name:)` gives one instance per name, and a function with the same
  points is `==` to it (`name_strings_and_equality`).
- U18. Marked sibling views are laid out frontmost first, each with its subtree before the next sibling
  (`layout_shown_sibling_order`).
- U18. `setNeedsLayout()` on a view's backing layer lays the view out. A view's `layoutSubviews()` runs inside
  its layer's `layoutSublayers()`, so an override in a `layerClass` runs around it
  (`QuartzCore/CALayer/backing_layer_setNeedsLayout`, `backing_layer_layoutSublayers_override`).
- U10. A layer property change that marks nothing opens a transaction that holds a later `commit()`
  (`QuartzCore/CALayer/property_change_holds_later_commit`).
- U18. `layoutSublayers()` called by the app on a view's backing layer runs `layoutSubviews()` at once, and a
  following flush lays out nothing (`QuartzCore/CALayer/backing_layer_layoutSublayers_direct_call`).
- U10. Setting a layer property to the value it has opens no transaction: a following `commit()` lays out
  (`QuartzCore/CALayer/same_value_change_before_commit`, with `borderWidth`; the target treats every layer
  property so).
- U18. A plain layer is marked for layout by a change of its bounds size and by an added or removed sublayer,
  not by a move; `needsLayout()` then returns true and a flush lays it out
  (`QuartzCore/CALayer/plain_layer_resize_then_flush`, `plain_layer_move_then_flush`,
  `plain_layer_child_added_then_flush`, `plain_layer_child_removed_then_flush`).
- U20. A flush displays a marked standalone layer, which then holds contents, also when it is of the class
  `CALayer` or its `draw(in:)` draws nothing. A view's `layerClass` that overrides only `draw(in:)` has it
  called and holds none when it draws nothing (`QuartzCore/CALayer/marked_base_class_layer_flush`,
  `marked_drawing_layer_flush`, `view_drawing_layer_class_flush`).
- U13, U15. A `@convention(block)` value under `kCATransactionCompletionBlock` is the completion block: the
  getter and `value(forKey:)` then give it, and nil or a second value replaces it as `setCompletionBlock` does,
  the replaced block still being called (`completion_timing`, `completion_replaced`). The target traps on a
  value that is no block.
- U18. `setNeedsLayout()` on the backing layer of a view does not call the view's override of
  `setNeedsLayout()` (`QuartzCore/CALayer/backing_layer_mark_view_override`).
- U18. A new layer, and an added layer with no size, need no layout; a size does mark
  (`QuartzCore/CALayer/new_layer_needsLayout_state`, `frameless_layer_added_layout`).
- U18. A plain sublayer added to or removed from a view's layer marks the view: `needsLayout()` of its layer
  is true and a flush lays it out, without a call of `setNeedsLayout()`
  (`QuartzCore/CALayer/view_layer_sublayer_change_layout`).
- U20. A view's `layerClass` whose `draw(in:)` fills a rectangle holds contents after a flush
  (`QuartzCore/CALayer/view_layer_class_filled_contents`).
- A navigation controller's layout turn replaces a frame the app gave its navigation bar
  (`UIKit/UINavigationController/bar_frame_set_by_app`).
- A layer attached in a transaction, and its parent, stay alive until the commit
  (`QuartzCore/CALayer/sublayers_lifetime`, `superlayer_lifetime`, `superlayer_lifetime_flushed`).
- A layout that adds and removes a sublayer of its own layer, or changes its own layer's bounds size, does
  not mark the layer again, for a standalone layer and for a view's layer (U18:
  `QuartzCore/CALayer/layout_adding_own_sublayer_repeat`, `layout_resizing_own_bounds_repeat`,
  `view_layout_adding_sublayer_repeat`, `view_layout_resizing_bounds_repeat`).
- A new bounds size set on a view's layer, not through the view, marks the view, which lays out once at the
  next flush (U18: `QuartzCore/CALayer/view_layer_bounds_set_directly`).
- A `setNeedsLayout()` that a layer's or view's own layout makes, on the layer or on the view, is carried out in
  the same flush, which lays it out twice and leaves no mark (U18:
  `QuartzCore/CALayer/layout_marking_itself_repeat`, `view_layout_marking_layer_repeat`,
  `view_layout_marking_view_repeat`).
- A view's layout that changes only its bounds origin does not mark it (U18:
  `QuartzCore/CALayer/view_layout_moving_origin_repeat`).
- A layout that calls `setNeedsLayout()` on each of its first ten calls is run eleven times within the first
  flush, which leaves no mark (U18: `QuartzCore/CALayer/layout_marking_itself_ten_times`,
  `view_layout_marking_view_ten_times`).
- A hosted SwiftUI view that writes its state from `onAppear` is rendered with the new value within the first
  flush, which leaves its hosting view unmarked (U18: `SwiftUI/Updates/hosting_appear_write_on_flush`).

## Not probed

- A layout that marks itself without end, or two layouts that keep marking each other: the target repeats the
  layout of a shown window a hundred times in a commit and leaves what is still marked to the next turn; inputs
  would be a `layoutSubviews()` that calls `setNeedsLayout()` on its first thousand calls, and the count after
  one flush.
- A view's own `layoutSubviews()` that adds, reorders or removes subviews: the target does not mark the view
  again, as for sublayers; inputs would be each of those calls, one flush and the layout count.
- A further `setNeedsLayout()` on a view of SwiftUI's own after its layout in a commit: the target lays it out
  on the next turn of the run loop; inputs would be a hosted view whose state is written from each layout
  callback, and the body log after one flush.
- A change of only the bounds origin (the target marks nothing) and a reorder of sublayers (the target marks
  the parent).
- The pixels a marked standalone layer of the class `CALayer` holds after a display: the target's are blank.
- Threads other than the main thread, and `lock()` contention: inputs would be two threads changing one layer.
- Completion blocks waiting for animations: no animation is played in this area.
- Archiving of `CAMediaTimingFunction` (`init(coder:)`, `NSCoding`): inputs would be an archive round trip.
- A navigation bar that SwiftUI places keeps that frame through a later layout on the target; inputs would be
  a hosted bar's frame before and after a layout turn.
- A duration under its key that is neither number nor string: the target traps.
- A plain Swift closure under the completion block key: it is not a block, and the run loop turn after the
  commit would call what was stored, so the probe may end the process. It would need a probe of its own, and
  the area is at its 40 public probes; in an existing probe it would risk that probe's records.
- A flush or commit made from inside layout or drawing: the target leaves it to the next run loop turn.
- An `unlock()` without a `lock()`: its inputs would change the process-wide lock that later probes of the
  same process use, with no way to restore it.
- `getControlPoint(at:values:)` with an index outside 0...3: documented as outside the range [F]; the input
  would be index -1 or 4.

## Ended the process

- `wrong_type_strings` called the class method `CATransaction.setValue(_:forKey:)` inside `begin()` with the
  string "2" under `kCATransactionDisableActions`. The oracle raised `NSInvalidArgumentException`
  (`charValue` not recognized by the string) and ended the process. Precondition: the value under that key
  answers `charValue`, as a number does. The repaired probe stops one step short, with the string under the
  duration key only; `values_to_getters` sets `Bool`, `Int` and `NSNumber` under the flag key.
- `name_unknown_raw_value` called `CAMediaTimingFunction(name:)` with the raw value "probeUnknownName". The
  oracle raised `CAMediaTimingFunctionInvalid` (unknown timing function name) and ended the process.
  Precondition: the raw value is that of a named function. The repaired probe builds the unknown name without
  passing it on, and passes a name rebuilt from a known raw value.

## Probe coverage

Every public probe has a golden. Each behavior probe starts with `flush()`, except those that only build
timing functions or names, and closes what it opens.

Compile probes named in `api-docs/QuartzCore.json`: `compile_type_CATransaction`,
`compile_CATransaction_transactions`, `compile_CATransaction_values` (with `CFTimeInterval`),
`compile_CATransaction_keys` (with the constants), `compile_type_CAMediaTimingFunction`,
`compile_type_CAMediaTimingFunctionName`.

| Item | Public probes |
|---|---|
| U1 | `duration_default` |
| U2 | `values_default` |
| U3, U4 | `setters_under_keys`, `values_to_getters` |
| U5 | `wrong_type_strings`, `wrong_type_timing` |
| U6 | `duration_unusual_values` |
| U7 | `custom_key_storage` |
| U8, U9 | `nesting_inner_reads`, `nesting_outer_restored`, `nil_in_inner_scope` |
| U10 | `implicit_value_lifetime`, `implicit_from_layer_change` |
| U11 | `flush_with_explicit_open` |
| U12 | `commit_of_implicit`, `commit_without_transaction` |
| U13–U16 | `completion_timing`, `completion_nested_order`, `completion_replaced`, `completion_implicit_and_reentrant` |
| U17 | `lock_nested_around_setter` |
| U18 | `layout_detached_layer`, `layout_detached_and_hidden_view`, `layout_shown_on_flush`, `layout_shown_on_turn`, `layout_shown_sibling_order` |
| U19 | `layout_shown_on_commit`, `layout_shown_flush_inside_explicit` |
| U20 | `layout_detached_layer`, `layer_display_shown_on_flush` |
| U21 | `timing_function_identity` |
| U22 | `control_points_named`, `control_points_outside_unit` |
| U23 | `name_strings_and_equality`, `name_unknown_raw_value` |

Holdout probes under `conformance/holdout/QuartzCore/CATransaction/` cover some of these behaviors with other
inputs.

## `CACurrentMediaTime()`

`compile_CACurrentMediaTime` covers this function's entry
(<https://developer.apple.com/documentation/quartzcore/cacurrentmediatime()>: the current absolute time in
seconds, as a `CFTimeInterval`). It was added for [the virtual clock](../NashiHost/VirtualClock.md), which says
what reads it in a session; no value of it is recorded on the oracle.
