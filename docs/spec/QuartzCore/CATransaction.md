<!-- SPDX-License-Identifier: Apache-2.0 -->
# QuartzCore/CATransaction

Spec memo for `CATransaction` without animation. Statements under "Documented behavior" are own-words
summaries of the cited pages. No probe of this area has run; the only oracle answers are those the
goldens of other areas record, listed under "Oracle answers".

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

## Unspecified: confirm with a probe

Each probe records values before it changes anything, and calls `flush()` where it needs a known state.
Record types with `is`/`as?`, never descriptions or addresses. Use detached layers only, except in U18–U20.

- U1. Default `animationDuration()` with no transaction, after `begin()`, and after `flush()`: 0, 0.25 or
  another number.
- U2. Default of `value(forKey:)` for each of the four keys, outside and inside `begin()`: nil or a value;
  for a value, its number. `animationTimingFunction()` and `completionBlock()` unset: nil or an object.
- U3. The four constants' strings.
- U4. After each convenience setter, what `value(forKey:)` returns under the constant: non-nil, `is NSNumber`,
  the number or flag, the identical object (`===`). The reverse: `setValue` with an `Int`, `Double`, `Bool`
  or `NSNumber`, then the convenience getter.
- U5. Wrong type under a known key (the `String` "2" for the duration and for disable-actions, an `Int` for
  the timing function): the getter gives the parsed value or the default, or the process ends; and what
  `value(forKey:)` then gives.
- U6. Negative, infinite and NaN durations: stored as given, clamped, or replaced.
- U7. An arbitrary key: stored and read back (same object, for a class instance) or not; an unset key gives nil
  or the process ends.
- U8. Nesting: whether the inner getter shows the outer's duration, flag, timing function, block and custom
  key, or the default; after the inner `commit()`, whether the outer value is unchanged and a value set only
  in the inner one is gone.
- U9. `setValue(nil, forKey:)` and `setAnimationTimingFunction(nil)` in an inner scope with an outer value:
  the outer value shows again, or nil.
- U10. Implicit transaction: a value set with no `begin()`, read back at once, after `flush()`, and after one
  run loop turn without flush. Whether a following `begin()` sees it. Whether a transaction opened by a layer
  change behaves as one opened by a setter.
- U11. `flush()` inside an explicit transaction: explicit values kept or reset. An explicit transaction with a
  flush inside, opened over an implicit value: after its commit, the implicit value remains or is reset.
- U12. `commit()` with nothing open, and with only an implicit transaction (after a setter): returns (and
  whether the value is reset), or the process ends. Also a second `commit()` after one `begin()`.
- U13. Completion block with no animation: the number of calls right after `setCompletionBlock`, right after
  `commit()`, after `flush()`, and after a run loop turn; `Thread.isMainThread` inside it.
- U14. Nested transactions that each have a block: the inner one called at its own commit, or both at the
  outer commit, and which first.
- U15. Setting a second block, or nil, before commit: whether the first is called at replacement, at commit, or
  never. `completionBlock()` in the same and in an inner scope: nil or a block, and calling it shows which.
- U16. A block set in the implicit transaction: called at `flush()` or at the run loop turn. A block set from
  inside a block: when it is called.
- U17. `lock()`/`unlock()` nested twice around a setter: returns, and whether the value read after `unlock()`
  differs from one set with no lock.
- U18. Layout on flush: the log of `layoutSubviews()` / `layoutSublayers()` for a marked view or layer,
  detached, in a hidden window and in a shown window, with flush and with a run loop turn; and whether layout
  precedes `draw(_:)`.
- U19. Whether the outermost `commit()` alone lays out or draws in the shown window, or only a later flush or
  run loop turn does; the same for an inner commit, and for a flush inside an explicit transaction.
- U20. A plain `CALayer` subclass marked with `setNeedsDisplay()`, attached to a shown window: `display()` on
  flush or not; detached: not or once.
- U21. `animationTimingFunction()` after setting an instance: the identical object or another.
- U22. `getControlPoint` for indices 0 to 3 of each name and of `init(controlPoints:)`, including control
  points outside 0...1 (stored as given or clamped).
- U23. The raw strings of the five names; a `CAMediaTimingFunctionName` with another raw value given to
  `init(name:)`: an object (with which points) or the process ends. Whether two `init(name:)` calls with one
  name give the same instance or `==` objects.

## Not probed

- Threads other than the main thread, and `lock()` contention: inputs would be two threads changing one layer.
- Completion blocks waiting for animations: no animation is played in this area.
- Archiving of `CAMediaTimingFunction` (`init(coder:)`, `NSCoding`): inputs would be an archive round trip.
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

Goldens exist for part of the probes; the oracle's answers are in them. Each behavior probe starts with `flush()`, except those that only build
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
| U18 | `layout_detached_layer`, `layout_detached_and_hidden_view`, `layout_shown_on_flush`, `layout_shown_on_turn` |
| U19 | `layout_shown_on_commit`, `layout_shown_flush_inside_explicit` |
| U20 | `layout_detached_layer`, `layer_display_shown_on_flush` |
| U21 | `timing_function_identity` |
| U22 | `control_points_named`, `control_points_outside_unit` |
| U23 | `name_strings_and_equality`, `name_unknown_raw_value` |

Holdout probes under `conformance/holdout/QuartzCore/CATransaction/` cover some of these behaviors with other
inputs.
