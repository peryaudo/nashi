<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Progress

This memo covers the class `Progress`, its string types `ProgressKind`, `ProgressUserInfoKey` and
`Progress.FileOperationKind`, and the protocol `ProgressReporting`: unit counts and the fraction,
the tree of parents and children, the current progress of a thread, cancelling, pausing and
resuming, the user info dictionary, the localized descriptions, and key-value observing.

Everything under "Documented behavior" is my own summary of the cited source. Nothing is quoted.
"Unspecified: confirm with a probe" marks what the sources leave open; each such item names the
inputs that tell the possible answers apart (R59). When the oracle disagrees with a documented
statement, the oracle decides (PROMPT.md §3). The oracle observations below resolve the tested cases.

## Sources

Fetched 2026-12-18, one documentation page at a time, more than one second apart, as the page data
the site renders (`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the
page `https://developer.apple.com/documentation/<path>`). `api-docs/Foundation.json` gives each
symbol's exact URL under `url`.

| Tag | Source |
|---|---|
| [P] | https://developer.apple.com/documentation/foundation/progress (overview, topic lists, conformances) |
| [P.x] | the page of the member `x` under the same path, for example https://developer.apple.com/documentation/foundation/progress/fractioncompleted |
| [PR] | https://developer.apple.com/documentation/foundation/progressreporting and its page `progress` |
| [K] | https://developer.apple.com/documentation/foundation/progresskind and its member pages |
| [U] | https://developer.apple.com/documentation/foundation/progressuserinfokey and its member pages |
| [F] | https://developer.apple.com/documentation/foundation/progress/fileoperationkind-swift.struct and its member pages |
| [RN] | the section on `NSProgress` of the archived Foundation release notes of OS X 10.9: https://developer.apple.com/library/archive/releasenotes/Foundation/RN-Foundation-older-but-post-10.8/index.html |
| [Ov] | Apple's Swift overlay of Foundation as last published: https://github.com/swiftlang/swift/blob/swift-5.2-RELEASE/stdlib/public/Darwin/Foundation/Progress.swift |
| [CL] | swift-corelibs-foundation, tag `swift-6.4.3-RELEASE`: `Sources/Foundation/Progress.swift` and `Sources/Foundation/ProgressFraction.swift` (https://github.com/swiftlang/swift-corelibs-foundation) |
| [CLT] | the same repository, tag `swift-6.2-RELEASE`: `Tests/Foundation/TestProgress.swift` |

[CL] is Apple's code for Linux, not the code of iOS. It is cited as the likely answer to points
the pages leave open, and each such point is also listed as Unspecified. It has no key-value
observing and answers an empty string for both descriptions, so it says nothing about either.

## Scope

### The declarations

96 entries of `api-docs/Foundation.json` have `"area": "Foundation/Progress"`. `Progress` and
`ProgressReporting` moved here from `Foundation/TypeIndex` (their compile probes stay the
TypeIndex ones); the others are new.

- 8 entries have no iOS version on their page (macOS only), so they are recorded with a null
  `iOS`, are not declared and need no probe: `publish()`, `unpublish()`,
  `addSubscriber(forFileURL:withPublishingHandler:)`, `removeSubscriber(_:)`, `isOld`,
  `ProgressUserInfoKey.fileAnimationImageKey`, `fileAnimationImageOriginalRectKey` and
  `fileIconKey`. The two aliases `PublishingHandler` and `UnpublishingHandler` do name iOS and are
  declared.
- `Progress.init()` has no page of its own: it is `NSObject`'s initializer, inherited. It is an
  entry because a Swift class with a designated initializer of its own must restate it.
- `rawValue` of the three string types is on no page under them; the entries record the
  requirement of `RawRepresentable` with the type that `init(rawValue: String)` gives.

### What Nashi declares

- `Sources/Foundation/Progress/Progress.swift`: the class (Objective-C name `NSProgress`), the
  protocol (`NSProgressReporting`), and the constants. The class was declared without members in
  `Sources/Foundation/ItemProvider/`, which `NSItemProvider` uses; the declaration moved here.
- `Sources/Foundation/Progress/include/Foundation/NSProgress.h`: the string types as
  `swift_newtype(struct)` of `NSString *`, which gives `init(_:)`, `init(rawValue:)`, `rawValue`
  and the conformances. `Progress.FileOperationKind` is an alias in the class of a private
  spelling, as `Operation.QueuePriority` is (`docs/spec/Foundation/Threading.md`).
- Selectors, from the Objective-C side of the pages: `initWithParent:userInfo:`,
  `discreteProgressWithTotalUnitCount:`, `currentProgress`, `becomeCurrentWithPendingUnitCount:`,
  `resignCurrent`, `addChild:withPendingUnitCount:`, `setUserInfoObject:forKey:`, `cancel`,
  `pause`, `resume`. The initializers `init(totalUnitCount:)` and
  `init(totalUnitCount:parent:pendingUnitCount:)` are class methods there
  (`progressWithTotalUnitCount:`, `progressWithTotalUnitCount:parent:pendingUnitCount:`), which a
  Swift initializer cannot carry.
- The Boolean properties have Objective-C property names without `is`: `cancellable`, `pausable`,
  `cancelled`, `paused`, `indeterminate`, `finished`, with getters `isCancellable` and so on.
  Those names are the keys of key-value observing and of Swift key paths.
- `estimatedTimeRemaining`, `throughput`, `fileTotalCount` and `fileCompletedCount` are optional
  numbers in Swift and nullable `NSNumber` properties in Objective-C ([P.x], both languages).
  [Ov] implements the Swift form over the Objective-C one, so the Swift members have no selector.
  The Objective-C properties are not declared as separate public members: in Swift they have no
  page. Whether key-value coding reaches them is Q27.
- The constants are read-only static stored properties matching their pages.

### Not in this area

- `addChild(_:withPendingUnitCount:)` with a `ProgressReporter` and `subprogress(assigningCount:)`
  ([P]) are iOS 27.0 members that name `ProgressReporter` and `Subprogress`, which no area
  declares and the oracle's SDK does not have. They belong to the item that brings
  `ProgressManager`; recorded in `docs/known-gaps.md`.
- `OperationQueue.progress`, `URLSessionTask.progress` and the conformances to
  `ProgressReporting` that [PR] lists (`OperationQueue`, the `URLSession` tasks,
  `NSBundleResourceRequest`): members of other classes. The queue and task ones are
  `docs/spec/Foundation/TaskProgress.md`; the rest are recorded in `docs/known-gaps.md`.
- Progress that other Foundation APIs report when there is a current progress (for example
  reading a file into `Data`, which [RN] mentions for `NSData`).

## Documented behavior

### Creating

- D1. `init(parent:userInfo:)` is the designated initializer. Its parent must be either the
  current progress or `nil`; the user info defaults to `nil` [P.init(parent:userInfo:)].
- D2. `init(totalUnitCount:)` makes a progress with that total; when the thread has a current
  progress, the new one becomes its child [P.init(totalUnitCount:)] [RN] [CL].
- D3. `discreteProgress(totalUnitCount:)` makes a progress with no parent whatever the current
  progress is; the caller may add it to a tree later with `addChild` [P.discreteProgress].
- D4. `init(totalUnitCount:parent:pendingUnitCount:)` makes a progress with that total and adds it
  to the given parent for that share of the parent's units
  [P.init(totalUnitCount:parent:pendingUnitCount:)]. The parent need not be current [CL].
- D5. A progress may be created on one thread and updated on another [P.init(totalUnitCount:)].

### Counts and the fraction

- D6. `totalUnitCount` and `completedUnitCount` are settable 64-bit counts. Their unit is the
  caller's, except for the kind `.file`, where it is bytes [P.totalUnitCount]. `completedUnitCount`
  starts at 0 [P].
- D7. `isIndeterminate` is true when either count is negative or both are zero; then
  `fractionCompleted` is 0.0 and `isFinished` is false [P.isIndeterminate]. The page of
  `fractionCompleted` says of two zero counts that `isIndeterminate` is false, against the worked
  example on the page of `isIndeterminate`; [CLT] agrees with the example. Q1 settles it.
- D8. Without children, `fractionCompleted` is in general completed divided by total
  [P.fractionCompleted]. With children it adds the partial work of unfinished children to the
  receiver's own completed units [P.fractionCompleted].
- D9. `isFinished` is true once the completed count is at least the total [P.isFinished], subject
  to D7. [CL] gives, for a completed count above 0 and a total of 0, finished, determinate, and a
  fraction of 1.0.

### The tree

- D10. A progress has at most one parent and any number of children [RN]. A child is given a
  portion of its parent's units, the pending unit count [P].
- D11. The parent's `completedUnitCount` grows by the whole portion when the child finishes, and
  not before; the parent's `fractionCompleted` follows the child continuously [P]. The effective
  addition of an unfinished child is its own fraction times portion over the parent's total [CLT].
- D12. `addChild(_:withPendingUnitCount:)` adds a child explicitly [P.addChild]. In [CLT] a child
  that has begun or finished before it is added counts at once.
- D13. `becomeCurrent(withPendingUnitCount:)` makes the receiver the current progress of the
  calling thread with a portion for the child made next; `resignCurrent()` restores what was
  current before, so the calls nest [P.becomeCurrent] [P.resignCurrent]. `current()` answers the
  calling thread's current progress or `nil` [P.current].
- D14. When no child was made between the two calls, `resignCurrent()` adds the pending units to
  the receiver's `completedUnitCount` [P] [RN].
- D15. [P] and [RN] say that several children made in one period share the pending units equally.
  [CLT] says this held before iOS 9 only, and that since then the first child gets all of them and
  the others are not attached. Q5 settles it.
- D16. `performAsCurrent(withPendingUnitCount:using:)` is the pair of calls around a closure whose
  result it returns [P.performAsCurrent]; [Ov] resigns in a `defer`, so also when the closure
  throws, and rethrows the error.

### Cancelling, pausing, resuming

- D17. `cancel()` invokes `cancellationHandler` if there is one, makes `isCancelled` true from then
  on, and cancels the children [P.cancel]. `pause()` does the same with `pausingHandler` and
  `isPaused` [P.pause]; `resume()` invokes `resumingHandler`, makes `isPaused` false, and resumes
  the children [P.resume]. The page of `resumingHandler` says that the handler of a child runs when
  the containing progress is paused, which I read as a slip for resumed (Q15).
- D18. A child of a cancelled or paused progress reports itself cancelled or paused
  [P.isCancelled] [P.isPaused].
- D19. The handlers may be invoked on any queue [P.cancellationHandler]. In [CL] they run
  asynchronously on a global queue, and a cancellation or pausing handler that is set on a progress
  already cancelled or paused runs at once in the same way.
- D20. `isCancellable` is true by default and `isPausable` is false by default
  [P.isCancellable] [P.isPausable]; [CL] starts both at false, against the pages. Both are
  settable at any time and only informative: `Progress` itself does nothing with them.

### User info

- D21. `userInfo` is a read-only dictionary that starts as the one given to the initializer and
  changes through `setUserInfoObject(_:forKey:)`, where `nil` removes the entry
  [P.userInfo] [P.setUserInfoObject]. It may hold any keys of the program's own [RN].
- D22. `fileOperationKind`, `fileURL`, `fileTotalCount`, `fileCompletedCount`,
  `estimatedTimeRemaining` (seconds) and `throughput` (bytes per second) set a value in the user
  info dictionary [the pages of the six properties], the one of the key of the same name [U].
- D23. Values of the constants in [CL]: each is its Objective-C name, for example
  `NSProgressKindFile`, `NSProgressEstimatedTimeRemainingKey`,
  `NSProgressFileOperationKindDownloading`. [CL] has no `uploading`; the Objective-C side of its
  page names it `NSProgressFileOperationKindUploading` [F].

### The localized descriptions

- D24. `localizedDescription` and `localizedAdditionalDescription` answer the value the program
  set, or else text computed from `kind`, the counts and the user info; when nothing can be
  computed they answer an empty string. The second is the more specific one
  [P.localizedDescription] [P.localizedAdditionalDescription]. Their Objective-C property is
  `null_resettable`: the getter is never nil, and setting `nil` brings the default back.
- D25. Parts the default text is made of, by the examples of the two pages: a percentage of the
  work completed; for files, a verb for the operation with the number of files or the name of the
  file; a count out of a total; for files, byte sizes out of byte sizes, the time remaining, the
  throughput in bytes per second, or the last two alone. The exact text for any input is
  unspecified.
- D26. With the kind `.file` the counts are taken for bytes, and the file counts of the user info
  for the number of files [K]. The keys `estimatedTimeRemainingKey`, `throughputKey`,
  `fileCompletedCountKey` and `fileTotalCountKey` add to the additional description [U];
  `fileURLKey` adds to the localized description [U].

### Key-value observing

- D27. The properties of a progress can be observed [P]: the pages say so for the two
  descriptions, `isCancellable`, `isCancelled`, `isPausable`, `isPaused`, `isIndeterminate`,
  `isFinished` and `userInfo`, and [P] for the two counts and `fractionCompleted`. Notifications
  are sent on the thread that changes the property.
- D28. `setUserInfoObject(_:forKey:)` also notifies of properties whose value may depend on the
  user info, such as `localizedDescription` [P.setUserInfoObject].

### ProgressReporting

- D29. A class-bound protocol (over `NSObjectProtocol`) with one requirement, the read-only
  `progress`, which a conforming object sets once and then updates [PR].

## Unspecified: confirm with a probe

Counts and the fraction:

- Q1. `isIndeterminate`, `isFinished` and `fractionCompleted` (exact `Double`) for every pair of
  completed and total in {-1, 0, 1, 2} and both orders of setting them. Tells apart the two pages
  of D7 and, for a total of 0 with completed above 0, D9's reading of [CL] from the others.
- Q2. The exact fraction when completed exceeds the total (3 of 2): above 1.0 or held at 1.0; and
  for `Int64.max` of `Int64.max`, 1 of 3, and `Int64.max` - 1 of `Int64.max`.
- Q3. The exact `Double` of a parent's fraction for children whose share does not divide: totals
  3 and 7 with completed 1 and 2, and totals near `Int64.max`, where [CL] leaves exact fractions
  for a multiple of 1/131072. Tells rational arithmetic from the sum of `Double`s.
- Q4. The effect on the parent of changing a child's or its own `totalUnitCount` midway; of a child
  that becomes indeterminate (completed -1) and returns; of a finished child whose completed count
  is lowered again (does the parent's `completedUnitCount` fall back?); of a parent whose total is
  0 or -1 while a child advances; and of setting the parent's `completedUnitCount` by hand with a
  child attached.

The tree:

- Q5. Two children made in one period with 100 pending units of 100: finish the second alone, then
  the first, and read the parent's fraction and completed count after each. Equal shares give 0.5
  then 1.0; first-child-only gives 0.0 then 1.0 (D15).
- Q6. `current()` before any call, within nested `becomeCurrent` of two objects, after each
  `resignCurrent()`, and on a second thread while the first has a current progress.
- Q7. Whether `init()` attaches to the current progress or stands alone as with a `nil` parent, and
  which total it has (0 or 1); the same total for `init(parent: nil)`.
- Q8. `addChild` with a child already partly done, already finished, with 0 or a negative pending
  count, and portions that add up to more than the total.
- Q9. Whether a parent keeps an unfinished child alive, whether a finished child is released, and
  whether a released parent leaves the child usable: a `weak` reference read after the last strong
  one is dropped. When the child is released unfinished, whether the parent counts its portion.
- Q10. Preconditions, each in a probe of its own: `addChild` of a child that has a parent;
  `addChild` of the receiver itself or of an ancestor; `init(parent:)` with a progress that is not
  current; `resignCurrent()` of a progress that is not current, with and without another one
  current; `becomeCurrent` of the progress already current. [CL] ends the process for the first,
  third, fourth (none current) and fifth. Record only whether the process ended, beside a bounding
  probe of the valid form.
- Q11. `performAsCurrent` with a closure that makes no child, one that makes a child, and one that
  throws: the result, `current()` within and after, and the completed count after.
- Q12. Whether `current()`, `becomeCurrent`, `resignCurrent` and `init(parent:userInfo:)` may be
  named in an `async` function: [CL] marks them `noasync`, no page shows it. A compile probe of
  each in an `async` function.

Cancelling, pausing, resuming:

- Q13. The eventual delivery and invocation count of each handler after `cancel()`, `pause()` or
  `resume()`, and whether it runs on the calling thread. Wait with a bound, never by a
  fixed delay alone.
- Q14. Repeated calls: how often the handler runs for two `cancel()` calls, two `pause()` calls,
  `resume()` without a `pause()`, and `pause()` after `cancel()`; the flags after each.
- Q15. Children: the handlers that run on a parent's `cancel()`, `pause()` and `resume()`, each
  recorded by name; whether a grandchild follows; whether a child's `cancel()` leaves the parent
  alone; whether a child added to a cancelled or paused parent takes the state and runs its
  handler, implicitly and explicitly; whether a child cancelled on its own stays paused or
  cancelled after the parent's `resume()`; whether a finished child is still reached.
- Q16. Handlers set after the state: whether a cancellation or pausing handler set on a cancelled
  or paused progress runs, and whether a resuming handler set on one not paused does (D19). Whether
  reading the property back after `cancel()` gives a handler or `nil`.
- Q17. The defaults of `isCancellable` and `isPausable` (D20), and whether `cancel()` and `pause()`
  act when they are false.

User info:

- Q18. The raw values of all 12 constants available on iOS (D23), each recorded.
- Q19. For each of the six properties of D22: the entry its setter writes and its dynamic type,
  the property after `setUserInfoObject` for its key with a value of the right type, of a wrong
  type (a string), and `nil`, and the entry after the property is set to `nil`.
- Q20. Whether `kind` is kept in the user info (compare `userInfo.keys` before and after), and
  whether a custom `ProgressKind` is kept and what descriptions it gives.
- Q21. Whether a user info value that can be copied is copied (an `NSMutableString` changed after
  it was set), and whether the returned dictionary is a snapshot.

The localized descriptions. The text follows no rule a source gives, so the domain must be
recorded whole (R68) in the simulator's language, with the locale recorded beside it:

- Q22. Kind `nil`: both descriptions for counts 0 of 0, 0 of 10, 1 of 10, 3 of 10, 10 of 10, 1 of 1,
  -1 of 10, 5 of -1, 1 of 3, 2 of 3, 999 of 1000, 12 of 10, 1234567 of 12345678; the rounding of
  the percentage at 1 of 200, 1 of 1000 and 995 of 1000; and grouping separators.
- Q23. Kind `.file`: `localizedDescription` for each operation kind (none, the five, and a custom
  string) crossed with: no file entries; a `fileURL`; `fileTotalCount` 0, 1, 2 and 10; both a URL
  and a count; each at unfinished, finished, and indeterminate counts. Whether the file name shows
  its extension and is percent-decoded.
- Q24. `localizedAdditionalDescription`: kind `.file` and kind `nil`, each crossed with no entry,
  `throughput` alone, `estimatedTimeRemaining` alone, both, and file counts (total alone, completed
  alone, both) at determinate and indeterminate byte counts. Byte sizes at 0, 1, 999, 1000,
  123000, 789100000 and 103920000000 (against `docs/spec/Foundation/ByteCountFormatter.md`); times
  at 0, 0.4, 1, 59, 60, 61, 90, 3600, 7200, 86400, 100000 and -1 seconds; throughput at 0, 1, 2000
  and 3300000.
- Q25. Setting a description: that it stays when counts change; that `nil` brings the default
  back; that an empty string is kept; and that setting one leaves the other at its default.
- Q26. Whether the text follows the bundle's language or the current locale, and whether a child's
  entries reach the parent's text. Texts in languages other than the
  one recorded stay under "Not probed".

Key-value observing:

- Q27. For each key (`totalUnitCount`, `completedUnitCount`, `fractionCompleted`, `finished`,
  `indeterminate`, `cancelled`, `paused`, `cancellable`, `pausable`, `localizedDescription`,
  `localizedAdditionalDescription`, `userInfo`, `kind`, `fileURL`, `fileOperationKind`,
  `estimatedTimeRemaining`, `throughput`, `fileTotalCount`, `fileCompletedCount`): the value
  `value(forKey:)` gives and its type, and the number of notifications with their old and new
  values for each of these changes: the completed count, the total count, the same value set again,
  a user info entry, `kind`, `cancel()`, `pause()`, `resume()`. Whether the spelling `isFinished`
  observes too.
- Q28. The notifications an observer of the parent gets for `fractionCompleted`,
  `completedUnitCount` and `localizedDescription` while a child goes from 0 to 10 in steps of 5,
  and whether they arrive before the child's setter returns.
- Q29. The order in which one observer registered for several keys is called, with the values read
  from the object at each call, and `.prior` notifications.
- Q30. The thread of the notification when the property changes on a background thread (D27), for
  the object itself and for a parent observed from the main thread.
- Q31. `observe(_:options:changeHandler:)` with the key paths `\.fractionCompleted`,
  `\.isFinished`, `\.isCancelled` and `\.completedUnitCount`; and whether the Swift-only optional
  numbers (`\.throughput`) can be observed by key path. The last may end the process; if so record
  only that.

Declarations:

- Q32. Compile probes of every entry available on iOS; that `Progress` can be subclassed and its
  `cancel()` and `completedUnitCount` overridden; and that a class conforms to
  `ProgressReporting` with a stored `let progress`.
- Q33. The text of `description` of an unfinished progress, with its address masked: whether it
  names the fraction and the children.

## Oracle observations that exist already

Goldens of `Foundation/TypeIndex` record four facts about this class. They are stand-ins of that
area (`docs/spec/Foundation/TypeIndex.md`, "Not probed"), so this area probes the same points
again: a child with 4 of its parent's 10 units that finishes after the parent resigned leaves the
parent at a fraction of 0.4 (`compile_ProgressManager`); a total of -1 is indeterminate
(`compile_Subprogress`); the type prints as `NSProgress` (`compile_Progress_name`); and a finished
progress has a fraction of 1.0 (`compile_ProgressReporter_previous`).

## Not probed

- Texts of the descriptions in languages other than the simulator's. Inputs that would settle
  them: Q22 to Q24 with the app's language set to each one.
- Behavior of the macOS-only members.
- Count overflow when a finished child is attached to a parent with
  Int64.max completed units. Pending unit credit on resign wraps; child
  completion uses the same addition.
- The state and fraction of a self-child after advancing either object.
  The oracle ended the process without pinpointing which operation did so.
  The behavior of state propagation and description generation in a cyclic
  graph has no public golden.

## Probe coverage

The public set records count and fraction grids, changes to attached children and their
parents, nested current progress, initializer distinctions, child lifetime, cancellation
and pause state and handler delivery, the user info constants and property conversions,
description inputs, and key-value coding and observing. Compile probes link the iOS
declarations to the API index. The async and precondition probes ask the oracle for its
compiler or process result.

The holdout set samples the same count, tree, lifetime, state, handler, user-info,
description, reporting and parent-observation behaviors with different inputs. Its source
and detailed coverage are under the protected conformance/holdout/ tree.

Description probes record the locale and bundle's preferred localizations under the
oracle process's standing language and locale. These values are fixed by the process
configuration; the probes do not modify user defaults or the argument domain.

## First oracle observations

The compiler rejects direct calls to `current()`, `becomeCurrent(withPendingUnitCount:)`
and `resignCurrent()` in asynchronous functions. The declaration index records their
noasync availability. The repaired compile probes name these calls in a synchronous
helper invoked from an async function.

### Ended the process

The first oracle run reported uncaught exceptions or a runtime trap for these public
calls. The nearby valid forms and the states immediately before the failing calls
are exercised by the repaired probes.

- Calling `becomeCurrent(withPendingUnitCount: 1)` on a Progress with total 10 already
  current on the calling thread raised an invalid argument exception. A receiver
  must not already be current on that thread. The valid form resigns before becoming
  current again.
- `Progress(parent: p)`, where p has total 10 and is not current, raised an invalid
  argument exception. A nonnil designated-initializer parent must be current.
- Calling `q.addChild(c, withPendingUnitCount: 1)` when c already has a parent raised
  an invalid argument exception. A child must have no parent before attachment.
- Calling `p.resignCurrent()` on a Progress with total 10 when no progress is current,
  or when a different Progress is current, raised an invalid argument exception.
  The receiver must be the current progress of the calling thread.
- Reading `p.fileURL` after storing the string "wrong" at .fileURLKey on a Progress
  with total 10 raised an invalid argument exception during URL bridging. Use a URL
  value or remove the entry before reading the typed getter. The bounding probe
  records the dictionary entry before reading the typed getter with a valid URL.
- Registering a typed observer of `\.throughput` on a Progress with total 10 trapped
  because Foundation could not obtain a string key from the computed Swift key path.
  The nearby probe uses string-key observation of throughput; the other typed
  observation probes exercise key paths of Objective-C-visible properties.


## Oracle answers used in implementation

- Q1–Q2: `count_grid` and `large_ratios` establish D7, including two zero
  counts. A zero total with positive completed count has fraction 1 and is finished.
  A fraction above one is preserved. Finished compares integer counts, even when
  the fraction rounds to one.
- Q3–Q4: `tree_fraction`, `tree_large_ratio`, `child_total_change`,
  `parent_total_change`, `parent_manual_count`, `child_indeterminate_return`,
  `parent_zero_total`, `parent_negative_total`, and `finished_child_rewind`
  establish weighted partial contributions. Rewinding a finished child changes
  the parent fraction but leaves its credited completed count intact.
  The TypeIndex probes `compile_Progress_finishedChildCountIncreases` and
  `compile_Progress_finishedChildTotalDecreases` record a further credit when
  a finished child's fraction increases. `compile_Progress_grandchildFinishesTwice`
  records the credit propagating through both ancestors after a grandchild rewinds
  and finishes again. The parent contribution stays capped at one. The share
  remembered for a child past its total is not capped
  (`Foundation/TaskProgress/body_missing_declared_length`).
- Q5–Q8: `implicit_two_children` contradicts D15's equal-share description:
  the first child receives the portion and the second receives none.
  `current_nested` and `current_second_thread` establish a per-thread stack.
  `default_constructor` and `nil_parent_constructor` establish a zero initial
  total and no attachment. `designated_current_constructor` establishes attachment.
  `add_finished`, `add_partial`, `add_negative_pending`, `add_zero_pending`,
  `add_excess_pending` establish immediate partial or finished credit, negative
  pending credit only at finish, and portions exceeding the total. The TypeIndex
  public probe `compile_Progress_negativePendingWithChild` also observes a
  negative partial contribution when the parent has a positive completed
  count. The resulting displayed fraction is clamped to zero.
- Q9–Q12: `unfinished_child_lifetime`, `finished_child_lifetime`,
  `released_parent` establish strong ownership until finish and weak parent
  ownership. `bad_self_child` and `bad_ancestor_child` return without ending
  the process. They do not record the resulting tree. `perform_empty`, `perform_child` and
  `perform_throw` establish restoration on return or throw.
- Q13–Q17: the `handler_*_delivery`, `handler_*_repeat` and
  `handler_*_late` public goldens establish asynchronous delivery on a different
  thread, repeated delivery for each call, late cancel and pause delivery, and
  retained handlers. The immediate post-return observation of delivery is
  scheduling-dependent. `resume_unpaused` establishes delivery even without pause.
  `child_state_propagation`, `tree_handler_cancel`, `tree_handler_pause`,
  `tree_handler_resume`, `late_cancelled_child`, `late_paused_child` and
  `finished_child_state` establish propagation to unfinished descendants.
  `state_defaults` and `state_disabled` agree with D20.
- Q18–Q21: the `constant_*` goldens agree with D23. The `info_*` goldens
  establish dictionary storage, nil removal, numeric string conversion (a
  nonnumeric string gives zero), and raw string operation kinds. `kind_storage`
  establishes separate kind storage. `user_info_snapshot` establishes dictionary
  snapshots retaining the original value objects, including mutable strings.
- Q22–Q26: `plain_descriptions` establishes integer percent truncation,
  grouping, and empty text when indeterminate. The `file_description_*` grids
  establish the operation verbs, plural file count, and generic file wording
  when count is absent. The `extra_*_bytes`, `extra_*_rates`,
  `extra_*_times` and `extra_*_combinations` goldens establish byte formatting,
  count/rate/remaining-time precedence and the duration components for en_US_POSIX.
  The `override_localizedDescription` and
  `override_localizedAdditionalDescription` goldens establish nil reset and
  retained empty strings. `parent_description` establishes separate child text.
- Q27–Q31: the `kvc_*` and `kvo_*` goldens establish observable count,
  fraction, description, kind and state changes. The `kvo_multiple_keys` golden
  establishes prior order fraction, completed, finished, and reverse order after
  mutation. `parent_observe_*` and `background_*_observation` establish
  synchronous notifications on the changing thread, including for parents.
- Q32: the public compile probes compiled on the target in the first conformance
  run, including the string types, protocol, and subclass overrides.
- Q33: `description_masked` establishes a tree description with parent address,
  portion, fraction to four places, and counts on each line.


## Target checks

The second `make build` completed with zero errors and zero warnings.
`make conform FILTER=Foundation/Progress` judged 231/255 public probes passing
and 10/10 regression cases passing. The 24 differences are the reflected
private class names in the probes listed in `docs/known-gaps.md`; all their
other records matched. The separate `Foundation/NSItemProvider` target run
judged 234/236 public probes passing and 10/10 regression cases passing, with
its two previously recorded payload traps (`activity_protocol_round_trip`
and `attributed_protocol_round_trip`).

## Follow-up probe questions

- The KVC and user-info value probes check membership in publicly named Foundation
  types and retain the value records. The simulator produces private class-cluster
  representations, whose concrete names are outside this area's public contract.
- Handler delivery is tested with a bounded wait, a per-handler invocation log
  and a comparison of its delivery thread with the calling thread. The immediate
  post-call check varied between runs and is removed; the public documentation
  permits asynchronous delivery.
- Self and ancestor attachment returned on the first oracle run. Separate probes
  now ask for counts and fractions before attachment, immediately afterward,
  and following one increment of each object. The original return-only checks
  remain available if propagation through a cycle ends the process.
- The fraction precision probes record the hexadecimal Double bit pattern as
  a string, including intermediate weighted sums and ratios near Int64.max.
  A separate replay of a finished child tests completion, half completion and
  completion again.
- Nonfinite remaining time is tested for each of NaN, positive infinity and
  negative infinity. The getter has separate probes so its observations survive
  if formatting the value ends the process. Integer user-info conversion is
  queried above Int.max and below Int.min, and a completed Int64.max progress
  receives an additional pending unit. The follow-up oracle answers these cases below.
- Each file user-info key has its own description-observation probe. Prior and
  subsequent notifications from the two descriptions have separate logs with
  old/new values and values read from the object, on both insertion and removal.
- Holdout coverage includes alternate inputs for exact ratio precision,
  completion replay, integer conversion and description notifications.

### Follow-up oracle: ended the process

- For a Progress with total 100, completed 40 and kind .file, setting
  estimatedTimeRemaining to NaN, positive infinity or negative infinity
  succeeds, and the separate getter probes report the nonfinite values.
  Reading localizedAdditionalDescription in each of these three states
  ends the process with an internal inconsistency exception. The time
  interval used to generate that description must be finite. The repaired
  probes read the nonfinite getter, then remove the value or replace it
  with a finite negative or positive value before reading the description.
- The self-child propagation probe ended the process with no exception
  detail. Its receiver was a Progress with total 10, completed 0, and
  an existing child with total 10 and pending 2. It added itself with
  pending 1, read counts and fractions and attempted to advance the
  existing child to 1 and itself to 2. The oracle did not identify which
  of these operations ended the process, so no more specific precondition
  is established. The return-only probe succeeded previously. The repaired
  probe reads counts and totals immediately after attachment, before any
  post-attachment fraction read or increment. A separate probe attaches a
  distinct child with pending 1 and records the full sequence.


### Follow-up oracle answers

- All repaired public type-membership and handler-delivery probes passed on the
  target in the first follow-up run. The class-cluster identity checks and
  scheduling-dependent immediate delivery checks have been superseded.
- Q3: `plain_ratio_bit_patterns` records ordinary Double division for
  bare counts. `weighted_ratio_bit_patterns` records the rounded results
  of reduced rational sums (4/33, 58/231 and 86/231). In
  `large_weighted_ratio_bit_patterns` the four recorded fractions equal the
  sums of individually truncated weighted contributions on a grid of
  2^-32. The subsequent `weighted_ratio_transition_bits` probe records
  0.25 for both tested parent totals, including the reduced denominator
  above Int64.max. `weighted_ratio_denominator_product_bits` records an
  exact first contribution and a combined value of 2147483647 / 4294967296
  after the reduced denominator exceeds UInt64.max. These observations
  support an unsigned 64-bit range for the reduced ratio, with truncation
  of the aggregate as well as individual weighted contributions when the
  representation is exceeded. The implementation uses that range.
- Q4: `finished_child_rewind_refinish` records completed count 4 and
  fraction 0.4 at the first finish, count 4 and fraction 0.2 on rewind,
  then count 8 and fraction 0.4 on re-finishing. Completion credits each
  transition to finished.
- Q10: `ancestor_child_counts` records feedback through the cycle: after
  advancing the child its parent has fraction 0.020408 and the child has
  fraction 0.102041; advancing the parent next gives 0.224490 and 0.122449.
  `distinct_child_counts` gives 0.02 and 0.1, then 0.22 and 0.1, for an
  acyclic counterpart. `self_child_counts` establishes that attachment
  returns with both counts zero and both totals unchanged.
- Q19: `range_fileCompletedCount_unsigned`, `range_fileTotalCount_unsigned`
  and `range_throughput_unsigned` retain the UInt64.max dictionary number
  and return -1 from the typed property. Their decimal-negative counterparts
  retain -9223372036854775809 and return Int64.max. The three
  `remaining_value_*` probes preserve the nonfinite values; the formatting
  precondition is recorded above. `pending_count_overflow` wraps the count
  from Int64.max to Int64.min and changes the fraction from one to zero.
- Q27: `description_notifications_operation`, `description_notifications_total`
  and `description_notifications_completed` report both descriptions on
  insertion and removal, including unchanged text. `description_notifications_url`
  reports only the main description. `description_notifications_rate` and
  `description_notifications_time` report only the additional description.
  Both prior and subsequent notifications record the old and new values.


### Follow-up target checks

The follow-up build completed with zero errors and zero warnings.
The judge for `make conform FILTER=Foundation/Progress` reported 278/281
public probes passing and 10/10 regression cases passing. All three failures
are build errors in the decimal-negative range probes: their setup calls
`NSDecimalNumber.init(string:locale:)`, which has no target declaration or
API index entry. The declared `NSDecimalNumber.init(mantissa:exponent:isNegative:)`
can construct the same decimal without that initializer. The probe author
needs to confirm this setup on the oracle.
 The follow-up NSItemProvider judge again reported 234/236 public probes
passing, with only the two documented payload traps and all 10 regression
cases passing.

Two additional public precision probes distinguish the transition from exact
rational arithmetic to the fixed-point representation observed in the earlier
oracle run. The first compares parent totals Int64.max / 2 and Int64.max / 2 + 2
with pending 2305843009213693951 and a half-completed child. The second combines
1518500250 of 3037000501 and 1518500251 of 3037000503, each assigned one unit of
a two-unit parent. The intermediate and combined fraction bit patterns are
recorded as hexadecimal strings.


### Rational transition oracle answers

The corrected `range_fileCompletedCount_decimal_negative`,
`range_fileTotalCount_decimal_negative` and
`range_throughput_decimal_negative` goldens retain the value -9223372036854775809
and record Int64.max from the typed property, as before. The target's baseline
run passed all three with the mantissa initializer.

The transition probe records hexadecimal bit pattern 3fd0000000000000 for
both ratios. The denominator-product probe records 3fcfffffffd2bec3 for the
first contribution and 3fdfffffffc00000 for the combined fraction, the latter
on the fixed-point grid. The pre-change target judge passed 281/283 public
probes, with the two new precision probes failing and all 10 regression cases
passing.


The final transition build completed with zero errors and zero warnings.
`make conform FILTER=Foundation/Progress` reported 283/283 public probes
passing and 10/10 regression cases passing. No public Progress probe remains
failing.

### Additional description and attachment inputs

The Q22 and Q24 description probes include percentages 29, 57 and 58 out of
100, throughput 0, 1, 2000, 3300000 and negative rates with indeterminate file
counts, and file counts covering zero, singular, four-digit and larger numbers.
The primary file description is also queried for large and negative file totals
with the documented operation kinds. The remaining-time probes include -61
and -3661 seconds for both kinds and count states, and a finite Double above
Int64.max. These inputs distinguish binary floating-point percentage truncation,
grouping, singular forms, negative time components and numeric range behavior.
The locale and bundle language are recorded under the standing process state.

For Q15, explicit attachment to an already cancelled or paused progress is
tested with both handlers installed on the standalone child. The probes record
the child's flags and whether each handler delivers within a bounded wait.


### Additional description and attachment oracle answers

- `percentage_decimal_boundaries` records the binary fraction and the
  truncated percentages 28, 56 and 57 for counts 29, 57 and 58 out of 100.
- `extra_file_indeterminate_rates` records the byte-count formatter's
  nonnumeric zero wording ("Zero KB/s"), ordinary byte-rate units for
  positive rates, and unsigned decimal text without a byte unit for the
  two negative rates (-1 and -2000).
- `extra_negative_time_components` records a minus sign on the first
  nonzero duration component only. `extra_time_above_int64` records
  "About 0 minutes remaining" for the finite interval immediately above
  the signed count range.
- `file_count_description_boundaries` records the singular label when
  the file total is one, and ordinary ungrouped decimal counts.
  `file_total_description_boundaries` records -1 with the singular file
  label and ungrouped positive totals, for every listed operation.
- `attach_child_to_cancelled_parent` and
  `attach_child_to_paused_parent` record the inherited flag and delivery
  of the corresponding installed handler on explicit attachment.

### Reentrant notification implementation

The review requires count and parent-link accounting to be consistent during
reentrant observation. Counts and the gross contribution reserved for the
parent are committed under the tree lock. Each transition captures an
immutable parent delta and its completion credit. The delta is applied
exactly once after the child's subsequent notifications, as the follow-up
oracle observations below require. Thus a nested setter uses the previously
reserved gross contribution even if the parent has yet to receive it.
A count assignment changes only its selected field, with the other counts
and link state read again after prior notifications. Every willChangeValue
and didChangeValue callback runs without the tree lock.
The ProgressTests regression program exercises state consistency for prior
and subsequent reentrancy and bounded cross-thread reads from callbacks.


### Review target checks

The review build completed with zero errors and zero warnings.
The judge for `make conform FILTER=Foundation/Progress` reported 291/291
public probes passing and 10/10 regression cases passing. The focused
`swift test --filter ProgressTests` run executed
`testReentrantObservationAndUnlockedCallbacks` and passed. Its target
program made seven checks, including the two reentrant completion cases,
the prior count mutation, the prior rewind, and cross-thread reads during
count, attachment, state and user-info callbacks.
The review NSItemProvider run again reported 234/236 public probes passing,
with the two previously documented payload traps
(`activity_protocol_round_trip` and `attributed_protocol_round_trip`) and
all 10 regression cases passing.

### Reentrant observation

Q28 and Q29 now also have two public reentrancy probes. A single observer is
registered for totalUnitCount, completedUnitCount and fractionCompleted on
both a parent of total 10 and its child of total 10 assigned 4 pending units.
In each probe the outer setter advances the child to 5. In one probe the
child's subsequent completed-count notification advances it to 10. In the
other, its prior completed-count notification changes the child's total to 20.
Each performs the nested mutation only once. The ordered log records the
receiver, key, prior flag, old and new values, both objects' total and completed
counts and fractions, and the entry and return of both setters. The single
observer makes the notification sequence independent of delivery order among
different observers.


### Reentrant observation oracle answers

- `kvo_reentrant_prior_total` records the child's fraction and completed
  prior notifications, then the nested total setter's prior and subsequent
  notifications, then the outer child's completed and fraction subsequent
  notifications. The parent fraction remains zero through the child
  notifications. The parent fraction prior and subsequent notifications
  follow, leaving the child at 5 of 20 and the parent fraction at 0.1.
- `kvo_reentrant_subsequent_completed` records the outer child's completed
  subsequent notification at 5 of 10, with its parent still at zero. The
  nested setter advances the child to 10, delivers the child's notifications,
  and then delivers the parent's fraction and completed prior and subsequent
  notifications. At nested setter return the parent count is 4 and its
  fraction is 0.2. The outer child's fraction subsequent notification then
  records 1.0, followed by a parent fraction transition from 0.2 to 0.4.
  The parent's completed count remains 4.

The nested setter's delta is therefore independent of the preceding
setter's as-yet-unapplied delta. The implementation reserves these deltas
before subsequent callbacks and applies them after the callbacks, retaining
the lock-free observation and reentrant count planning from the review.
The focused regression test now also asserts the two intermediate parent
states from the oracle.

The reentrant-observation rebuild completed with zero errors and zero
warnings. The public Progress judge reported 293/293 passing, with
10/10 regression cases passing. The focused `ProgressTests` run also
passed `testReentrantObservationAndUnlockedCallbacks`, including its
intermediate parent-state assertions and all seven target checks.

### Direct setters, repeated transitions and subclass observation

Q27 has separate public probes for observing each of the following keys while
the corresponding property is set to a new value, then the same value, then
nil when the setter accepts it: cancellable, pausable, localizedDescription,
localizedAdditionalDescription, fileURL, fileOperationKind, estimatedTimeRemaining,
fileTotalCount, fileCompletedCount and throughput. Each stage records the property's
value and its own prior and subsequent notifications with old and new values.
Separate probes observe cancelled and paused during repeated cancel and pause
calls, paused during resume without a preceding pause and a normal pause/resume
pair, and kind during repeated assignments of the same nonnil and nil value.

Q34. Does Progress automatically notify observers for completedUnitCount,
fractionCompleted, cancellable, throughput and an unknown key? What notifications
does a subclass receive for an independently declared Objective-C dynamic
property and for an overridden completedUnitCount setter that calls super?
Separate public probes ask for the class-method answers and for the prior and
subsequent notification logs when each subclass property changes and is set
to the same value again.

### Direct setters, repeated transitions and subclass oracle answers

- `kvo_setter_cancellable` and `kvo_setter_pausable` record a prior and
  subsequent pair when the flag changes, and no pair when the same value
  is assigned. `kvo_repeated_kind` records a pair for nil to file and
  file to nil, with no notification for either repeated assignment.
- `kvo_repeated_cancelled`, `kvo_repeated_paused` and
  `kvo_repeated_resume_unpaused` record only actual flag transitions. This
  is separate from repeated handler delivery already established by the
  handler probes.
- `kvo_setter_localizedDescription` and
  `kvo_setter_localizedAdditionalDescription` record a pair on each
  explicit assignment, even when the override string is unchanged, and
  when nil resets the override to the computed description.
- `kvo_setter_fileURL`, `kvo_setter_fileOperationKind`,
  `kvo_setter_estimatedTimeRemaining`, `kvo_setter_fileTotalCount`,
  `kvo_setter_fileCompletedCount` and `kvo_setter_throughput` record the
  changed property values without notifications for the property itself.
  The dependent-description notifications are covered separately by the
  user-info observation probes.
- Q34: `kvo_automatic_notification_keys` records false for each queried key,
  including the unknown key. `kvo_subclass_dynamic_property` records false
  for the independently declared dynamic property and no automatic
  notifications for changes to it. `kvo_subclass_overridden_count` records
  false for automatic notification, the normal manual pair on the changed
  count when the override calls super, and no pair on a repeated assignment.

The repeated-kind oracle probe observes the kind key itself.
The follow-up three-property probe below also establishes suppression
of dependent-description notifications for unchanged assignments.

The final target run reported 310/310 public Progress probes passing and
10/10 regression cases passing. No public Progress probe remains failing.

The oracle golden for the repeated-kind probe reports prior and subsequent kind
notifications for the nil-to-file and file-to-nil transitions, and empty logs for
assigning either current value again. A separate probe now asks whether the two
localized descriptions notify during any of those four assignments. It uses
file operation and file count entries to distinguish the computed descriptions,
and records a separate notification log for each observed property and each
assignment, including its prior flag, old/new values and all three current
property values.

The oracle answer in `kvo_repeated_kind_descriptions` records one prior and
one subsequent notification for each of kind, localizedDescription and
localizedAdditionalDescription when changing from nil to .file or from
.file to nil. Both repeated assignments produce empty logs for all three
properties. The implementation's unchanged-kind guard agrees with this
observation and requires no further change.

The target judge reported 311/311 public Progress probes passing and
10/10 regression cases passing after these goldens were recorded.

### Repeated file user-info values

The suppression observed for repeated kind assignments leaves open whether
equal file user-info values suppress dependent-description notifications.
For each of fileOperationKind, fileURL, fileTotalCount, fileCompletedCount,
throughput and estimatedTimeRemaining, two additional public probes observe
both localized descriptions while setting a value twice and then removing it
twice. One uses the typed property setter and the other uses setUserInfoObject
for the corresponding key. Each stage records the property's value, both
descriptions and separate prior/subsequent logs with old and new values and
the descriptions read at delivery. Rate and remaining-time inputs use
indeterminate file counts to expose the corresponding text. File count
probes supply the complementary count. The question for each route and key
is whether an equal assignment or removal of an absent entry emits a
notification.

The twelve `description_repeated_typed_*` and
`description_repeated_user_info_*` goldens agree for the typed and
dictionary setters. All four assignments emit the same prior and
subsequent notification pairs for the affected descriptions, including
assignment of an equal value and removal of an entry already absent.
File operation, total count and completed count notify both descriptions;
file URL notifies the main description; rate and remaining time notify
the additional description. The unaffected description's log stays empty.
The dependent notification rule therefore differs from the changed-value
guard on kind, and the existing user-info setter already implements it.

The target judge reported 323/323 public Progress probes passing and
10/10 regression cases passing. No public Progress probe remains failing.

### Precision across completion of many children

Q3 also asks how a weighted sum behaves when the product of the
denominators exceeds the capacity of the rational representation.
Two public probes use a seven-unit parent with seven children, each
assigned one pending unit, of totals 1000003 through 1000015 in odd
increments. Each child is first advanced to its integer half-total;
then the children finish in forward order in one probe and reverse order
in the other. A third public probe extends the two-child denominator
product case with totals 3037000501 and 3037000503 through completion
of both children. Each step records the parent's fraction bit pattern,
completed count, finished flag and localized description, including the
initial state and each attachment. The recorded bit patterns distinguish the sum representations at
intermediate counts and establish whether the final fraction is exactly
1.0 in each order.

### Many-child oracle answers and remaining precision question

`weighted_many_children_finish_forward` and
`weighted_many_children_finish_reverse` record identical half-completion
fractions. The first three are reduced rational sums; the fourth is
truncated onto the 2^-32 grid, the fifth uses the grid value plus the
next exact contribution, the sixth is on the grid again, and the seventh
is again an exact rational sum. Thus a conversion to the grid does not
make the accumulator permanently inexact.

`weighted_two_children_finish` records 2147483647 / 4294967296 at both
half-completions, 3221225471 / 4294967296 after the first finish, and
exactly 1.0 after the second. The implementation now bounds partial
accumulation in the normalized parent-fraction domain on each update,
uses the signed count range for negative deltas, and allows a return to
exact rational addition after a grid conversion. A wide intermediate
overflow is converted to a grid ratio whenever that ratio is
representable, rather than retaining a binary64 sum indefinitely.
The signed cutoff is an implementation choice consistent with the
two-child completion observations.

The seven-child oracle results contradict the proposed invariant that
every finished parent reaches an exact fraction of one. Both orders
have completedUnitCount seven and isFinished true at the end, but the
forward order records fraction zero and "0% completed"; the reverse
order records bit pattern 3fefffffffc00001 and "99% completed". The
target's bounded rational accumulator agrees at every half-completion
and with all of the two-child probe. It still differs by one bit at
the first and third finishes in each seven-child order and gives
3fefffffffc00000 at the end of both orders. The oracle's exact
subtraction/rounding behavior has not yet been established.

To isolate the remaining rule, repeat both seven-child completion
orders, and after the first, third and final finishes temporarily set
the parent's completedUnitCount to zero, one, six and seven, recording
its fraction bit pattern, description and finished flag after each
assignment; then restore the actual completed count before continuing.
A separate run can rewind the last finished child to its half-total and
finish it again, recording the same parent state. These observations
would distinguish the retained partial value from conversion of that
value together with the parent's completed units.

The target judge reported 324/326 public Progress probes passing and
10/10 regression cases passing. Both seven-child probes are still
failing at the records described above; neither has an earlier passing
entry. The focused ProgressTests run passed all nine target checks,
including recovery of the exact seventh half-completion ratio and
the two-child overflow case finishing at exactly 1.0.

The parent-count override and last-child rewind probes now ask these follow-up
questions in both finish orders. For each of the first, third and final
finishes, an independently initialized tree reaches the checkpoint before any
parent-count overrides. Each replacement (0, 1, 6 or 7) is followed by a
record of the parent's fraction bits, actual count, finished and indeterminate
flags and descriptions; restoring the original count is also recorded before
the next replacement. Fresh trees keep changes at an earlier checkpoint from
altering the state at a later one. Separate runs record the parent and last
child at the final half-completion, finish, rewind to half and refinish.
The oracle answered the new probes as follows.

- `weighted_many_children_parent_override_forward` and
  `weighted_many_children_parent_override_reverse` have identical
  observations at the first and third finish checkpoints. With the
  parent's count set to zero, the first checkpoint records
  3fdb6db50f3fffff and the third records 3fd249235f400000. In each
  checkpoint the values for counts one, six and seven and the restored
  counts are recorded separately.
- At the final forward checkpoint the fraction remains zero through
  every direct completed-count override; the flags still follow the
  actual counts. `weighted_many_children_rewind_last_forward` also
  leaves the fraction zero after rewinding and re-finishing the last
  child, even though the parent count increases to eight.
- At the final reverse checkpoint `weighted_many_children_parent_override_reverse`
  records zero with completed count zero, 3fc2492491492492 with count
  one, 3feb6db6db2db6dc with count six, and 3fefffffffc00001 with count
  seven. `weighted_many_children_rewind_last_reverse` records
  3fedb6db471dd189 when the last child is rewound and
  3fefffffffc00001 after it finishes again.

These bit patterns support retaining a representable common denominator
rather than reducing every arithmetic result immediately before conversion
to Double. The implementation stores a partial fraction in the normalized
parent domain (or units when the parent total is nonpositive), retains
the denominator of each representable child share, and applies each
reserved update as removal of the previous share, addition of the
current share, then removal of the current share if it is credited as
completed units. When a representation boundary is exceeded, the
arithmetic first reduces the ratio and then uses the observed fixed-point
grid if reduction is insufficient. Completed-count assignments combine
the stored partial ratio with the new direct count. This interpretation
explains the reverse completion and the intermediate override bit
patterns in an arithmetic model.

The forward final completion produces a persistent zero fraction even
with nonzero completed counts and subsequent child mutations. The
oracle records the state but has not established the arithmetic condition
that makes this order invalid; it is not an ordinary negative partial
ratio like the reverse case.

The target judge now reports 327/330 public probes and 10/10 regression
cases passing. The remaining discrepancies are confined to
`weighted_many_children_finish_forward`,
`weighted_many_children_parent_override_forward`, and
`weighted_many_children_rewind_last_forward`. The reverse finish,
parent overrides and rewind/refinish all match. The forward intermediate
checkpoints match as well. The target records 3fefffffffc00001 at the
last forward finish, while the oracle records zero.

### Completion order and the smallest persistent-zero case

The completed-count overrides distinguish the persistent-zero forward
result from the reverse result, but the arithmetic condition separating
the two orders remains unspecified. Four additional public probes use
the original seven children initialized and advanced to half in insertion
order, then finish them in orders [0,1,2,3,4,6,5], [6,5,4,3,2,0,1],
[1,2,3,4,5,6,0] and [0,6,1,5,2,4,3] (indices are insertion order).
Eight more public probes use the first three, four, five or six of
those child totals with a parent total equal to the number of children,
in each case assigning one pending unit to each child and finishing
in forward or reverse order. All twelve record the parent fraction bit
pattern, completed count and finished and indeterminate flags at half
completion and after each finish. At the end they record those values
with the direct completed count set to zero and to the parent total,
after restoring the original count, and after rewinding and refinishing
the last child. They tell which finish orders produce persistent zero,
and the smallest tested child count for which it occurs; the answers are
in the next section.

### Completion-order boundaries

The subsequent `weighted_completion_*` probes record the final fraction
and count overrides for three through six children in forward and reverse
order, and four additional seven-child permutations. Three children in
both orders finish with fraction one. Four in forward order, five in
reverse order, six in either order, seven in alternating-ends order and
seven in reverse order with the final pair swapped enter the persistent
zero state. The other orders retain nonzero fractions at completion:

| Public probe | Final fraction bits |
| --- | --- |
| `weighted_completion_4_children_reverse` | 3fefffffffe00000 |
| `weighted_completion_5_children_forward` | 3fefffffffe00000 |
| `weighted_completion_first_child_last` | 3fefffffffc00001 |
| `weighted_completion_swap_final_pair` | 3fefffffffbfffff |

The target matches every intermediate record and all nonzero final
cases. The judge reports 333/342 public probes and 10/10 regression cases
passing; the nine failing probes are listed in `docs/known-gaps.md`.

[CL] at the cited tag uses a signed rational and first attempts
common-denominator arithmetic, then simplifies both operands and retries
when that denominator cannot be represented. Its floating fallback uses
2^-17 quantization and carries a persistent overflow marker. That differs
from the observed iOS 2^-32 precision and its return to exact rational
addition. [CL] also returns zero for a negative numerator or denominator,
and describes its remove/add/remove child accounting in `Progress.swift`.
The negative-partial fallback alone does not establish iOS's persistent
zero behavior: the boundary probes distinguish completion orders with
identical exact negative differences before the final grid conversion.
The signed/unsigned denominator range and signed Euclidean simplification
in [CL] do not alone account for that distinction either.

### Last-child transitions and recovery

To isolate removal of the former share from addition and transfer of the
full share, separate public probes use each of the completion
configurations with failing final records: four children forward, five
reverse, six forward and reverse, seven forward, alternating ends and
reverse with the final pair swapped. The original seven-child reverse
order serves as a nonzero comparison. For each configuration a fresh
tree finishes the preceding children, changes the last child from its
integer half-total to zero, then finishes it. Another fresh tree
changes the last child to total minus one before finishing it.
Each probe records the parent's exact fraction bit pattern, total and
completed counts and flags and the last child's completed count at
each step. After the intermediate and final transitions it also records
the effect of temporarily assigning the parent's completed count to zero
and to its total, restoring its original count.

Separate recovery probes for the original forward and reverse
seven-child trees record the parent after completion, changing its total
to eight and back to seven, adding a new child with pending count one,
and advancing the new child from zero to half and full. This tests
whether new work or a changed total can recover a persistent-zero state.

### Last-child transitions and recovery: oracle answers

The goldens of `weighted_last_child_zero_*` and
`weighted_last_child_almost_full_*` (sixteen probes, eight
configurations each) record:

- In the seven configurations that end in zero after a direct finish, the
  fraction is already zero after the last child's first change from its
  half-total, whether that change is to zero or to total minus one. It
  stays zero after the child finishes and through every assignment of the
  parent's completed count. Just before the change the fraction is the
  same nonzero value as in the completion probes.
- In the seven-child reverse configuration the same change gives
  3feb6db6db2db6dc (last child at zero) and 3fefffffb30dec36 (at total
  minus one). Both runs reach 3fefffffffc00001 when the child finishes.

Inference, not an observation: what the failing transitions share is the
removal of the child's former half share, so the zero state probably
begins there and not in adding the new share or in crediting the parent's
completed units. Nothing recorded tells which property of the stored sum
makes that removal fail in one finish order and succeed in another.

`weighted_completed_parent_recovery_forward` records zero at every step:
after the parent's total goes to eight and back to seven, after a new
child is added, and as that child reaches half and full. No tested change
leaves the zero state. `weighted_completed_parent_recovery_reverse`
records 3fefffffffc00001 at completion, 3febffffffc80000 with total
eight, 3fefffffffc00000 with total seven again (the last bit is not
restored) and after the new child is added, 3ff1249249049249 at its half
and 3ff2492492492492 when it is full.

The first target run of all 360 public probes passed 335. Besides the
24 persistent-zero discrepancies, `weighted_last_child_zero_7_reverse`
gave 3feb6db6db2db6db at the zero transition and 3fefffffffc00000
when temporarily assigning the parent's total count as completed.
Keeping only the parent's denominator for the zero contribution yielded
the same mismatches. Retaining the child's denominator in a determinate
zero ratio and adding the weighted zero contribution preserves the
common denominator in the same way as for a nonzero contribution.
This accounts for both one-bit differences. The target judge now reports
336/360 public probes passing and 10/10 regression cases passing,
including both last-child reverse transitions and reverse recovery.
All 24 remaining failures are the persistent-zero discrepancies listed
with their target bits in `docs/known-gaps.md`.

### State of the question

The condition that starts the persistent zero is unresolved. By ADR-0245
this area adds no further probe for it; the item
`Foundation/ProgressWeightedFraction` takes it alone.
`docs/known-gaps.md` names the probes, both values and the rules tried.
An implementation must not test for a finish order, a child count or
these totals to reproduce it.

### Weighted-fraction fix investigation

The public oracle comparisons in `weighted_completion_4_children_forward`,
`weighted_completion_4_children_reverse`, `weighted_many_children_finish_forward`
and `weighted_many_children_finish_reverse` distinguish a persistent zero
from a nonzero result for the same number of children. In an independent
integer calculation of the existing remove/add/remove model, the last
removal has these unreduced terms (these are model values):

| Case | Numerator | Denominator |
| --- | ---: | ---: |
| Four forward | -1266786133133 | 4295036015747318939648 |
| Four reverse | -1262481048829 | 4295001655802792509440 |
| Seven forward | -14093227298111 | 30065612891452646359040 |
| Seven reverse | -14049996195451 | 30065011590619547566080 |

All four denominators exceed the unsigned 64-bit range and have gcd one
with their numerators. The intermediate cross products also exceed the
signed 64-bit range. Treating such an overflow as invalid would invalidate
both traversals. Wrapping the common denominator to signed 64 bits yields
a negative denominator in all four cases, so the negative-denominator
zero behavior of [CL] would also invalidate both orders. Wrapping the
unreduced product of the two denominators before taking their common
divisor does distinguish the seven-child orders in sign, but gives
positive signed denominators for both four-child orders. It therefore
cannot explain the observations as a general rule either.

Independent truncation of the two operands to the 2^-32 grid just before
subtraction gives a difference of -2 grid units in all four cases.
Independent rounding to nearest gives -1 grid unit in both four-child
orders and -3 in both seven-child orders. Neither operation can explain
why only some of these differences become permanently invalid.

These arithmetic comparisons use the current implementation's retained
terms and the inputs of the four cited probes. The oracle observations
are the probes' public fractions; the oracle does not expose the terms
of its accumulator. [CL] supplies an example of overflow handling, but
neither it nor [P.fractionCompleted] establishes a rule that separates
the observed orders. The distinguishing arithmetic condition remains
unresolved, and an invalid-state marker based on these candidate rules
would regress passing reverse-order probes. The implementation retains
its existing arithmetic pending an established rule.

The fix item's `make conform FILTER=Foundation/Progress` reported
336/360 public probes passing (24 failures) and 10/10 regression cases
passing. The unresolved results remain listed in `docs/known-gaps.md`.

## A child past its total that changes again

Awaiting an oracle answer. A parent of 20 with 3 units of its own takes a child of 4 for 8 units;
the child's count is set to 10, past its total. `over_total_child_raised_total` then raises the
child's total to 20 and finishes it again; `over_total_child_rewound` then rewinds its count to 1
and sets it to 4. Both read the parent's completed count and fraction at each step. They tell apart
a share remembered as the portion (fraction at most 1 of it) from one remembered past the portion,
which would take back more than the parent was credited. No earlier probe of plain `Progress`
objects changes a child after it passed its total; the only observation of an uncapped share so far
is read through a task's progress (`Foundation/TaskProgress/body_missing_declared_length`), whose
internal structure is an assumption. Until the answer, an uncapped share for every tree is
unconfirmed.
