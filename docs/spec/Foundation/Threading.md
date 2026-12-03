<!-- SPDX-License-Identifier: Apache-2.0 -->
# Foundation/Threading

Spec memo for the protocol `NSLocking` and the three lock classes `NSLock`, `NSRecursiveLock`
and `NSCondition`; for the class `Thread` (the current and the main thread, threads of one's
own started from a block, a selector or a subclass, their state, name, dictionary, stack size,
priority and service level, cancellation, `exit()`, sleeping, the call stack) with the three
notification names its page lists; for the classes `Operation` and `BlockOperation` run by
hand; for the class `OperationQueue` (the main queue, queues of one's own, adding operations and
blocks, barriers, suspension, cancellation, waiting, concurrency, priority and dependency order,
the underlying dispatch queue); and for the two enumerations `QualityOfService` and
`Operation.QueuePriority` (PROMPT.md §7.6 step 2). Every statement under "Documented behavior"
is an own-words summary of the cited source; nothing is quoted. "Unspecified" marks what the
sources do not say; each such item states the inputs that make the open answers differ and the
value that tells them apart. No statement of this memo rests on an observation.

This is a baseline area (PROMPT_AMENDMENTS item 24, RULEBOOK R61): `Foundation` has no target in
`Package.swift` and the area is not listed in `conformance/TARGET_AREAS.txt` (item 31), so the
unit is this memo, the `api-docs` entries, the probes, and their goldens, and nothing under
`Sources/`. BACKLOG.md names the implementing line that follows it: `NSLock`, `Thread.current`
and `isMainThread`, and `OperationQueue` (`main`, a queue of one's own running a block,
`maxConcurrentOperationCount`, `waitUntilAllOperationsAreFinished()`) on the target, which
`Foundation/NotificationCenter` needs (ADR-0050).

The reference pages say what each lock method returns, that `NSLock` is not recursive and must
be unlocked by the thread that locked it, how a condition releases and retakes its lock around a
wait, that `start()` of a thread runs `main()` on a new thread, what `exit()` posts, the
defaults of most properties of `Operation` and `OperationQueue`, when `start()` of an operation
runs `main()` and when it raises, what cancellation does to readiness, in what order a queue
starts its operations, and that a queue runs its operations on other threads while the main
queue runs one at a time on the main thread. The archived threading and concurrency guides add
the default stack size of a secondary thread, how a recursive lock counts, and the situations in
which an operation raises. No source gives the default name of a lock, a thread or an
operation, the raw values of the two enumerations, the value of
`defaultMaxConcurrentOperationCount`, what a lock does with a limit that has already passed,
whether a thread that was cancelled before `start()` still runs, whether a thread that returns
normally posts the exit notification, or what `isFinished` reads right after `cancel()` of an
operation that is in no queue, on which two pages disagree.

## Sources

Fetched 2026-12-03, one page at a time, more than one second apart. The developer.apple.com
reference pages were read as the page data the documentation site renders
(`https://developer.apple.com/tutorials/data/documentation/<path>.json` for the page
`https://developer.apple.com/documentation/<path>`); the archived guides were read as the HTML
pages named. The exact URL of each symbol is in `api-docs/Foundation.json` under `url`.

| Tag | Source |
|---|---|
| [Lk] | https://developer.apple.com/documentation/foundation/nslocking and its three member pages `lock()`, `unlock()`, `withlock(_:)` |
| [NL] | https://developer.apple.com/documentation/foundation/nslock (overview, the warning on threads, the lists of members and conformances) and its three member pages `lock(before:)`, `try()`, `name` |
| [RL] | https://developer.apple.com/documentation/foundation/nsrecursivelock and its three member pages `lock(before:)`, `try()`, `name` |
| [Cd] | https://developer.apple.com/documentation/foundation/nscondition (overview: the six steps of use, spurious signals) and its five member pages `wait()`, `wait(until:)`, `signal()`, `broadcast()`, `name` |
| [CL] | https://developer.apple.com/documentation/foundation/nsconditionlock (read to decide the scope) |
| [Th] | https://developer.apple.com/documentation/foundation/thread (overview, subclassing notes, the lists of members and conformances) |
| [Thm] | the 27 member pages under [Th] that `api-docs` lists for `Thread`, among them `start()`, `main()`, `cancel()`, `exit()`, `current`, `main`, `ismainthread-swift.type.property`, `ismainthread-swift.property`, `ismultithreaded()`, `threaddictionary`, `stacksize`, `threadpriority`, `threadpriority()`, `setthreadpriority(_:)`, `sleep(fortimeinterval:)`, `sleep(until:)`, `callstacksymbols`, `callstackreturnaddresses`, `init(target:selector:object:)`; `init(block:)`, `detachnewthread(_:)` and `qualityofservice` hold a declaration and no text |
| [ThN] | the three pages `nsnotification/name-swift.struct/nsthreadwillexit`, `.../nswillbecomemultithreaded`, `.../nsdidbecomesinglethreaded` under https://developer.apple.com/documentation/foundation/ |
| [QoS] | https://developer.apple.com/documentation/foundation/qualityofservice and its six member pages (five cases, `init(rawvalue:)`) |
| [Op] | https://developer.apple.com/documentation/foundation/operation (overview: dependencies, KVO-compliant properties, multicore, synchronous and asynchronous operations, subclassing notes, object states, cancellation) |
| [Opm] | the 18 member pages under [Op] that `api-docs` lists for `Operation`, and `queuepriority-swift.enum` with its six member pages |
| [BO] | https://developer.apple.com/documentation/foundation/blockoperation and its three member pages `init(block:)`, `addexecutionblock(_:)`, `executionblocks` |
| [OQ] | https://developer.apple.com/documentation/foundation/operationqueue (overview: execution order, cancellation, KVO, thread safety; the lists of members and conformances) |
| [OQm] | the 16 member pages under [OQ] that `api-docs` lists for `OperationQueue`, and `progress` (read to decide the scope) |
| [G-TM] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Multithreading/CreatingThreads/CreatingThreads.html (archived "Threading Programming Guide", chapter "Thread Management") |
| [G-Sy] | https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Multithreading/ThreadSafety/ThreadSafety.html (the same guide, chapter "Synchronization") |
| [G-Op] | https://developer.apple.com/library/archive/documentation/General/Conceptual/ConcurrencyProgrammingGuide/OperationObjects/OperationObjects.html (archived "Concurrency Programming Guide", 2012, chapter "Operation Queues") |

The guides [G-*] were written for Objective-C and OS X; what they say is taken to hold on iOS
only where an Unspecified item repeats it for the oracle. Several pages of [Op] and [OQm] speak
of "macOS 10.6 and later" or "OS X v10.5"; the later behavior is taken as the current one and
repeated as an item where a value depends on it.

## Scope

### The declarations

174 entries of `api-docs/Foundation.json` carry `"area": "Foundation/Threading"`:

- `NSLocking`, kind `protocol` [Lk]; 3 members: `lock()`, `unlock()`, `withLock(_:)`.
- `NSLock` and `NSRecursiveLock`, kind `class` [NL], [RL]; 3 members each: `lock(before:)`,
  `try()`, `name`; and the 9 conformances each page lists: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSLocking`, `NSObjectProtocol`, `Sendable`, `SendableMetatype`.
- `NSCondition`, kind `class` [Cd]; 5 members: `wait()`, `wait(until:)`, `signal()`,
  `broadcast()`, `name`; and the same 9 conformances.
- `Thread`, kind `class` [Th]; 27 members: `init()`, `init(block:)`,
  `init(target:selector:object:)`, `detachNewThread(_:)`, `start()`, `main()`,
  `sleep(until:)`, `sleep(forTimeInterval:)`, `exit()`, `cancel()`, `isExecuting`,
  `isFinished`, `isCancelled`, the class property `isMainThread` and the instance property
  `isMainThread` (two entries of one name, told apart by declaration and `url`), `main` (the
  class property), `isMultiThreaded()`, `current`, `callStackReturnAddresses`,
  `callStackSymbols`, `threadDictionary`, `name`, `stackSize`, `qualityOfService`,
  `threadPriority()` (the class method), `threadPriority` (the instance property),
  `setThreadPriority(_:)`; and 6 conformances: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`.
- The three static properties `NSNotification.Name.NSThreadWillExit`,
  `NSNotification.Name.NSWillBecomeMultiThreaded` and
  `NSNotification.Name.NSDidBecomeSingleThreaded` [ThN].
- `QualityOfService`, kind `enum` [QoS]; the 5 cases `userInteractive`, `userInitiated`,
  `utility`, `background`, `default`; `init(rawValue:)`; the property `rawValue` recorded as
  the requirement of `RawRepresentable`; and 6 conformances: `BitwiseCopyable`, `Equatable`,
  `Hashable`, `RawRepresentable`, `Sendable`, `SendableMetatype`.
- `Operation`, kind `class` [Op]; 18 members: `start()`, `main()`, `completionBlock`,
  `cancel()`, `isCancelled`, `isExecuting`, `isFinished`, `isConcurrent`, `isAsynchronous`,
  `isReady`, `name`, `addDependency(_:)`, `removeDependency(_:)`, `dependencies`,
  `qualityOfService`, `threadPriority`, `queuePriority`, `waitUntilFinished()`; and 8
  conformances: `CVarArg`, `CustomDebugStringConvertible`, `CustomStringConvertible`,
  `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable`, `SendableMetatype`.
- `Operation.QueuePriority`, kind `enum` [Opm]; the 5 cases `veryLow`, `low`, `normal`,
  `high`, `veryHigh`; `init(rawValue:)`; `rawValue` as the requirement of `RawRepresentable`;
  and the same 6 conformances as `QualityOfService`.
- `BlockOperation`, kind `class` [BO]; 3 members: `init(block:)`, `addExecutionBlock(_:)`,
  `executionBlocks`; and the 8 conformances of `Operation`.
- `OperationQueue`, kind `class` [OQ]; 16 members: `main`, `current`, `addOperation(_:)` with
  an operation and `addOperation(_:)` with a block (two entries of one name),
  `addOperations(_:waitUntilFinished:)`, `addBarrierBlock(_:)`, `cancelAllOperations()`,
  `waitUntilAllOperationsAreFinished()`, `operations`, `operationCount`, `qualityOfService`,
  `maxConcurrentOperationCount`, `defaultMaxConcurrentOperationCount`, `isSuspended`, `name`,
  `underlyingQueue`; and 8 conformances: `CVarArg`, `CustomDebugStringConvertible`,
  `CustomStringConvertible`, `Equatable`, `Hashable`, `NSObjectProtocol`, `Sendable`,
  `SendableMetatype`.

### Decisions taken from the pages

- Every class of the area has `NSObject` as its superclass, except `BlockOperation`, whose
  superclass is `Operation` [Th], [NL], [RL], [Cd], [Op], [BO], [OQ]. No page of `NSLock`,
  `NSRecursiveLock`, `NSCondition`, `Operation`, `BlockOperation` or `OperationQueue` declares
  an initializer without arguments: they are created with the initializer inherited from
  `NSObject`, whose entry is `NSObject.init()` of `Foundation/Root` (K1). `Thread` has a page
  `init()` of its own, so it has an entry.
- Availability is as each page gives it. From iOS 2.0: the protocol, the three lock classes
  and their members, `Thread` and most of its members, `Operation` and most of its members,
  `Operation.QueuePriority`, `OperationQueue` and most of its members. Later: `withLock(_:)`
  (the page gives iOS 8.0, Mac Catalyst 8.0 and macOS 10.10, kept as given),
  `callStackSymbols`, `Thread.threadPriority`, `Operation.completionBlock`,
  `Operation.threadPriority`, `waitUntilFinished()`, `BlockOperation` and its members,
  `OperationQueue.main`, `current`, the block form of `addOperation(_:)`,
  `addOperations(_:waitUntilFinished:)`, `operationCount` and `name` from iOS 4.0;
  `isAsynchronous` from 7.0; `QualityOfService`, the three `qualityOfService` properties,
  `Operation.name` and `underlyingQueue` from 8.0; `init(block:)` and `detachNewThread(_:)`
  from 10.0; `addBarrierBlock(_:)` from 13.0.
- Deprecated: `Operation.threadPriority` (iOS 8.0); the three notification names (iOS 26.0);
  `OperationQueue.operations` and `operationCount` (iOS 27.3, later than the oracle's runtime,
  iOS 26.2, so not deprecated there). The entries carry `deprecatedAt` as the pages give it.
  `isConcurrent` is not marked deprecated, though its page points to `isAsynchronous`.
- The declarations are kept as the pages spell them: `try()` is declared with the keyword in
  backquotes (K2); the blocks of `Thread.init(block:)`, `detachNewThread(_:)`,
  `BlockOperation.init(block:)`, `addExecutionBlock(_:)`, both block-taking methods of the
  queue and `completionBlock` are `@Sendable`; `executionBlocks` is an array of `@Sendable
  @convention(block)` blocks (the oracle's build diagnostic of cycle 55 gave that element type); `underlyingQueue` is declared `unowned(unsafe) var underlyingQueue:
  dispatch_queue_t? { get set }`, the C name of the dispatch queue type (K3); `Thread.main`,
  `current`, `isMainThread` (the class property), `callStackReturnAddresses`,
  `callStackSymbols`, `OperationQueue.main`, `current` and
  `defaultMaxConcurrentOperationCount` are `class var` with a getter only; `sleep(until:)`,
  `sleep(forTimeInterval:)`, `exit()`, `isMultiThreaded()`, `threadPriority()`,
  `setThreadPriority(_:)` and `detachNewThread(_:)` are `class func`.
- The declaration of `rawValue` of the two enumerations is on no page. The entries record
  `var rawValue: Int { get }` with `requirementOf: RawRepresentable`, the raw type that
  `init?(rawValue: Int)` gives (K4).
- [Th] lists no conformance to `Sendable` for `Thread`, while the three lock classes,
  `Operation`, `BlockOperation` and `OperationQueue` are `Sendable`. A `Thread` cannot be
  captured by a `@Sendable` block in the Swift 6 language mode (see "Means of observation").
- [OQ] also lists `Copyable`, `Escapable`, `ProgressReporting` and `Scheduler`. The first two
  are not entries, as in the other areas of this module; the last two are outside the area
  (below).
- `NSOperationQueueDefaultMaxConcurrentOperationCount`, which the page of
  `maxConcurrentOperationCount` names, is the Objective-C name of the value; in Swift it is the
  class property `defaultMaxConcurrentOperationCount`.

### Not in this area

- `NSConditionLock` [CL], `detachNewThreadSelector(_:toTarget:with:)` and
  `NSAssertionHandlerKey`: not entries. The first is a lock class of its own, which BACKLOG.md
  does not name; the second is the selector form of `detachNewThread(_:)`; the third belongs
  to `NSAssertionHandler`.
- `OperationQueue.progress` and the conformance to `ProgressReporting` (the area of
  `Progress`), and the conformance to `Scheduler` with `schedule(after:tolerance:options:_:)`,
  `schedule(after:interval:tolerance:options:_:)`, `schedule(options:_:)`, `now`,
  `minimumTolerance`, `SchedulerTimeType` and `SchedulerOptions`
  (`Combine/FoundationIntegration`).
- Key-value observing of the properties of `Operation` and `OperationQueue` [Op], [OQ], and
  operations that override `start()` and report their state through KVO (the concurrent
  operations of [Op]): KVO is an area of its own. This area runs `Operation` and its subclasses
  that override only `main()`.
- `NSInvocationOperation` [Op] has no Swift declaration.
- `DispatchQueue` is a type of the Dispatch module; it is used here only as the value of
  `underlyingQueue` and as a tool (M group, Q group).
- `RunLoop` (`Foundation/RunLoop`) is used only to let the main queue run (group M).

## Documented behavior

### Locks

- D1. A lock object guards a section of code against being run by several threads at once
  [Lk]. `lock()` blocks the calling thread until it holds the lock; `unlock()` gives up a lock
  the thread holds [Lk].
- D2. `NSLock` is not recursive: a thread that calls `lock()` on an `NSLock` it already holds
  blocks for good [NL]. It must be unlocked by the thread that locked it; unlocking from
  another thread is undefined [NL]. Unlocking an `NSLock` that is not locked is a programmer
  error that the class reports with a message on the console [NL].
- D3. `try()` takes the lock if it can without waiting and says whether it did; it never
  blocks [NL], [RL], [G-Sy].
- D4. `lock(before:)` blocks until the lock is taken or the given date is reached and says
  whether the lock was taken in time [NL], [RL], [G-Sy].
- D5. `NSRecursiveLock` may be taken several times by the thread that holds it without
  blocking; other threads stay out while it holds it at least once [RL]. It counts the times it
  was taken, and only when every one has been matched by `unlock()` can another thread take it
  [G-Sy].
- D6. `name` of each lock class is a string the program may set to tell locks apart; Cocoa
  uses it in descriptions of errors about the lock [NL], [RL], [Cd]. No page gives its default.
- D7. `withLock(_:)` has a page with a declaration and no text [Lk]: it takes a body that may
  throw and returns what the body returns, rethrowing what it throws. That it holds the lock
  while the body runs and gives it up afterwards, also when the body throws, is not written
  (W1, W2).

### Conditions

- D8. `NSCondition` is a lock and a condition variable in one [Cd], [G-Sy]. The protocol of use
  [Cd]: lock it, test a predicate of the program, wait while the predicate is false and test
  it again after every return, do the task, change predicates or signal under the lock, unlock.
- D9. `wait()` and `wait(until:)` must be called with the condition locked [Cd]. While a thread
  waits, the condition gives up its lock; before the wait returns it takes it again, so to the
  waiter the lock seems never to have been released [Cd].
- D10. `wait()` returns when the condition is signaled; `wait(until:)` returns when it is
  signaled or the date is reached, and says which: `true` for a signal, `false` for the limit
  [Cd].
- D11. A wait may return without a signal (a spurious wakeup); that is why a predicate is
  tested [Cd], [G-Sy].
- D12. `signal()` wakes one waiting thread and may be called several times to wake several;
  `broadcast()` wakes all of them; with no thread waiting, neither does anything [Cd]. Both
  are meant to be called with the condition locked [Cd], [G-Sy].

### Threads

- D13. `Thread.current` gives the object of the thread that runs the call; `Thread.main` gives
  the object of the main thread [Thm]. The class property `isMainThread` says whether the
  calling thread is the main thread; the instance property says whether the receiver is the
  main thread [Thm].
- D14. `start()` creates a new thread and calls the receiver's `main()` on it; it returns
  without waiting, and `isExecuting` becomes `true` once the thread runs, which may be after
  `start()` returned [Thm]. The default `main()` calls the selector given to
  `init(target:selector:object:)` on its target [Thm]; for a thread made with `init(block:)`
  the pages say nothing, and the block is taken to be what `main()` runs (T3). A subclass may
  override `main()` as the body of its thread, without calling `super` [Th], [Thm]. Code should
  not call `main()` directly [Thm].
- D15. `init(target:selector:object:)` takes a selector of one argument and no result; the
  thread keeps the target and the argument while it runs and releases them when it exits;
  the argument may be `nil` [Thm].
- D16. `init()` is the designated initializer [Thm]. `init(block:)` and
  `detachNewThread(_:)` have declarations only [Thm]; [G-TM] says that detaching creates and
  starts a thread whose resources the system reclaims when it exits.
- D17. `isExecuting`, `isFinished` and `isCancelled` give the state of the receiver [Thm].
  `cancel()` only sets the state `isCancelled` reads; a thread that supports cancellation
  checks it and exits [Thm], [Th].
- D18. `exit()` ends the current thread. Before it does, it posts `NSThreadWillExit` to the
  default notification center with the exiting thread as the object; since delivery is
  synchronous, every observer has received it before the thread ends [Thm]. The notification
  has no user info and its observers run on the exiting thread [ThN]. The page advises against
  calling `exit()` [Thm].
- D19. `isMultiThreaded()` is `true` once a thread was ever detached with `start()` or the
  selector method, whether or not it still runs; threads made with other APIs may not count
  [Thm].
- D20. `threadDictionary` is a mutable dictionary of the thread's own in which the program may
  keep data under keys of its choosing; the thread object does not use it for itself, while
  Foundation may store entries of its own there [Thm], [G-TM].
- D21. `stackSize` is in bytes and a multiple of 4 KiB; it takes effect only if set before the
  thread starts; set later, the property reads the new value while the stack stays as it was
  [Thm]. [G-TM] gives 512 KiB as the stack of a secondary thread, 1 MiB for the main thread of
  iOS, and 16 KiB as the least that can be asked for.
- D22. Priorities are numbers from 0.0 to 1.0, 1.0 the highest, mapped onto the system's
  priorities; a typical value may be 0.5, but the kernel decides and no value is promised
  [Thm]. `threadPriority()` reads the priority of the current thread, `setThreadPriority(_:)`
  sets it and says whether it could [Thm], [G-TM].
- D23. `sleep(forTimeInterval:)` and `sleep(until:)` block the current thread for a time or
  until a date, and no run loop is run meanwhile [Thm].
- D24. `callStackSymbols` describes the calling thread's stack at the moment of the call, one
  string per frame in the format of `backtrace_symbols()`; `callStackReturnAddresses` gives
  the return addresses of the stack as numbers [Thm].
- D25. `NSWillBecomeMultiThreaded` is posted at most once, when the first thread is detached,
  on the thread that detaches it, before the new thread runs, with no object and no user info
  [ThN], [Thm]. `NSDidBecomeSingleThreaded` is described as not implemented [ThN].

### Service levels and queue priorities

- D26. `QualityOfService` orders work by importance; work at a higher level gets more of the
  system's resources when they are contended [QoS]. `default` means that no level was given and
  one is chosen, between `userInteractive` and `utility` when none can be found [QoS]. No page
  gives a raw value.
- D27. `Operation.QueuePriority` orders the operations of one queue that wait to be started
  [Opm]; the program should use the cases and not their values [Opm]. A priority that matches
  no case is moved toward `normal` until it meets a case, so a value below all cases becomes
  `veryLow` and one above all becomes `veryHigh` [Opm].

### Operations run by hand

- D28. An operation runs its task once [Op]. `Operation` itself does nothing in `main()`; a
  subclass overrides `main()` (without `super`) to give the task [Opm], [Op]. Operations are
  synchronous by default: `start()` called by hand runs the task on the calling thread and
  returns when it is done [Op].
- D29. `start()` checks before it runs `main()`: if the operation was cancelled or has already
  finished it returns without calling `main()`; if it is executing or not ready it raises
  `NSInvalidArgumentException` [Opm], [G-Op]. [G-Op] also lists starting a finished or
  cancelled operation again as a case that raises, which the page of `start()` gives only for
  OS X v10.5 (O7).
- D30. Defaults: `isCancelled`, `isAsynchronous` and `isConcurrent` are `false` [Opm];
  `queuePriority` is `normal` [Opm]; `qualityOfService` is `default` [Opm]. An operation
  without dependencies is ready [Op].
- D31. `addDependency(_:)` makes the receiver not ready until the operation given has finished;
  `dependencies` lists every operation added, finished or not, until `removeDependency(_:)`
  takes it out; both methods may change `isReady` and `dependencies` [Opm], [Op]. Adding one
  dependency twice is undefined, and circular dependencies are a programmer error [Opm]. A
  dependency added while the receiver executes has no effect [Opm].
- D32. Dependencies do not ask whether the operation depended on succeeded: a cancelled
  operation counts as finished [Op], [G-Op].
- D33. `cancel()` sets `isCancelled`; it does not stop code that runs; on a finished operation
  it does nothing [Opm]. A cancelled operation that waits for dependencies stops waiting for
  them and becomes ready [Opm], [Op]. Of an operation in no queue, the page of `cancel()` says
  it is marked finished at once, while the page of the class says it is marked cancelled at
  once (O4).
- D34. `completionBlock` runs once the operation's `isFinished` has become `true`, in a context
  that is not promised and is usually a secondary thread; since iOS 8 the property is set to
  `nil` once the block has begun to run [Opm]. A cancelled operation finishes too, and its
  completion block runs [Opm], [OQm]. [G-Op] lists setting a completion block on an operation
  that is executing or finished as a case that raises.
- D35. `waitUntilFinished()` blocks until the receiver has finished; an operation must not call
  it on itself [Opm].
- D36. `name` is for debugging [Opm]; `isExecuting`, `isFinished` and `isReady` report the
  state [Opm]. `threadPriority` is deprecated and its page has no text [Opm]; [G-Op] says that
  `start()` applies it to the thread that runs the task.
- D37. `BlockOperation` holds one or more blocks and runs them concurrently; it is finished
  when all of them are [BO]. `init(block:)` makes it with one block, `addExecutionBlock(_:)`
  adds one, and raises `NSInvalidArgumentException` when the operation executes or has
  finished [BO]. `executionBlocks` holds copies of the blocks added [BO]. [G-Op] says the
  blocks are submitted to the default-priority concurrent dispatch queue.

### Operation queues

- D38. An operation stays in its queue until it finishes; it cannot be taken out [OQ]. A queue
  keeps its operations alive until they finish and is itself kept alive until they have [OQ].
- D39. Order [OQ]: of the ready operations, a queue starts the one of the highest
  `queuePriority`; ready operations of one priority start in the order they were added. A
  program should not rely on that order, since readiness can change; dependencies give an
  order that holds even across queues. Priorities compare only within one queue [G-Op].
- D40. Cancelling a queued operation leaves it in the queue; the queue still calls its
  `start()`, which moves it to finished without running the task, and dependencies are
  ignored so that this can happen soon [OQ]. `cancelAllOperations()` calls `cancel()` on every
  operation in the queue; each, cancelled or not, still gets to run its completion block
  before it leaves the queue [OQm].
- D41. A queue may be used from several threads without locks [OQ]. Its operations run on
  threads other than the caller's, through Dispatch, whatever their `isAsynchronous` [OQ],
  [Op].
- D42. `addOperation(_:)` with an operation raises `NSInvalidArgumentException` when the
  operation is in another queue, executes, or has finished [OQm]; `addOperations(_:
  waitUntilFinished:)` does the same for any operation of the array [OQm]. With `true` it
  blocks until all of them have finished; with `false` it returns at once [OQm].
- D43. `addOperation(_:)` with a block wraps the block in an operation that the program should
  not try to reach [OQm].
- D44. `addBarrierBlock(_:)` runs its block after every operation added before it has finished,
  and operations added after it do not start until the block has run [OQm].
- D45. `waitUntilAllOperationsAreFinished()` blocks until the operations in the queue and those
  running have finished, returning at once for an empty queue; while it waits the queue goes
  on starting operations, and other threads may still add some [OQm], [G-Op].
- D46. `operations` lists the operations in the queue in the order they were added, finished
  operations leaving it; `operationCount` is their number at the moment of the read [OQm].
- D47. `maxConcurrentOperationCount` bounds the operations of this queue that run at once;
  lowering it does not touch running operations; its default is
  `defaultMaxConcurrentOperationCount`, which lets the system choose [OQm]. A count of 1 makes
  the queue run one operation at a time, in the order the other rules give [G-Op].
- D48. `isSuspended` is `false` by default; set to `true`, the queue starts no operation while
  the running ones go on; operations can still be added; a suspended queue removes none of its
  waiting operations, cancelled ones included [OQm], [G-Op].
- D49. `name` defaults to a string that holds the queue's address [OQm].
- D50. `qualityOfService` of a queue applies to operations that set no level of their own; the
  default is `background` for a queue of one's own and `userInteractive`, not changeable, for
  the main queue [OQm].
- D51. `underlyingQueue` is `nil` by default. It may be set to a dispatch queue of the
  program's, other than the main one, while the queue holds no operation; set while
  `operationCount` is not 0 it raises `NSInvalidArgumentException`. The level of that dispatch
  queue overrides the queue's `qualityOfService` [OQm].
- D52. `OperationQueue.main` runs one operation at a time on the main thread, among the main
  thread's other work, in the run loop's common modes; its `underlyingQueue` is the main
  dispatch queue and cannot be set [OQm].
- D53. `OperationQueue.current` gives the queue that started the operation that is running, and
  `nil` when it cannot tell; outside an operation it is typically `nil` [OQm].
- D54. `defaultMaxConcurrentOperationCount` is decided by the system from its current
  conditions [OQm].
- D55. [G-Op] advises never waiting for an operation from the main thread.

## Means of observation

What a probe needs in order to record these behaviors on both platforms; nothing here is a
statement about Apple's behavior.

- **The probe's thread.** ProbeKit's host calls every probe on the main actor, that is on the
  main thread, and starts it from the main run loop in a build with the run-loop set
  (`conformance/ProbeKit/README.md`, "API for hosts"). An item that needs the probe's thread
  to be the main thread (marked "(main)") first records `Thread.isMainThread` under a key of
  its own as a guard, and when that is `false` records nothing more. No other item records
  anything that depends on which thread runs the probe (RULEBOOK R67): threads are compared
  with `===` and recorded as `Bool`s.
- **Never block the main thread on the main queue.** The main queue runs only while the main
  run loop runs (D52). A probe that put work on `OperationQueue.main` never waits for it with
  `waitUntilAllOperationsAreFinished()`, `waitUntilFinished()`, `addOperations(_:
  waitUntilFinished: true)` or a lock or condition that only that work releases; it drives the
  loop with ProbeKit's `ProbeRunLoop.run(until:timeout:)` (at most 0.5 seconds) until a flag
  the work sets is true, and records the flag. Before it returns, every block it put on the
  main queue has run or has been made a no-op through a flag.
- **Bounded waiting for another thread.** A probe has one second. To wait for something another
  thread does, the probe uses an `NSCondition` of its own and a predicate it guards (a counter
  or a flag in a class of the probe): it locks the condition, and while the predicate is false
  and less than 0.5 seconds have passed since it began, calls `wait(until:)` with a limit a few
  hundredths of a second ahead; then it reads the predicate under the lock and unlocks. The
  worker changes the predicate and calls `signal()` or `broadcast()` with the condition locked.
  Dates read from the clock serve only as such limits and are never recorded; a wait that runs
  out shows as a predicate that is still false, which is the recorded value. The item under
  test may be the condition itself (group C); its probes use a second condition, or a lock and
  `waitUntilFinished()` of an operation, for their own waiting.
  Waiting for a queue of the probe's own is done with `waitUntilAllOperationsAreFinished()`
  or `waitUntilFinished()`, called from the probe's thread, whenever the item does not ask
  about them. No probe sleeps to let time pass (RULEBOOK R21); the calls of `Thread.sleep` are
  items of their own with intervals of at most 0.05 seconds (T22).
- **States that a thread reaches after it signals.** A thread whose body has signaled may not
  yet be marked finished. To read `isFinished` of a thread of the probe's own, wait as above
  with the predicate `t.isFinished` itself (read in the loop between waits, each wait a few
  hundredths of a second), at most 0.5 seconds; record the value read at the end.
- **Making a race impossible, not unlikely.** A value is recorded only when the documented
  behavior fixes it once the probe's own synchronization has happened: what a worker saw is
  written under a lock and read after the worker signaled; a worker that must be blocked when
  the probe acts first increments a counter under the condition's lock and then waits, so that
  once the probe holds the lock and sees the counter, the worker is inside `wait` (or inside
  its predicate loop after a spurious return, D11). The order in which concurrent threads ran
  is never recorded: record counts, or logs sorted, or one log per thread (RULEBOOK R65).
  Where an item records an order, the item's inputs make the order a documented one (a queue
  of one operation at a time, dependencies, priorities on a suspended queue).
- **Leaving nothing behind.** Before a probe returns, every thread it started has finished or
  is known to be about to finish (its body has signaled its last step and touches nothing
  shared after it); every lock it holds is unlocked; every queue of its own is empty (it waited
  for it, or cancelled what it holds and resumed it); every observer it registered is removed;
  every key it set in a thread dictionary that outlives it (the main thread's) is removed. No
  probe leaves a thread blocked for good: calls that the documentation lets block for good
  (`lock()` of an `NSLock` the thread holds, `wait()` that nobody signals, `waitUntilFinished()`
  of an operation nobody starts) are never made (see "Not probed").
- **Sendable.** The blocks of this area are `@Sendable`. Whatever a block writes to (flags,
  counters, logs, the objects it compares) is held by a final class of the probe marked
  `@unchecked Sendable`, and the block captures only that and `Sendable` objects. `Thread` is
  not `Sendable`: a thread object a block must compare is put in that class, and compared with
  `===` there.
- **Identity.** Objects are compared with `===`. Every object whose identity matters is kept in
  a constant until the end of the probe, so that no address is reused (RULEBOOK R67).
- **Values.** Record `Bool`, `Int`, `String`, `Double` built from constants or read from the
  API where the item says so, and arrays of them. Never hand a `Thread`, a lock, an operation,
  a queue or a `Date` read from the clock to the recorder. A case of `QualityOfService` or
  `QueuePriority` is recorded as the name of the case, found with a `switch` of the probe (with
  `@unknown default` recorded as `"unknown"`), and its `rawValue` only where the item is about
  raw values. Descriptions of the classes hold addresses and are never recorded whole; an item
  that asks about a text records `contains` of a string the probe chose or `hasPrefix`.
- **Names the host shares.** The default notification center, `Thread.main`, its dictionary and
  `OperationQueue.main` are shared with the host and with other probes: the probe uses names
  and keys made from the probe's id, removes what it added, and never records what it did not
  put there (the count of the main thread's dictionary, for example).
- **Process-wide state.** Whether the process has already become multithreaded, and whether
  `NSWillBecomeMultiThreaded` was posted, were decided before any probe ran. Items read
  `isMultiThreaded()` only after the probe has started a thread of its own.
- **May end the process.** Items so marked can raise an Objective-C exception, which Swift
  cannot catch, or trap. Each is alone in its probe, records every other value before the call
  in question, and is handled by RULEBOOK R64 if it ends the process.
- **Building on Linux.** A baseline probe is built on Linux against the toolchain's Foundation.
  Members that module may lack or spell differently (`withLock(_:)`, `addBarrierBlock(_:)`, the
  type of `underlyingQueue`, the deprecated notification names, `callStackReturnAddresses`)
  are found with `harness/build-request`, not from this memo.

## Unspecified: confirm with a probe

### K: what the compiler decides

- K1. Whether `NSLock()`, `NSRecursiveLock()`, `NSCondition()`, `Operation()`,
  `BlockOperation()` and `OperationQueue()` build, each inheriting `init()` from `NSObject`
  and no page listing it. For each that builds, the other items use it.
- K2. Whether `lock.try()` builds with the keyword written bare after the dot, or needs
  backquotes (`` lock.`try`() ``), for `NSLock` and `NSRecursiveLock`; the compile probe uses
  the spelling that builds, and the diagnostic of the other is not a value.
- K3. Whether a value of type `DispatchQueue` can be assigned to `underlyingQueue` and whether
  the property reads back as `DispatchQueue?` (the page spells the type `dispatch_queue_t`).
- K4. Whether `QualityOfService.userInteractive.rawValue` and
  `Operation.QueuePriority.normal.rawValue` are accepted as `Int`.
- K5. Whether the deprecated members (`Operation.threadPriority`, the three notification names)
  build; a warning does not stop a build, so the item is kept for a diagnostic that says
  otherwise.

### G: what every class inherits from NSObject

- G1. Equality is identity: for each of the seven classes, two instances made one after the
  other (both alive) are `==` `false` and an instance is `==` to itself; `hashValue` of one
  instance read twice is equal (recorded as a `Bool`). The answers: identity, or some other
  equality the class defines.
- G2. `description` of each lock class with `name` set to a string the probe chose: does it
  contain that string (a `Bool`)? The answers: the name is part of the description, or not.

### L: NSLock and NSRecursiveLock

- L1. `name` of a new `NSLock`, `NSRecursiveLock` and `NSCondition` (D6): `nil`, an empty
  string, or another text (record whether it is `nil`, and the string when it is not). Then set
  `"probe.lock"` and read back; set `nil` and read back (`nil` again, or the default).
- L2. `NSLock.try()` on a free lock: `true`; again on the same thread while held: `false`
  (D2, D3 give it; recorded to confirm that the second call does not block or take it); after
  `unlock()`, `try()` again: `true`.
- L3. `lock(before:)` with a limit that has passed (`Date.distantPast`) on a free `NSLock` and
  on a free `NSRecursiveLock`: does it still take the free lock (`true`, and a following
  `try()` from another thread is `false`) or give up because the time is over (`false`)?
- L4. `NSLock.lock(before:)` on the thread that holds it, with `Date.distantPast` and with a
  limit 0.05 seconds ahead: `false` for both (it waits for itself until the limit, D2, D4);
  the lock is still held after the call (`try()` from another thread `false`).
- L5. An `NSLock` held by a thread of the probe's own (which locks it, signals, and waits to be
  told to unlock): `try()` and `lock(before: Date.distantPast)` from the probe's thread are
  `false`; `lock(before:)` with a limit 0.05 seconds ahead is `false`; after the worker has
  unlocked and signaled, `try()` is `true`.
- L6. A waiter released by `unlock()`: the probe holds an `NSLock`; a worker calls
  `lock(before:)` with a limit 0.5 seconds ahead after counting itself as waiting; the probe
  unlocks; the worker's result: `true` (it was taken before the limit).
- L7. `NSRecursiveLock` on one thread: `lock()` twice, then `try()`: `true`; and
  `lock(before: Date.distantPast)` while held: `true` (D5 lets the holder take it again; the
  item asks whether the limit is looked at before the owner is).
- L8. Counting (D5): the probe takes an `NSRecursiveLock` three times (any mix of `lock()`,
  `try()`, `lock(before:)`); after two `unlock()`s a worker's `try()` is `false`; after the
  third, a worker's `try()` is `true`.
- L9. `unlock()` of an `NSLock` that is not locked (D2, may end the process): record before
  the call that the lock is free (`try()` `true`, then `unlock()`), then the extra `unlock()`;
  if the process goes on, `try()` again (`true` if the lock is still usable). The answers: a
  message and nothing else, an exception, or a trap.
- L10. `unlock()` of an `NSRecursiveLock` that is not locked (may end the process): as L9.

### W: withLock

- W1. `withLock(_:)` on an `NSLock`: the body's result is returned (`42`); inside the body,
  `try()` of the same lock is `false` (held); after it returns, `try()` is `true`.
- W2. A body that throws an error of the probe's own: the call throws that error (caught and
  recorded as the error's code), and afterwards `try()` is `true` (the lock was given up).
- W3. `withLock(_:)` on an `NSRecursiveLock` already held by the thread: the body runs
  (`true`); after it returns and one `unlock()`, a worker's `try()` is `true`.
- W4. `withLock(_:)` on an `NSCondition` (as `NSLocking`): the body runs, and inside it a worker
  that calls `lock()` on the condition has not got it (its flag `false` when the body reads
  it after a bounded wait of 0.05 seconds; the worker then gets it after the body: flag `true`
  after a bounded wait).

### C: NSCondition

- C1. `wait(until: Date.distantPast)` with the condition locked and no signal: returns `false`
  (D10); afterwards the probe still holds the lock: a worker's `lock()` has not got it (flag
  `false` after 0.05 seconds) until the probe unlocks (flag `true` after a bounded wait).
- C2. A signal is not kept (D12): `signal()` with no waiter, then `wait(until:)` with a limit
  0.05 seconds ahead: `false`. The same with `broadcast()`.
- C3. Signal before the limit: a worker waits on the condition with `wait(until:)` 0.5 seconds
  ahead, after counting itself as waiting; the probe locks, sees the count, sets the
  predicate, signals, unlocks; the worker records its result (`true`) and the predicate it saw
  (`true`).
- C4. `wait()` released by `signal()`: as C3 with `wait()` in a predicate loop; record that the
  worker returned (`true`) and the number of times its `wait()` returned (at least 1; recorded
  as `>= 1`, since spurious returns may add some, D11).
- C5. `signal()` with two waiters (D12): both count themselves as waiting and then call
  `wait()` once each (no predicate loop), counting their returns under the lock; the probe
  locks, sees both waiting, calls `signal()` once, unlocks; after a bounded wait for at least
  one return and 0.05 seconds more, the number of returns (1 if one signal wakes one waiter;
  a spurious wakeup, D11, could make it 2, and the oracle's three runs then disagree); a
  second `signal()` and a bounded wait make it 2.
- C6. `broadcast()` with two waiters, each waiting on one shared flag that the probe sets
  before broadcasting: after a bounded wait, the number of finished workers is 2.
- C7. `wait(until:)` with a limit 0.05 seconds ahead, no signal: `false`, and the call has not
  returned before the limit (`Date() >= limit` right after it returns). This is the only item
  that records a comparison with the clock; the comparison is between a limit and the time
  after the call, which the documentation fixes.

### T: Thread

- T1. Identity (main): `Thread.current === Thread.current`; `Thread.main === Thread.main`;
  `Thread.current === Thread.main`; `Thread.current.isMainThread` and `Thread.main.isMainThread`
  (`true`, `true`).
- T2. A thread made with `Thread(block:)` and not started: `isExecuting`, `isFinished`,
  `isCancelled`, `isMainThread` (all `false` expected); `name` (`nil`, `""` or a text);
  `stackSize` (0, 524288 as [G-TM] gives for a secondary thread, or another value);
  `qualityOfService` (the case name); `threadPriority` (a `Double`; 0.5 is the "typical" value
  of D22). The same for `Thread()`.
- T3. `start()` of a `Thread(block:)` (D14): the block runs exactly once (count 1 after a
  bounded wait); inside it, `Thread.current === t`, `Thread.isMainThread` `false`,
  `t.isExecuting` `true`, `t.isFinished` `false`; after the bounded wait for `t.isFinished`
  (see "Means of observation"): `isFinished` `true`, `isExecuting` `false`, and
  `t !== Thread.current` of the probe.
- T4. `isExecuting` right after `start()` returns depends on timing (D14) and is never
  recorded.
- T5. `cancel()` before `start()` (D17): `isCancelled` `true` at once. Then `start()`: does the
  block run (count after a bounded wait for `isFinished`: 0 or 1)? Record also `isFinished` at
  the end. The answers: `start()` checks cancellation as `Operation` does, or the thread runs
  and the body is expected to check.
- T6. `cancel()` from the probe while the thread runs: inside, the block waits on the probe's
  condition until a flag is set; the probe calls `t.cancel()`, sets the flag, signals; the
  block records `Thread.current.isCancelled` (`true`) and returns.
- T7. `start()` on a thread that has finished (may end the process): record `isFinished`
  first, then call `start()`, then (if the process goes on) the run count after a bounded wait
  (1 if the second start did nothing). And `start()` twice in a row on a thread whose block is
  still waiting (may end the process, its own probe): the run count after the block was
  released.
- T8. `threadDictionary`: two reads of one thread's property are `===`; a new thread's
  dictionary has `count` 0 before it starts (or not); a key set by the probe in its own
  thread's dictionary is absent from the dictionary of a thread of its own, read inside that
  thread through `Thread.current.threadDictionary`; inside the thread,
  `Thread.current.threadDictionary === t.threadDictionary`; a value set inside is read by the
  probe after the thread finished.
- T9. `name`: set `"probe.thread"` before `start()`, read inside through
  `Thread.current.name`; set to another string inside, read by the probe after the thread
  finished; `name` of `Thread.main` (record whether it is `nil`, and the string when it is not
  and does not contain `"0x"`).
- T10. `stackSize` (D21), each on a new unstarted thread: set 1048576 and read back; set 1000
  (not a multiple of 4096) and read back (kept, rounded, or refused, which keeps the old
  value); set 8192 (below the 16 KiB minimum of [G-TM]) and read back; set 0 and read back.
  And on a thread that runs (set from inside to 1048576): read back inside.
- T11. `stackSize` of `Thread.main` (main): a value, 1048576 if [G-TM]'s iOS figure holds.
- T12. `qualityOfService` (each a case name): of `Thread.main` (main); set `.utility` on a new
  thread before `start()`, read back at once and inside through `Thread.current`; set
  `.background`, read back.
- T13. `threadPriority` of a new thread: set 0.25 before `start()` and read back (exact, or
  mapped to another value, D22; recorded rounded to 6 places); inside the thread,
  `Thread.threadPriority()`.
- T14. `setThreadPriority(_:)` on a thread of the probe's own (never the probe's thread): with
  0.5 (result `Bool`, then `Thread.threadPriority()`); with 2.0 and with -1.0 (results, then
  `Thread.threadPriority()`); recorded rounded to 6 places.
- T15. `detachNewThread(_:)` (D16): the block runs once, on a thread that is not the main
  thread and not the probe's (`Bool`s compared inside, written under the lock); after it ran,
  `Thread.isMultiThreaded()` is `true`.
- T16. `isMultiThreaded()` after the probe started a `Thread(block:)` and it finished: `true`
  (D19).
- T17. `init(target:selector:object:)` (D15): target an instance of an `NSObject` subclass of
  the probe with an `@objc` method of one argument of type `Any?`; argument an `NSObject` the
  probe keeps. After `start()` and a bounded wait: the method ran once, on a thread that is
  not the probe's, `Thread.current === t` inside, and the argument it received `===` the one
  given. With `object: nil`, the argument received is `nil`.
- T18. A subclass of `Thread` that overrides `main()`: `start()` runs the override once on a new
  thread; inside, `Thread.current === t` and `Thread.current is` the subclass.
- T19. `main()` called directly on an unstarted `Thread(block:)` (D14 advises against it): does
  the block run (count at once after the call: 0 or 1)? If it ran, was it on the probe's thread
  (`Bool`), and do `t.isExecuting` and `t.isFinished` read `false` afterwards?
- T20. `Thread.exit()` (D18): a `Thread(block:)` whose block registers nothing, sets a flag,
  calls `Thread.exit()`, and would set a second flag after it. An observer registered by the
  probe on the default center for `.NSThreadWillExit` with `object: t` before `start()` counts
  the deliveries and records inside whether `Thread.current === t` and whether the
  notification's `object` is `t` and its `userInfo` is `nil`. After a bounded wait for
  `t.isFinished`: first flag `true`, second flag `false`, delivery count 1, the three `Bool`s,
  `isFinished` `true`.
- T21. A thread that returns from its block normally, observed as in T20: is
  `NSThreadWillExit` posted for it (count 0 or 1)?
- T22. `Thread.sleep(forTimeInterval: 0)`, `(-1)`, and `sleep(until: Date.distantPast)` return
  (a flag set after each is `true`); `sleep(forTimeInterval: 0.01)` returns. Only that they
  returned is recorded.
- T23. `callStackSymbols` and `callStackReturnAddresses` read in the probe's body: is each
  non-empty, and are their counts equal (three `Bool`s)? Inside a function of the probe that
  is called from the body, the count of `callStackSymbols` is greater than the count read in
  the body (a `Bool`; inlining may make it equal, which is one of the answers).
- T24. From a thread of the probe's own: `Thread.main.isMainThread` `true`,
  `Thread.main !== Thread.current`, `Thread.isMainThread` `false`.

### N: the notification names

- N1. The raw values of `NSNotification.Name.NSThreadWillExit`, `.NSWillBecomeMultiThreaded`
  and `.NSDidBecomeSingleThreaded` (strings).

### E: the two enumerations

- E1. `rawValue` of each of the five cases of `QualityOfService` (no page gives them, D26), and
  of the five cases of `Operation.QueuePriority` (D27).
- E2. `init(rawValue:)` with each case's raw value gives that case back (recorded as the case
  name); with a value that is no case's (the probe computes one between two adjacent raw values
  of E1, one below the least and one above the greatest, from the values read at run time): is
  the result `nil` (`Bool`), and if not, what does its `rawValue` read?
- E3. The adjustment of D27: when E2 gives a value for a raw value that is no case's, the probe
  sets `queuePriority` of an operation to it and reads back the case name and `rawValue` (the
  answers: the nearest case toward `normal`, as D27 says, or the value kept).
- E4. `Hashable`: the hash values of two different cases differ, and of one case read twice are
  equal (`Bool`s).

### O: Operation run by hand

- O1. A new `Operation()` (D30): `isReady` `true`, `isExecuting` `false`, `isFinished` `false`,
  `isCancelled` `false`, `isAsynchronous` `false`, `isConcurrent` `false`, `dependencies`
  empty, `completionBlock == nil`, `queuePriority` `normal`, `qualityOfService` `default`;
  `name` (whether `nil`, and the string when not); `threadPriority` (a `Double`).
- O2. `start()` on a new `Operation()` (D28): it returns; `isFinished` `true`, `isExecuting`
  `false`, `isCancelled` `false`, `isReady` (the item records it).
- O3. A subclass that overrides `main()`: `start()` runs it once on the probe's thread
  (`Thread.current ===` the probe's thread, read inside) before returning (count at return 1);
  inside, `isExecuting` `true`, `isFinished` `false`; after, `isExecuting` `false`,
  `isFinished` `true`. `OperationQueue.current` inside: `nil`, `=== OperationQueue.main`, or
  another queue (two `Bool`s; main).
- O4. `cancel()` of a new operation in no queue (D33): `isCancelled` `true`; `isFinished`
  read at once (the two pages differ: `true` if marked finished at once); `isReady`. Then
  `start()`: `main()` does not run (count 0), `isFinished` `true`.
- O5. `cancel()` of a finished operation (D33): `isCancelled` reads `false` (no effect), or
  `true`.
- O6. `start()` a second time on a finished operation (D29): `main()` count stays 1, or the
  process ends (may end the process; [G-Op] lists it as raising).
- O7. `start()` a second time on an operation that was cancelled and then started (may end the
  process): as O6.
- O8. `start()` on an operation with an unfinished dependency (D29, may end the process): the
  probe records `isReady` (`false`) first. The bounding probes of R64 are the other items of
  this group.
- O9. `start()` from inside `main()` of the same operation (D29, executing; may end the
  process): records the count before the inner call.
- O10. Dependencies (D31): `b.addDependency(a)`: `b.dependencies` has one element `=== a`,
  `b.isReady` `false`; `a.start()`: `b.isReady` `true`, `b.dependencies` still holds `a`;
  `b.removeDependency(a)`: `dependencies` empty, `isReady` `true`.
- O11. `removeDependency(_:)` of an unfinished dependency: `b.isReady` returns to `true`, and
  `b.start()` runs `main()` (count 1).
- O12. `addDependency(_:)` of an operation already finished: `isReady` stays `true`.
- O13. Two dependencies, one finished: `isReady` `false`; both finished: `true`; order of
  `dependencies` is the order of adding (`===` element by element).
- O14. Cancel with an unfinished dependency (D33): `b.cancel()`: `b.isReady` (`true` by D33);
  `b.dependencies` still holds `a`, or is empty; then `b.start()`: `main()` count 0,
  `isFinished` `true`.
- O15. A dependency that was cancelled (D32): `a.cancel()` (not started), then `b.isReady`
  (`true` if a cancelled operation counts as finished at once, which depends on O4); after
  `a.start()`, `b.isReady` `true`.
- O16. `completionBlock` of an operation started by hand (D34): set, `start()`, bounded wait
  for the block's flag: it ran once; inside it, the operation's `isFinished` is `true`; after
  it ran, the property is `nil` (D34, iOS 8). Where it ran is not recorded.
- O17. `completionBlock` of an operation cancelled before `start()`, then started: does it run
  (count after a bounded wait of 0.2 seconds: 0 or 1)?
- O18. `completionBlock` set and then set to `nil` before `start()`: count 0 after a bounded
  wait of 0.1 seconds.
- O19. `completionBlock` set on an operation that has finished ([G-Op] lists it as raising; may
  end the process): records `isFinished` first; if the process goes on, the property reads
  back non-`nil` (`Bool`) and whether the block runs (count after 0.1 seconds).
- O20. `waitUntilFinished()` (D35) on an operation that has finished: returns at once (flag
  `true`); on an operation of a queue of the probe's own whose `main()` waits for a flag that a
  second operation of another queue sets: after `waitUntilFinished()` returns, `isFinished`
  `true` and the flag `true`.
- O21. `name`: set `"probe.op"`, read back; set `nil`, read back. `queuePriority` set `.high`,
  read back; `qualityOfService` set `.utility`, read back (case names).
- O22. `threadPriority` (deprecated, D36): set 0.25, read back (rounded to 6 places).

### B: BlockOperation

- B1. `BlockOperation(block:)`: `executionBlocks.count` 1; after `addExecutionBlock(_:)`, 2;
  calling `executionBlocks[1]()` by hand runs the second block (its counter 1) without
  starting the operation (`isExecuting` and `isFinished` `false`).
- B2. `BlockOperation()` with no block (K1): `executionBlocks.count` 0; `start()` returns and
  `isFinished` is `true`.
- B3. `start()` by hand with one block: the block ran when `start()` returned (count 1, read
  under the lock), and ran on the probe's thread (`Bool`), or on another.
- B4. `start()` by hand with three blocks (D37): the number that had run when `start()`
  returned (3 if `start()` waits for all of them, as a synchronous operation does, D28), and
  `isFinished` at return.
- B5. `executionBlocks.count` after the operation finished: 3 (kept) or 0 (released).
- B6. `addExecutionBlock(_:)` on a finished block operation (D37, may end the process): records
  `isFinished` first; if the process goes on, the count of `executionBlocks` and whether the
  added block ever ran (count after 0.1 seconds).
- B7. A block operation of three blocks in a queue of the probe's own with a completion block:
  after `waitUntilAllOperationsAreFinished()` and a bounded wait for the completion flag: each
  block ran once (sorted log), the completion block ran once, and at the moment it ran all
  three blocks had run (a count read inside it).

### Q: queues of one's own

- Q1. Defaults of `OperationQueue()` (D47 to D51): `maxConcurrentOperationCount ==
  OperationQueue.defaultMaxConcurrentOperationCount` (`true` by D47);
  `defaultMaxConcurrentOperationCount` itself (an `Int`; D54 lets the system choose, and the
  answers include a value that stands for "the system decides" and a number of processors);
  `isSuspended` `false`; `operationCount` 0; `operations` empty; `underlyingQueue == nil`;
  `qualityOfService` (case name; `background` by D50); `name`: not `nil` (`Bool`), contains
  `"0x"` (`Bool`, D49), and whether it has the prefix `"NSOperationQueue"` (`Bool`).
- Q2. A block added with `addOperation(_:)` (D41, D43): runs once (after
  `waitUntilAllOperationsAreFinished()`, count 1); inside: `Thread.isMainThread` `false`,
  `Thread.current` is not the probe's thread, `OperationQueue.current === queue`; after:
  `operationCount` 0, `operations` empty.
- Q3. An operation added with `addOperation(_:)`: after the wait, its `isFinished` `true`, its
  `main()` count 1, `isCancelled` `false`; its completion block ran (bounded wait).
- Q4. One at a time in order (D39, D47): `maxConcurrentOperationCount = 1`, five blocks that
  append their index to a log under a lock; after the wait the log is `[0, 1, 2, 3, 4]`. Also
  `maxConcurrentOperationCount` reads back 1.
- Q5. Priority order (D39): a suspended queue of one at a time holds five operations added with
  `queuePriority` `low`, `normal`, `veryHigh`, `high`, `veryLow` in that order; resumed and
  waited for, the log of the order in which their `main()` ran (by index) is the order of
  priority, highest first (`[2, 3, 1, 0, 4]`), or the order of adding.
- Q6. Readiness before priority (D39): a suspended queue of one at a time holds a `veryHigh`
  operation that depends on a `low` one added after it; resumed: the log is `low` first.
- Q7. Dependencies across queues (D39): `b` in queue 1 depends on `a` in queue 2, which is
  suspended; queue 1 is not. After a bounded wait of 0.1 seconds `b` has not run (count 0);
  queue 2 resumed, both waited for: `b` ran after `a` (log `["a", "b"]`).
- Q8. Suspension (D48): `isSuspended = true`, three blocks added: `operationCount` 3 at once,
  run count 0 at once; `isSuspended = false`, wait: run count 3, `operationCount` 0.
- Q9. `operations` of a suspended queue (D46): three operations added; `operations` has three
  elements, `===` the three in the order added. Then resumed and waited for: empty.
- Q10. `cancelAllOperations()` on a suspended queue holding three operations with completion
  blocks (D40): each `isCancelled` `true` at once, `operationCount` still 3 (D48); resumed and
  waited for: `main()` counts 0, each `isFinished` `true`, `operationCount` 0; after a bounded
  wait, the completion blocks ran three times.
- Q11. `cancel()` of one of three operations of a suspended queue: after resuming and waiting,
  the other two ran and the cancelled one did not (one count per operation).
- Q12. `addOperations(_:waitUntilFinished: true)` with three operations whose `main()` takes a
  lock the probe does not hold: when it returns, all three `isFinished` `true` and run count 3.
  With `false` on a suspended queue: it returns, `operationCount` 3, run count 0; then resumed
  and waited for.
- Q13. Barrier (D44): a suspended queue of default concurrency holds three operations, then a
  barrier block, then two operations; `operationCount` read after adding the barrier (5 if the
  barrier does not count, 6 if it does). Resumed and waited for: the barrier saw 3 earlier
  operations finished and 0 later ones started (counts read inside it); each later operation
  saw the barrier done (`Bool`s, sorted).
- Q14. `waitUntilAllOperationsAreFinished()` on an empty queue returns (flag `true`), and on a
  suspended empty queue.
- Q15. `maxConcurrentOperationCount` set and read back: 4; 0; then
  `OperationQueue.defaultMaxConcurrentOperationCount`. A queue set to 0 is given no operation
  (a queue that runs nothing cannot be waited for).
- Q16. `maxConcurrentOperationCount` set to -5 (a negative number other than the default; may
  end the process): read back.
- Q17. Concurrency allowed (D47): a queue with `maxConcurrentOperationCount = 2` and two
  operations, each of which counts itself running and waits on the probe's condition until the
  count is 2 (bounded, 0.5 seconds): both see 2 (`Bool`s), or the queue ran them one after
  the other and each saw 1 when its wait ran out.
- Q18. `name`: set `"probe.queue"` and read back; set `nil` and read back (`nil`, or a default
  as in Q1: record whether `nil` and whether it contains `"0x"`).
- Q19. `qualityOfService` of a queue: set `.utility` and read back; an operation added without
  a level of its own: its `qualityOfService` read inside its `main()` (case name: `default`
  kept, or the queue's level).
- Q20. `underlyingQueue` (D51, K3): a dispatch queue of the probe's own, with a specific value
  set through `setSpecific(key:value:)`, assigned while the queue is empty: reads back `===`;
  an added block runs and reads `DispatchQueue.getSpecific(key:)` as the value (`true`).
- Q21. `underlyingQueue` set while `operationCount` is not 0 (a suspended queue with one
  operation; D51, may end the process): records `operationCount` first.
- Q22. `addOperation(_:)` of an operation already in another (suspended) queue (D42, may end
  the process); of an operation that has finished (its own probe, may end the process); of an
  operation already in the same suspended queue (its own probe, may end the process; no page
  says): each records the state of the operation first and, if the process goes on, the
  `operationCount` of each queue.
- Q23. `OperationQueue.current` on a thread of the probe's own started with `Thread(block:)`
  (D53): `nil` (`Bool`).
- Q24. `waitUntilFinished()` of an operation in a queue of the probe's own (D35): after it
  returns, `isFinished` `true`; the operation's `main()` count 1.

### M: the main queue

- M1. Identity and properties (D50, D52): `OperationQueue.main === OperationQueue.main`;
  `maxConcurrentOperationCount` (1 if the property states the one-at-a-time of D52);
  `qualityOfService` (case name; `userInteractive` by D50); `name` (whether `nil`; whether it
  contains `"0x"`; the string when it does not); `underlyingQueue === DispatchQueue.main`
  (`Bool`).
- M2. `qualityOfService` of the main queue set to `.background` and read back (D50 says it
  cannot change); then set back to the value read first.
- M3. `OperationQueue.current` in the probe's body (main): `nil`, or `=== OperationQueue.main`
  (two `Bool`s). D53 says outside an operation it is typically `nil`; the probe's body runs
  from the main run loop, which may itself run inside the main queue's work.
- M4. A block added to `OperationQueue.main` from the main thread (main): had it run when
  `addOperation(_:)` returned (`Bool`; `false` if it waits for the loop)? Then the probe drives
  the loop until it ran: ran (`true`); inside it, `Thread.isMainThread` `true`,
  `Thread.current === Thread.main`, `OperationQueue.current === OperationQueue.main`.
- M5. Two blocks added to the main queue: after driving the loop, the log is the order of adding
  (one at a time, D52).
- M6. A block added to the main queue from a thread of the probe's own runs on the main thread
  once the probe drives the loop (`Thread.isMainThread` inside `true`).
- M7. The modes of D52 (main): a block added to the main queue; the probe runs the main loop
  in a mode of its own (`RunLoop.Mode("probe.Threading.<probe>")`, with a timer of the probe
  whose fire date is a far-future constant so that the mode is not empty) with
  `run(mode:before:)` a few times, 0.1 seconds in all: had the block run (`Bool`; `false` if
  the main queue is served only in the common modes, of which that mode is not one)? Then the
  probe drives the default mode until it ran (`true`).

## Boundaries and interactions of each symbol

Where the three kinds of case of §7.6 step 4 lie for each symbol; the item names are those
above.

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `NSLocking` (the protocol), `lock()`, `unlock()` | L2, L5, L6 | L9, L10, L4 | W4, C1, L8 |
| `withLock(_:)` | W1 | W2 | W3, W4 |
| `NSLock` (the class, its 9 conformances) | L2 | K1, G1 | L5, G2 |
| `NSLock.try()` | L2 | K2, L4 | L5, L6 |
| `NSLock.lock(before:)` | L6 | L3, L4 | L5 |
| `NSLock.name`, `NSRecursiveLock.name`, `NSCondition.name` | L1 | L1 (`nil`) | G2 |
| `NSRecursiveLock` (the class, its 9 conformances) | L7 | K1, G1, L10 | L8, W3 |
| `NSRecursiveLock.try()` | L7 | K2, L8 | L8 |
| `NSRecursiveLock.lock(before:)` | L7 | L3 | L8 |
| `NSCondition` (the class, its 9 conformances) | C3 | K1, G1 | W4 |
| `wait()` | C4 | C5 | C6 |
| `wait(until:)` | C3 | C1, C7 | C2 |
| `signal()` | C3 | C2 | C5 |
| `broadcast()` | C6 | C2 | C6 |
| `Thread` (the class, its 6 conformances) | T3 | G1, T2 | T24 |
| `init()`, `init(block:)` | T2, T3 | T2 | T8 |
| `init(target:selector:object:)` | T17 | T17 (`nil`) | T17 |
| `detachNewThread(_:)` | T15 | T15 | T16 |
| `start()` | T3 | T5, T7 | T20 |
| `main()` | T18 | T19 | T17 |
| `cancel()`, `isCancelled` | T6 | T5 | T6 |
| `isExecuting`, `isFinished` | T3 | T2 | T20 |
| `exit()` | T20 | T20 | T21 |
| `current` | T1 | T1 (read twice) | T3, T24 |
| `main` (class property) | T1 | T24 | M4 |
| `isMainThread` (class and instance) | T1 | T2 | T24, M4 |
| `isMultiThreaded()` | T16 | T16 | T15 |
| `threadDictionary` | T8 | T8 (count) | T8 |
| `name` | T9 | T9 (main) | T9 |
| `stackSize` | T10 | T10, T11 | T10 (after start) |
| `qualityOfService` (thread) | T12 | T2, T12 (main) | T12 |
| `threadPriority` (instance), `threadPriority()` | T13 | T2 | T14 |
| `setThreadPriority(_:)` | T14 | T14 (2.0, -1.0) | T14 |
| `sleep(forTimeInterval:)`, `sleep(until:)` | T22 | T22 (0, -1, past) | T22 |
| `callStackSymbols`, `callStackReturnAddresses` | T23 | T23 | T23 |
| The three notification names | N1 | N1 | T20, T21 |
| `QualityOfService`, its cases, `init(rawValue:)`, `rawValue` | E1 | E2, K4 | T12, O21, Q19, E4 |
| `Operation.QueuePriority`, its cases, `init(rawValue:)`, `rawValue` | E1 | E2, E3 | Q5, E4 |
| `Operation` (the class, its 8 conformances) | O1 | K1, G1 | O10 |
| `Operation.start()` | O2, O3 | O6, O7, O8, O9 | O4, O14 |
| `Operation.main()` | O3 | O2 | Q3 |
| `completionBlock` | O16 | O18, O19 | O17, Q10, B7 |
| `Operation.cancel()`, `isCancelled` | O4 | O5 | O14, Q10, Q11 |
| `isExecuting`, `isFinished` (operation) | O3 | O1, O4 | O20 |
| `isConcurrent`, `isAsynchronous` | O1 | O1 | Q2 |
| `isReady` | O10 | O12, O13 | O14, O15 |
| `name` (operation) | O21 | O1, O21 (`nil`) | O21 |
| `addDependency(_:)`, `removeDependency(_:)`, `dependencies` | O10 | O11, O12, O13 | O14, Q6, Q7 |
| `qualityOfService` (operation) | O21 | O1 | Q19 |
| `threadPriority` (operation) | O22 | O1 | O22 |
| `queuePriority` | O21 | O1, E3 | Q5, Q6 |
| `waitUntilFinished()` | Q24 | O20 (finished) | O20 |
| `BlockOperation` (the class, its 8 conformances), `init(block:)` | B1 | K1, B2 | B7 |
| `addExecutionBlock(_:)` | B1 | B6 | B4, B7 |
| `executionBlocks` | B1 | B2, B5 | B1 (call) |
| `OperationQueue` (the class, its 8 conformances) | Q2 | K1, G1, Q1 | Q7 |
| `OperationQueue.main` | M1 | M2 | M4, M5, M6, M7 |
| `OperationQueue.current` | Q2 | Q23, M3 | M4, O3 |
| `addOperation(_:)` (operation) | Q3 | Q22 | Q5, Q11 |
| `addOperation(_:)` (block) | Q2 | Q8 | M4, M6 |
| `addOperations(_:waitUntilFinished:)` | Q12 | Q12 (`false`, suspended) | Q12 |
| `addBarrierBlock(_:)` | Q13 | Q13 (count) | Q13 |
| `cancelAllOperations()` | Q10 | Q10 (suspended) | Q10 (completion) |
| `waitUntilAllOperationsAreFinished()` | Q2 | Q14 | B7 |
| `operations`, `operationCount` | Q9 | Q1, Q13 | Q8, Q10 |
| `qualityOfService` (queue) | Q19 | Q1, M2 | Q19 |
| `maxConcurrentOperationCount`, `defaultMaxConcurrentOperationCount` | Q4 | Q15, Q16, Q1 | Q17, M1 |
| `isSuspended` | Q8 | Q1, Q14 | Q9, Q10 |
| `name` (queue) | Q18 | Q1, Q18 (`nil`) | M1 |
| `underlyingQueue` | Q20 | Q1, Q21 | M1 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named (RULEBOOK
R62).

- X1. `lock()` of an `NSLock` the thread already holds: D2 says it blocks for good, and a probe
  that blocks cannot end. It would be settled by a thread of the probe's own that is never
  joined, which no probe may leave behind; L4 bounds it with limits instead.
- X2. `unlock()` of an `NSLock` or `NSRecursiveLock` from a thread that does not hold it: D2
  calls it undefined. It would be settled by a worker that unlocks the probe's held lock and
  the probe's `try()` from a third thread afterwards.
- X3. `wait()` and `wait(until:)` of an `NSCondition` that the caller has not locked (D9), and
  `signal()`/`broadcast()` without the lock: undefined by the pages. It would be settled by
  calling `wait(until: Date.distantPast)` unlocked and recording the result, with R64 handling
  if the process ends.
- X4. Waits with a limit that is NaN or infinite, `Thread.sleep(forTimeInterval:)` with NaN,
  infinity, or a long interval, and `sleep(until: Date.distantFuture)`: a call that may block
  for good cannot be bounded. A thread of the probe's own that is never joined would settle
  whether the NaN cases return.
- X5. `NSWillBecomeMultiThreaded` (D25): it is posted at most once per process, and the
  oracle's host has become multithreaded before any probe runs. It would be settled by a
  process of one probe that starts no other thread before the probe registers an observer.
- X6. `NSDidBecomeSingleThreaded`: described as not implemented (D25); a probe could only
  record that it was not posted in some stretch of time, which says nothing.
- X7. `isMultiThreaded()` before any thread was started, for the reason of X5.
- X8. Whether the thread of `init(target:selector:object:)` releases its target and argument
  when it exits (D15): a weak reference read after the thread finished depends on when that
  thread's autorelease pool drains (RULEBOOK R67). It would be settled by a target whose
  `deinit` signals the probe's condition, waited for with a bound.
- X9. Whether a thread's stack size or priority has the effect D21 and D22 describe (the real
  size of the stack, the scheduling): only the property values are probed.
- X10. The format of each element of `callStackSymbols` and the values of
  `callStackReturnAddresses`: they depend on the binary and its load address.
- X11. The lifetime rules of D38 (a queue kept alive by its operations, operations kept alive
  by their queue), for the reason of X8; and the memory a suspended queue holds.
- X12. `Operation` subclasses that override `start()`, `isAsynchronous`, `isExecuting`,
  `isFinished` or `isReady`, and KVO notifications of the state properties ("Not in this
  area"). A subclass that overrides only `isReady` to return `false` would settle whether a
  queue skips it, and is the first case to probe when the KVO area exists.
- X13. Adding one dependency twice and circular dependencies (D31): undefined by the page, and a
  cycle in a queue never finishes. `addDependency(_:)` while the receiver executes (D31: no
  effect) would be settled by an operation whose `main()` adds a dependency on an operation that
  is never started and records `isReady` and `dependencies.count`.
- X14. `waitUntilFinished()` called by an operation on itself, or on an operation of the same
  queue of one at a time (D35): it deadlocks.
- X15. `underlyingQueue` of the main queue set to anything, and `underlyingQueue` set to
  `DispatchQueue.main` on a queue of one's own (D51, D52): changing the main queue of the host
  could stop every later probe. The second would be settled in a probe of its own with R64
  handling.
- X16. Where an operation's completion block runs (D34), and on which thread a queue runs a
  given operation beyond "not the caller's" (D41): neither is promised, and the oracle would
  record one run's choice.
- X17. `Thread.exit()` called on the main thread or on the probe's thread: it would end the
  host's thread.
- X18. What each class's `description` and `debugDescription` give beyond G2: they hold
  addresses.

## Ended the process

Source: the oracle run of cycle 55 of this area. Each public probe named below ended the oracle
host's process in every run, at the call named, so it has no golden for that call; the fault is
not in the probes' own code. Each probe was rewritten to stop one step short of the call or to
take the nearest other state, under its own name, and those rewritten probes bound the case
(R64). Nashi traps on the stated precondition and on nothing narrower or wider.

- P1. `executionBlocks[1]` of a `BlockOperation` made with one block and given a second with
  `addExecutionBlock(_:)`, neither started nor finished (B1, `b1_execution_blocks_count_call`).
  The read of the element ended the process before the block could be called; `count` of the
  same array had been read twice before it without harm. Precondition: reading an element of
  `executionBlocks` through the Swift array, for any operation that holds at least one block;
  the recorded case meets it and no golden contradicts it (no probe reads an element). Bounded
  by: `b1_execution_blocks_count_call` (the counts, one step short), `b2_no_block` (an operation
  with no block, which has no element to read), and `b5_blocks_after_finish` (the count of a
  finished operation).
- P2. `addExecutionBlock(_:)` on a `BlockOperation` of one block that was started by hand and has
  finished (B6, `b6_add_after_finish`). Precondition: the receiver executes or has finished, as
  D37 states. Bounded by: `b6_add_after_finish` (the finished operation and its count, one step
  short) and B1 (adding to an operation not yet started).
- P3. `start()` on an `Operation` subclass whose one dependency, a plain `Operation()`, had not
  finished, so that `isReady` was `false` (O8, `o8_start_unready`). Precondition: `isReady` is
  `false`, as D29 states. Bounded by: `o8_start_unready` (the same operation after its dependency
  finished: ready, and `start()` runs `main()` once), O10 and O11.
- P4. `start()` called from inside `main()` of the same operation, which a first `start()` by hand
  was running (O9, `o9_start_reentrant`). Precondition: the receiver executes, as D29 states.
  Bounded by: `o9_start_reentrant` (inside `main()`, `isExecuting` and `isFinished`, one step
  short) and O6 (a second `start()` once it has finished).
- P5. `maxConcurrentOperationCount = -5` on a new queue (Q16, `q16_max_count_negative`).
  Precondition: a value below 0 other than `defaultMaxConcurrentOperationCount` (-1 in the golden
  of `q1_defaults`); the recorded case meets it, and no golden contradicts it. Bounded by:
  `q16_max_count_negative` (the default itself set after 1), and Q15 (0, the least other value).
- P6. `underlyingQueue` set to a dispatch queue of the probe's own on a suspended queue holding
  one block operation (Q21, `q21_underlying_nonempty`). Precondition: `operationCount` is not 0,
  as D51 states. Bounded by: `q21_underlying_nonempty` (the same queue once drained, then set)
  and Q20 (set on a new empty queue).
- P7. `addOperation(_:)` of a `BlockOperation` that was started by hand and has finished
  (`q22_add_finished`), of one waiting in another suspended queue (`q22_add_in_other_queue`),
  and of one waiting in the same suspended queue (`q22_add_same_queue`). Precondition: the
  operation is in a queue (this one or another) or executes or has finished, as D42 states for
  another queue and the recorded same-queue case meets. Bounded by: the three probes, each one
  step short (the operation's state and the counts of the queues), and Q3 (a new operation).
- P8. `stackSize = 1000` on a new unstarted `Thread(block:)` (T10, `t10_stacksize_set`; the later
  values of that probe were never reached), and `stackSize = 0` on another (a probe of its own,
  `t10_stacksize_zero`, written in cycle 55 to settle the value 0, which ended the process too
  and was removed). Precondition: a value below 16384 or not a multiple of 4096, the least and
  the granularity that D21 and [G-TM] give; the two recorded cases meet it. Bounded by:
  `t10_stacksize_set` (1048576, 524288 and 16384, the least that may be asked for),
  `t10_stacksize_running`, and T2 (the value of an unstarted thread, 524288).
- P9. `start()` a second time on a `Thread(block:)` that had finished (`t7_start_finished`), and
  on one whose block still waited (`t7_start_twice_running`). Precondition: the thread was started
  before, whatever its state since. Bounded by: the two probes, each one step short (finished and
  run once; begun, released, run once), and T3.

## Probes

391 probes: 308 public and 83 holdout (21.2%), under `conformance/probes/Foundation/Threading/`
and `conformance/holdout/Foundation/Threading/`.

- Compile probes (PROMPT.md §7.5 item 2): one per entry of the area, 174 in all, each named in
  `api-docs` under `compileProbe`. A method or initializer is bound to a constant of its
  function type (the two `addOperation(_:)` are told apart by that type, as are the method
  `Thread.main()` and the class property `main`, and the class method `threadPriority()` and the
  instance property), an instance property to a `KeyPath` of its type (a
  `ReferenceWritableKeyPath` where the declaration has a setter, so that the setter is checked
  too), a class property to a constant of its type, an enumeration case to a constant of the
  enumeration, a requirement of `NSLocking` and `withLock(_:)` to a generic function over the
  protocol, and a conformance to a generic function that requires it. `try()` is bound with the
  name in backquotes, as the declaration spells it (K2). `compile_*_rawValue` check K4's reading
  of `rawValue` as `Int`, and `compile_OperationQueue_underlyingQueue` the type `DispatchQueue?`
  (K3). No compile probe is in the holdout.
- Behavior probes: each name starts with the item it answers, and every item of "Unspecified"
  has at least one public probe with the inputs the item names that records the value telling
  its open answers apart (R59), except T4, which the item itself says is never recorded. Items
  with separate cases have a probe each: K2 for the bare and the backquoted spelling (the build
  of each settles the item), L1 per lock class, L3 for `NSLock` and `NSRecursiveLock`, T2 for
  `Thread(block:)` and `Thread()`, T7 for a finished and for a running thread, T8 for identity
  and for what each thread's dictionary holds, T9 for a thread of the probe and for
  `Thread.main`, T10 for an unstarted and a running thread, T12 for `Thread.main` and for a
  thread of the probe, T17 with an object and with `nil`, E1 and E2 per enumeration, O3 for the
  run and for `OperationQueue.current` inside `main()`, O20 for a finished operation and for the
  wait across two queues, Q12 for `true` and for `false`, and Q22 for an operation of another
  queue, a finished operation, and one already in the same queue. E2 and E3 compute their
  values that are no case's from the raw values read at run time and record them under a key of
  their own.
- Means of observation as applied: every probe that waits for another thread does so through a
  file-private class that holds its fields under an `NSCondition` of its own and waits on it at
  most 0.5 seconds (0.8 where the item's limit is longer) in steps of 0.02 seconds, the dates
  read from the clock serving only as limits, except C7, whose item records the one comparison
  with the clock. Group C keeps that condition apart from the condition under test. Threads,
  operations, queues and dates are never recorded; threads are compared with `===` inside the
  class and recorded as `Bool`s. The items marked "(main)" (T1, T11, T12 for `Thread.main`, O3
  for `OperationQueue.current`, M3, M4, M7) record `on_main` first and nothing more when it is
  `false`. Every block put on `OperationQueue.main` checks a flag the probe clears before it
  returns. T8 uses the probe's thread's dictionary under a key made from the probe's id, and
  T20 and T21 the default center for a thread of the probe's own; each removes what it added. Names of a lock, a thread, an operation or a queue that
  hold `0x` are recorded only as the marker `<contains 0x>` or as `Bool`s.
- The items that may end the process (L9, L10, T7, O6 to O9, O19, B6, Q16, Q21, Q22) are alone in
  their probes, each case of T7 and Q22 in its own, and each records a value before the call in
  question; none is in the holdout. Those whose call ended the process
  in the oracle run of cycle 55 now stop one step short of it or take the nearest other state, as
  "Ended the process" says; B1 likewise no longer calls an element of `executionBlocks`.
- The holdout, each probe beside the public probe that observes the same behavior with other
  inputs (other limits, names, counts, orders of priorities, values, a second instance, a
  detached thread for one started with `start()`), and recording nothing that no public probe
  records (R60):
  `b1_execution_blocks_count_call_other` beside `b1_execution_blocks_count_call`;
  `b4_three_blocks_at_return_other` beside `b4_three_blocks_at_return`;
  `b5_blocks_after_finish_other` beside `b5_blocks_after_finish`;
  `b7_queue_with_completion_other` beside `b7_queue_with_completion`;
  `c1_wait_past_returns_false_other` beside `c1_wait_past_returns_false`;
  `c2_signal_not_kept_other` beside `c2_signal_not_kept`;
  `c3_signal_before_limit_other` beside `c3_signal_before_limit`;
  `c4_wait_signal_loop_other` beside `c4_wait_signal_loop`;
  `c6_broadcast_two_other` beside `c6_broadcast_two`;
  `c7_wait_limit_elapsed_other` beside `c7_wait_limit_elapsed`;
  `e2_qos_init_rawvalue_other` beside `e2_qos_init_rawvalue`;
  `e2_queuepriority_init_rawvalue_other` beside `e2_queuepriority_init_rawvalue`;
  `e3_queuepriority_adjust_other` beside `e3_queuepriority_adjust`;
  `e4_hashable_other` beside `e4_hashable`;
  `g1_equality_identity_other` beside `g1_equality_identity`;
  `g2_lock_description_name_other` beside `g2_lock_description_name`;
  `l1_name_nslock_other` beside `l1_name_nslock`;
  `l2_try_free_held_other` beside `l2_try_free_held`;
  `l3_before_past_nslock_other` beside `l3_before_past_nslock`;
  `l4_before_self_held_other` beside `l4_before_self_held`;
  `l5_held_by_other_other` beside `l5_held_by_other`;
  `l6_waiter_released_other` beside `l6_waiter_released`;
  `l7_recursive_one_thread_other` beside `l7_recursive_one_thread`;
  `l8_recursive_count_other` beside `l8_recursive_count`;
  `m4_main_block_other` beside `m4_main_block`;
  `m5_main_order_other` beside `m5_main_order`;
  `m6_main_from_thread_other` beside `m6_main_from_thread`;
  `o10_dependency_lifecycle_other` beside `o10_dependency_lifecycle`;
  `o11_remove_unfinished_dependency_other` beside `o11_remove_unfinished_dependency`;
  `o12_add_finished_dependency_other` beside `o12_add_finished_dependency`;
  `o13_two_dependencies_other` beside `o13_two_dependencies`;
  `o14_cancel_with_dependency_other` beside `o14_cancel_with_dependency`;
  `o15_cancelled_dependency_other` beside `o15_cancelled_dependency`;
  `o16_completion_by_hand_other` beside `o16_completion_by_hand`;
  `o17_completion_cancelled_other` beside `o17_completion_cancelled`;
  `o1_defaults_other` beside `o1_defaults`;
  `o20_wait_finished_returns_other` beside `o20_wait_finished_returns`;
  `o21_properties_roundtrip_other` beside `o21_properties_roundtrip`;
  `o22_thread_priority_other` beside `o22_thread_priority`;
  `o3_subclass_start_other` beside `o3_subclass_start`;
  `o4_cancel_unqueued_other` beside `o4_cancel_unqueued`;
  `q10_cancel_all_other` beside `q10_cancel_all`;
  `q11_cancel_one_other` beside `q11_cancel_one`;
  `q12_add_operations_nowait_other` beside `q12_add_operations_nowait`;
  `q12_add_operations_wait_other` beside `q12_add_operations_wait`;
  `q13_barrier_other` beside `q13_barrier`;
  `q15_max_count_roundtrip_other` beside `q15_max_count_roundtrip`;
  `q17_concurrency_two_other` beside `q17_concurrency_two`;
  `q18_name_roundtrip_other` beside `q18_name_roundtrip`;
  `q19_qos_queue_other` beside `q19_qos_queue`;
  `q1_defaults_other` beside `q1_defaults`;
  `q20_underlying_queue_other` beside `q20_underlying_queue`;
  `q23_current_on_thread_other` beside `q23_current_on_thread`;
  `q24_wait_until_finished_other` beside `q24_wait_until_finished`;
  `q2_block_runs_other` beside `q2_block_runs`;
  `q3_operation_runs_other` beside `q3_operation_runs`;
  `q4_serial_order_other` beside `q4_serial_order`;
  `q5_priority_order_other` beside `q5_priority_order`;
  `q6_readiness_first_other` beside `q6_readiness_first`;
  `q7_cross_queue_dependency_other` beside `q7_cross_queue_dependency`;
  `q8_suspension_other` beside `q8_suspension`;
  `q9_operations_list_other` beside `q9_operations_list`;
  `t10_stacksize_set_other` beside `t10_stacksize_set`;
  `t12_qos_set_other` beside `t12_qos_set`;
  `t13_priority_set_other` beside `t13_priority_set`;
  `t14_set_priority_other` beside `t14_set_priority`;
  `t15_detach_other` beside `t15_detach`;
  `t17_target_selector_other` beside `t17_target_selector`;
  `t18_subclass_main_other` beside `t18_subclass_main`;
  `t1_identity_main_other` beside `t1_identity_main`;
  `t20_exit_notification_other` beside `t20_exit_notification`;
  `t21_normal_return_notification_other` beside `t21_normal_return_notification`;
  `t22_sleep_returns_other` beside `t22_sleep_returns`;
  `t24_from_other_thread_other` beside `t24_from_other_thread`;
  `t2_unstarted_block_other` beside `t2_unstarted_block`;
  `t3_start_block_other` beside `t3_start_block`;
  `t5_cancel_before_start_other` beside `t5_cancel_before_start`;
  `t6_cancel_while_running_other` beside `t6_cancel_while_running`;
  `t8_dictionary_per_thread_other` beside `t8_dictionary_per_thread`;
  `t9_name_thread_other` beside `t9_name_thread`;
  `w1_withlock_result_other` beside `w1_withlock_result`;
  `w2_withlock_throws_other` beside `w2_withlock_throws`;
  `w3_withlock_recursive_held_other` beside `w3_withlock_recursive_held`.
- Nothing is written under `Sources/` (R61). Whether a probe builds on Linux against the
  toolchain's Foundation was not checked and did not shape any probe; the oracle's build decides
  the names and types, and the simulator the values.

## For the implementer

Not a statement about Apple's behavior.

- The area is a baseline area; nothing under `Sources/` is written for it. The implementing
  line of BACKLOG.md that follows it lists the area in `conformance/TARGET_AREAS.txt` and is
  judged by the goldens of these probes.
