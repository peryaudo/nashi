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
value that tells them apart. The statements under "Documented behavior" and "Unspecified" rest
on the cited pages only, apart from the sentences marked "Observed"; "Ended the process",
"Observed", the raw values of the two enumerations and the element type of `executionBlocks`
rest on the oracle runs of cycles 55 and 61, and each names the public probe whose golden or
ended run shows it. "Observed" states, item by item, what the public goldens of those runs
answered.

The area was a baseline area until cycle 55 (PROMPT.md §7.6): a memo, the `api-docs`
entries, the probes and their goldens, with nothing under `Sources/`. The unit of cycle 61 is
its implementing line (BACKLOG.md): it declares and implements the area
under `Sources/Foundation/Threading/` for the Nashi target, takes the class `OperationQueue`
over from `Sources/Foundation/Notification/`, makes `Foundation` export the module `Dispatch`,
and lists the area in `conformance/TARGET_AREAS.txt` (PROMPT.md §6.3), after which the ordinary gate
(PROMPT.md §4.2) judges it. "What Nashi declares" says what is declared and where. The same unit
asked the oracle the questions the first run left open: the items marked "(cycle 61)" under
"Unspecified", which the run of cycle 61 answered ("Observed"). The run of cycle 63 continues
that unit: the memo asks again, under "S", the one question the oracle has not answered (steps
4 and 5 of the priority scale, X25), in a form in which no thread competes with another; its
answers are under "Observed" (S): step 5 is returned from, and three runs did not agree on step 4,
whose answer the memo therefore takes as decided by the host (S, `nashi-probe-author.md` R67). The
run after cycle 63 continues the same unit: S4 states, as an item of its own, what is asked of an
input of step 4 (only what the API decides), and for which inputs and routes it is asked. The third
run added to S4's form a record of whether the call returned or the block began; the oracle's
three runs did not agree on it for any of the four public inputs, so S4 does not ask it and
says so (ADR-0059). The two step-4 probes of S1 and S2 whose goldens of three agreeing runs
predate S4 stay in the common form; what those goldens hold, and what follows from them for
the code, is under "Observed" (S) and X25. The run of cycle 66 continues the same unit from
the commits of the fourth run, which stopped at review: no statement of a behavior, no
declaration and no `api-docs` entry changed, and it asks the oracle nothing new. It adds
X28 to X30 under "Not probed", three cases the review of cycle 61 found decided by the code
and named nowhere as unobserved (`nashi-implementer.md` R62).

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

Fetched 2026-12-03, and [ThD], [OC] and the Objective-C side of [QoS] and [Opm] on 2026-12-06,
one page at a time, more than one second apart. The developer.apple.com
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
| [ThD] | https://developer.apple.com/documentation/foundation/thread/detachnewthreadselector(_:totarget:with:) |
| [OC] | the Objective-C side of [Lk], [NL], [RL], [Cd], [Th], [Op], [BO] and [OQ] (the same pages with the language set to Objective-C: the Objective-C name of the class and of each member), and of the twelve pages of the properties whose getter has a name of its own: `iscancelled`, `isexecuting`, `isfinished` and the two `ismainthread` pages of [Thm]; `iscancelled`, `isexecuting`, `isfinished`, `isconcurrent`, `isasynchronous`, `isready` of [Opm]; `issuspended` of [OQm] |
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

175 entries of `api-docs/Foundation.json` carry `"area": "Foundation/Threading"` (174 of the
baseline unit and, since cycle 61, `Thread.detachNewThreadSelector(_:toTarget:with:)`):

- `NSLocking`, kind `protocol` [Lk]; 3 members: `lock()`, `unlock()`, `withLock(_:)`.
- `NSLock` and `NSRecursiveLock`, kind `class` [NL], [RL]; 3 members each: `lock(before:)`,
  `try()`, `name`; and the 9 conformances each page lists: `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable`,
  `NSLocking`, `NSObjectProtocol`, `Sendable`, `SendableMetatype`.
- `NSCondition`, kind `class` [Cd]; 5 members: `wait()`, `wait(until:)`, `signal()`,
  `broadcast()`, `name`; and the same 9 conformances.
- `Thread`, kind `class` [Th]; 28 members: `init()`, `init(block:)`,
  `init(target:selector:object:)`, `detachNewThread(_:)`,
  `detachNewThreadSelector(_:toTarget:with:)` [ThD], `start()`, `main()`,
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
  @convention(block)` blocks (the oracle's build diagnostic of cycle 55 gave that element
  type); the page of `underlyingQueue` declares it `unowned(unsafe) var underlyingQueue:
  dispatch_queue_t? { get set }`, with the C name of the dispatch queue type, and the entry
  spells the type `DispatchQueue?`, which the oracle's build accepted (K3); `Thread.main`,
  `current`, `isMainThread` (the class property), `callStackReturnAddresses`,
  `callStackSymbols`, `OperationQueue.main`, `current` and
  `defaultMaxConcurrentOperationCount` are `class var` with a getter only; `sleep(until:)`,
  `sleep(forTimeInterval:)`, `exit()`, `isMultiThreaded()`, `threadPriority()`,
  `setThreadPriority(_:)`, `detachNewThread(_:)` and
  `detachNewThreadSelector(_:toTarget:with:)` are `class func`.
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

- `NSConditionLock` [CL] and `NSAssertionHandlerKey`: not entries. The first is a lock class
  of its own, which BACKLOG.md does not name; the second belongs to `NSAssertionHandler`.
- `OperationQueue.progress` and the conformance to `ProgressReporting` (recorded in
  `docs/known-gaps.md`, "Foundation/Progress"), and the conformance to `Scheduler` with `schedule(after:tolerance:options:_:)`,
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

## What Nashi declares

The declarations of the area for the Nashi target, written in cycle 61; nothing here is a
statement about Apple's behavior. Every member is implemented; the code and its choices are
summarized under "For the implementer".

- `Sources/Foundation/Threading/Locks.swift`: the protocol `NSLocking`, an `@objc` protocol of
  `lock()` and `unlock()`, with `withLock(_:)` in an extension; the classes `NSLock`,
  `NSRecursiveLock` and `NSCondition`.
- `Sources/Foundation/Threading/Thread.swift`: the class `Thread` and the three static
  constants of `NSNotification.Name`.
- `Sources/Foundation/Threading/Operation.swift`: the classes `Operation` and `BlockOperation`,
  and `Operation.QueuePriority`.
- `Sources/Foundation/Threading/OperationQueue.swift`: the class `OperationQueue`, which
  `Sources/Foundation/Notification/NotificationCenter.swift` declared without members until
  now and no longer declares; and the export of the module `Dispatch` from `Foundation`
  (`@_exported import Dispatch`), so that a source that imports Foundation alone can name
  `DispatchQueue`, as the area's pages and probes do.
- `Sources/Foundation/Threading/include/Foundation/NSOperation.h`: the two enumerations.

How they are declared:

- **The classes.** Swift classes under the Objective-C names [OC] gives (`NSLock`,
  `NSRecursiveLock`, `NSCondition`, `NSThread`, `NSOperation`, `NSBlockOperation`,
  `NSOperationQueue`), `open` with `open` members as an imported Objective-C class is, each a
  subclass of `NSObject` and `BlockOperation` of `Operation`. The conformances to `CVarArg`,
  `CustomDebugStringConvertible`, `CustomStringConvertible`, `Equatable`, `Hashable` and
  `NSObjectProtocol` come with `NSObject`; the three lock classes state `NSLocking`; all but
  `Thread` state `@unchecked Sendable`, and `Thread` states nothing ([Th] lists no `Sendable`).
- **Initializers.** `Thread.init()` overrides the initializer of `NSObject` and is the
  designated one (D16); `init(target:selector:object:)` and `init(block:)` are convenience
  initializers. The other six classes declare none and inherit `init()` (K1).
  `BlockOperation.init(block:)` is a convenience initializer.
- **Selectors.** [OC] gives the selector of each member; a member carries it where Objective-C
  can express its types. `lock`, `unlock`, `tryLock`, `name`/`setName:`; `wait`, `signal`,
  `broadcast`; of `Thread`: `currentThread`, `mainThread`, `isMainThread` (class and
  instance), `isMultiThreaded`, `detachNewThreadWithBlock:`,
  `detachNewThreadSelector:toTarget:withObject:`, `sleepForTimeInterval:`, `exit`,
  `threadPriority` and `setThreadPriority:` (class and instance), `callStackReturnAddresses`,
  `callStackSymbols`, `init`, `initWithTarget:selector:object:`, `initWithBlock:`, `start`,
  `main`, `cancel`, `isExecuting`, `isFinished`, `isCancelled` (properties `executing`,
  `finished`, `cancelled`), `threadDictionary`, `stackSize`/`setStackSize:`,
  `qualityOfService`/`setQualityOfService:`; of `Operation`: `start`, `main`, `cancel`,
  `waitUntilFinished`, `addDependency:`, `removeDependency:`, `dependencies`, `isCancelled`,
  `isExecuting`, `isFinished`, `isConcurrent`, `isAsynchronous`, `isReady` (properties
  `cancelled`, `executing`, `finished`, `concurrent`, `asynchronous`, `ready`),
  `completionBlock`/`setCompletionBlock:`, `name`/`setName:`,
  `qualityOfService`/`setQualityOfService:`, `threadPriority`/`setThreadPriority:`,
  `queuePriority`/`setQueuePriority:`; of `BlockOperation`: `addExecutionBlock:`,
  `executionBlocks`; of `OperationQueue`: `mainQueue`, `currentQueue`, `addOperation:`,
  `addOperations:waitUntilFinished:`, `addOperationWithBlock:`, `addBarrierBlock:`,
  `cancelAllOperations`, `waitUntilAllOperationsAreFinished`, `operations`, `operationCount`,
  `qualityOfService`/`setQualityOfService:`,
  `maxConcurrentOperationCount`/`setMaxConcurrentOperationCount:`,
  `isSuspended`/`setSuspended:` (property `suspended`), `name`/`setName:`.
- **Members without a selector**, which exist for Swift callers only: `lock(before:)` of the
  two lock classes, `wait(until:)` and `Thread.sleep(until:)`, whose signatures name `Date`,
  a type that converts to no Objective-C class on the target yet (as in
  `docs/spec/Foundation/RunLoop.md`); `withLock(_:)`, which is generic;
  `BlockOperation.init(block:)`, a class method of Objective-C (`blockOperationWithBlock:`)
  whose selector an initializer cannot carry; `defaultMaxConcurrentOperationCount`, a constant
  of Objective-C; and `underlyingQueue`, because the target's `DispatchQueue` is a Swift class
  (`docs/known-gaps.md`, `M4/target-module-dispatch`). `underlyingQueue` is declared
  `unowned(unsafe)` as its entry is.
- **The enumerations.** The header declares `NSQualityOfService` and
  `NSOperationQueuePriority` as enumerations of `NSInteger` that may hold other values, which
  Swift imports with `init?(rawValue:)`, `rawValue` of type `Int` and the conformances to
  `BitwiseCopyable`, `Equatable`, `Hashable`, `RawRepresentable` and `Sendable`, and whose
  `init(rawValue:)` keeps a raw value that is no case's, as the oracle recorded (E2). The raw
  values are those of E1 under "Observed". The first has the Swift name `QualityOfService`. A
  C header cannot place a type inside a class written in Swift, so the second has a private
  Swift spelling and `Operation.QueuePriority` is its one public name, an alias in the class.
- **The notification names.** `static let` in an extension of `NSNotification.Name`; their raw
  values are those of N1 under "Observed".
- **Not declared.** Nothing of "Not in this area". The conformances of `OperationQueue` to
  `ProgressReporting` and `Scheduler` are not part of it.

## Documented behavior

A statement that the simulator contradicts carries "Observed otherwise" with what the oracle
recorded; the simulator decides (PROMPT.md §3), and "Observed" names the golden.

### Locks

- D1. A lock object guards a section of code against being run by several threads at once
  [Lk]. `lock()` blocks the calling thread until it holds the lock; `unlock()` gives up a lock
  the thread holds [Lk].
- D2. `NSLock` is not recursive: a thread that calls `lock()` on an `NSLock` it already holds
  blocks for good [NL]. It must be unlocked by the thread that locked it; unlocking from
  another thread is undefined [NL]. Unlocking an `NSLock` that is not locked is a programmer
  error that the class reports with a message on the console [NL]. Observed: the process goes
  on and the lock is still usable, for `NSLock` and for `NSRecursiveLock` (L9, L10).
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
- D56. `detachNewThreadSelector(_:toTarget:with:)` starts a new thread whose entry point is the
  selector sent to the target with the one argument; the selector takes one argument and
  returns nothing, and the argument may be `nil`. The thread keeps the target and the argument
  while it runs and releases them afterwards. As soon as the target's method has returned the
  thread ends by way of `exit()` (so D18 holds for it). If it is the first thread the
  application detaches, the call posts `NSWillBecomeMultiThreaded` with no object to the
  default center [ThD].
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
  Foundation may store entries of its own there [Thm], [G-TM]. Observed: what a thread put
  there cannot be read from another thread once the thread has finished (T8).
- D21. `stackSize` is in bytes and a multiple of 4 KiB; it takes effect only if set before the
  thread starts; set later, the property reads the new value while the stack stays as it was
  [Thm]. [G-TM] gives 512 KiB as the stack of a secondary thread, 1 MiB for the main thread of
  iOS, and 16 KiB as the least that can be asked for. Observed otherwise: `stackSize` of the
  main thread reads 524288 (T11); a value below 16384, and 20000, ended the process (P8, P11);
  20480 reads back 32768 (T27), so a value is rounded up to a multiple of 16384.
- D22. Priorities are numbers from 0.0 to 1.0, 1.0 the highest, mapped onto the system's
  priorities; a typical value may be 0.5, but the kernel decides and no value is promised
  [Thm]. `threadPriority()` reads the priority of the current thread, `setThreadPriority(_:)`
  sets it and says whether it could [Thm], [G-TM]. Observed: the value read on the running
  thread is not always the value set (T13), a value above 1.0 reads back 1.0, and the call
  with -1.0, -0.5, 0.0 or any value up to 0.05 (steps 0 to 3) had not returned when the probe
  stopped waiting, while 0.1 (step 6) did (T14, T38, T40, A4);
  every value read is a whole number of 62nds (T13, T39, A5).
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
  OS X v10.5 (O7). Observed otherwise than [G-Op]: a second `start()` of a finished operation,
  cancelled before or not, returns and runs nothing (O6, O7).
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
  once (O4). Observed otherwise than the page of `cancel()`: `isFinished` stays `false` until
  `start()` is called (O4), and an operation that depends on it stays not ready until then
  (O15).
- D34. `completionBlock` runs once the operation's `isFinished` has become `true`, in a context
  that is not promised and is usually a secondary thread; since iOS 8 the property is set to
  `nil` once the block has begun to run [Opm]. A cancelled operation finishes too, and its
  completion block runs [Opm], [OQm]. [G-Op] lists setting a completion block on an operation
  that is executing or finished as a case that raises. Observed otherwise than [G-Op]: set on
  a finished operation, the property keeps the block, the process goes on and the block never
  runs (O19).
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
  and operations added after it do not start until the block has run [OQm]. Observed: a
  barrier is not waited for by `waitUntilAllOperationsAreFinished()`, runs on a suspended
  queue when nothing was added before it, and does not run once `cancelAllOperations()` was
  called while it waited (Q25 to Q27).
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
  the main queue [OQm]. Observed otherwise: a new queue of one's own reads `default` (Q1), and
  an operation without a level of its own reads `default` inside a queue set to `utility`
  (Q19).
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
  anything that depends on which thread runs the probe (`nashi-probe-author.md` R67): threads are
  compared with `===` and recorded as `Bool`s.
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
  about them. No probe sleeps to let time pass (`nashi-probe-author.md` R21); the calls of
  `Thread.sleep` are items of their own with intervals of at most 0.05 seconds (T22).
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
  is never recorded: record counts, or logs sorted, or one log per thread
  (`nashi-probe-author.md` R65). Where an item records an order, the item's inputs make the order a
  documented one (a queue of one operation at a time, dependencies, priorities on a suspended
  queue).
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
  a constant until the end of the probe, so that no address is reused (`nashi-probe-author.md` R67).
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
  in question, and is handled by `nashi-probe-author.md` R64 if it ends the process.
- **Building on Linux.** Once the area is listed in `conformance/TARGET_AREAS.txt` its probes
  are built for the Nashi target against `Sources/Foundation/` (PROMPT.md §6.3); a
  probe that does not build there is FAIL. The names and types a probe may use are those the
  oracle's build accepts, never those the target happens to have.
- **Masking addresses.** An item that asks for a text that holds an address (a description, a
  default name) records the text with every address replaced: each `0x` together with the run
  of hexadecimal digits after it becomes `0x<addr>`. The probe does the replacement itself,
  character by character, with no regular expression of Foundation.

## Unspecified: confirm with a probe

An item marked "(cycle 61)" was added for the implementing unit and answered by the run of
cycle 61; every other item was answered by the run of cycle 55. "Observed" gives each answer.

### K: what the compiler decides

- K1. Whether `NSLock()`, `NSRecursiveLock()`, `NSCondition()`, `Operation()`,
  `BlockOperation()` and `OperationQueue()` build, each inheriting `init()` from `NSObject`
  and no page listing it. For each that builds, the other items use it.
- K2. Whether `lock.try()` builds with the keyword written bare after the dot, or needs
  backquotes (`` lock.`try`() ``), for `NSLock` and `NSRecursiveLock`; the compile probe uses
  the spelling that builds, and the diagnostic of the other is not a value.
- K3. Whether a value of type `DispatchQueue` can be assigned to `underlyingQueue` and whether
  the property reads back as `DispatchQueue?` (the page spells the type `dispatch_queue_t`).
  Settled: both hold (`compile_OperationQueue_underlyingQueue` builds with the key path type
  `ReferenceWritableKeyPath<OperationQueue, DispatchQueue?>`, and `k3_underlying_dispatchqueue`
  reads back the queue set, not `nil`); the `api-docs` entry spells the type `DispatchQueue?`.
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
  And on a thread that runs (set from inside to 1048576): read back inside. Settled in part:
  1048576, 524288, 16384, 2097152, 65536 and 49152 read back as set, and so does 1048576 set
  inside a running thread (`t10_stacksize_set`, `t10_stacksize_set_other`,
  `t10_stacksize_running`); 1000 and 0 ended the process (P8); 8192 was never run (X20).
- T11. `stackSize` of `Thread.main` (main): a value, 1048576 if [G-TM]'s iOS figure holds.
- T12. `qualityOfService` (each a case name): of `Thread.main` (main); set `.utility` on a new
  thread before `start()`, read back at once and inside through `Thread.current`; set
  `.background`, read back.
- T13. `threadPriority` of a new thread: set 0.25 before `start()` and read back (exact, or
  mapped to another value, D22; recorded rounded to 6 places); inside the thread,
  `Thread.threadPriority()`.
- T14. `setThreadPriority(_:)` on a thread of the probe's own (never the probe's thread): with
  0.5 (result `Bool`, then `Thread.threadPriority()`); with 2.0 and with -1.0 (results, then
  `Thread.threadPriority()`); recorded rounded to 6 places. Each value has a probe of its own,
  which records each step as soon as the thread reaches it (the body began, the call returned
  and its result, the priority read after it) and whether the thread finished.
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
- T25 (cycle 61, was X20; may end the process). `stackSize = 8192` on a new unstarted
  `Thread(block:)`, alone in its probe: record `stackSize` before the assignment, assign, then
  record the value read back. The answers: 8192, another value (rounded up to 16384, or the
  old value kept), or the process ends as it did for 1000 and for 0 (P8).
- T26 (cycle 61, was X20; may end the process). The same with 12288, the multiple of 4096 next
  below 16384, alone in its probe.
- T27 (cycle 61, was X20; may end the process). The same with 20000, which is above 16384 and
  not a multiple of 4096 (D21), alone in its probe: 20000 kept, a multiple of 4096 (16384 or
  20480), the old value, or the process ends.
- Settled for T25 to T27 by the run of cycle 61: 8192, 12288 and 20000 each ended the process
  (P11), and their probes were removed. T27 now has two probes of the same form,
  `t27_stacksize_20480` (a multiple of 4096 that is not one of 16384; may end the process) and
  `t27_stacksize_32768` (the multiple of 16384 next above 16384), which bound P11 on its upper
  side and tell a granularity of 4096 from a larger one.
- T28 (cycle 61). `detachNewThreadSelector(_:toTarget:with:)` (D56): the target is an instance
  of an `NSObject` subclass of the probe with an `@objc` method of one argument of type
  `Any?`, the argument an `NSObject` the probe keeps. After a bounded wait: the method ran
  once; inside it `Thread.isMainThread` is `false`, `Thread.current` is not the probe's thread,
  and the argument received `===` the one given (three `Bool`s written under the lock); after
  it ran, `Thread.isMultiThreaded()` is `true`.
- T29 (cycle 61). The same with `with: nil`: the method ran once and the argument it received
  is `nil` (`Bool`).
- T30 (cycle 61). The end of a thread detached with a selector (D56 says it ends by way of
  `exit()`): before the call the probe registers an observer on the default center for
  `.NSThreadWillExit` with `object: nil`. The target's method stores `Thread.current` in the
  probe's class. The observer counts only the deliveries whose `object` `===` that stored
  thread (other threads of the host may end meanwhile; they are neither counted nor recorded)
  and notes whether `Thread.current` inside the observer `===` it. After a bounded wait of 0.5
  seconds for the count to become 1: the count (0 or 1) and that `Bool`. The observer is
  removed.
- T31 (cycle 61). `callStackSymbols` and `callStackReturnAddresses` read on a thread of the
  probe's own (`Thread(block:)`): each non-empty, and their counts equal (three `Bool`s,
  written under the lock and read after the thread signaled).
- T32 (cycle 61). The elements, read in the probe's body: every element of `callStackSymbols`
  is a non-empty string (`Bool`); `callStackSymbols.count` read twice in two consecutive
  statements of one function is equal (`Bool`); the same for `callStackReturnAddresses.count`
  (`Bool`). No element is recorded (X10).
- T33 (cycle 61). The time a sleep takes (D23), on a thread of the probe's own: `Date()` read
  just before and just after `Thread.sleep(forTimeInterval: 0.05)`, recording only whether the
  difference is at least 0.05 (`Bool`); and a limit 0.05 seconds after a `Date()` read just
  before `Thread.sleep(until:)`, recording only whether `Date() >= limit` right after the call
  (`Bool`). As in C7 the clock is compared, never recorded.
- T34 (cycle 61, main). No run loop runs during a sleep (D23): the probe adds a block to
  `OperationQueue.main`, calls `Thread.sleep(forTimeInterval: 0.05)` on its own thread, and
  records the block's flag right after the call (`false` if the main queue is not served
  while the thread sleeps); then it drives the loop until the block ran (`true`).
- T35 (cycle 61). `Thread.exit()` inside the overridden `main()` of a subclass of `Thread`:
  the override sets a flag, calls `Thread.exit()`, and would set a second flag. After a
  bounded wait for `isFinished`: first flag `true`, second `false`, `isFinished` `true`,
  `isExecuting` `false`, `isCancelled` `false`.
- T36 (cycle 61). `Thread.exit()` two calls below the block of a `Thread(block:)`: the block
  appends `"block"` to a log and calls a function of the probe that appends `"f"` and calls a
  second one that appends `"g"` and calls `Thread.exit()`; each of the three would append a
  second entry after its call returned. After a bounded wait for `isFinished`: the log
  (`["block", "f", "g"]` if nothing after the exit ran). Two observers registered for
  `.NSThreadWillExit` with `object: t` each count their deliveries (1 and 1), recorded under
  two keys; both are removed.
- T37 (cycle 61). The state of the thread when its exit is announced (D18: before it ends):
  observed as in T20, the observer records `t.isExecuting`, `t.isFinished` and `t.isCancelled`
  as it runs (three `Bool`s). The answers for the first two: `true` and `false` (the thread
  still runs), or `false` and `true`.
- T38 (cycle 61). `setThreadPriority(_:)` with 0.0 and with 1.0, the ends of D22's range, each
  in a probe of its own built as T14's: the steps the thread reached, the result, and
  `Thread.threadPriority()` read after it, rounded to 6 places.
- T39 (cycle 61). The class method and the instance property: a thread of the probe's own
  calls `Thread.setThreadPriority(0.25)` and then records `Thread.threadPriority()` and
  `Thread.current.threadPriority`, each rounded to 6 places, and whether the two are equal;
  after the thread finished the probe records `t.threadPriority`.
- T40 (cycle 61). `setThreadPriority(-0.5)` on a thread of the probe's own, built as T14's
  probe of -1.0 with its limit of 0.6 seconds, alone in its probe: the steps the thread
  reached, the result, the priority read after it, and whether the thread finished. The
  answers: the call returns (`true` or `false`), or it has not returned when the limit runs
  out, as with -1.0 (Observed, T14); in the second case the probe leaves that thread behind,
  as the probe of -1.0 does.

### N: the notification names

- N1. The raw values of `NSNotification.Name.NSThreadWillExit`, `.NSWillBecomeMultiThreaded`
  and `.NSDidBecomeSingleThreaded` (strings).
- N2 (cycle 61). The names as values: for each of the three, `NSNotification.Name(rawValue:
  n.rawValue) == n` (`true`) and the `hashValue` of the two equal (`Bool`); the three are
  pairwise different (one `Bool`).
- N3 (cycle 61). Not posted again (D25: at most once, and the third is not implemented). The
  probe first starts a `Thread(block:)` and waits for it to finish, so that the process has
  detached a thread whatever ran before it. Then it registers two observers with `object: nil`,
  one for `.NSWillBecomeMultiThreaded` and one for `.NSDidBecomeSingleThreaded`, starts a
  second `Thread(block:)`, calls `Thread.detachNewThread(_:)` once, and waits (bounded) for
  both to have run and for the started one to finish, and 0.05 seconds more: the two delivery
  counts (0 and 0). Both observers are removed.
- N4 (cycle 61). The names are ordinary names to a center: with a token object of the probe's
  own, an observer for `.NSDidBecomeSingleThreaded` with `object: token` and one for
  `.NSWillBecomeMultiThreaded` with `object: token`; `NotificationCenter.default.post(name:
  .NSDidBecomeSingleThreaded, object: token)`: the two counts (1 and 0); then the other name
  posted: (1 and 1). Both observers are removed.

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
- E5 (cycle 61). The adjustment of D27 between the cases: for each of the raw values 1, 3, 5,
  7, -1, -3, -5, 1000 and -1000, a new `Operation()` whose `queuePriority` is set to
  `Operation.QueuePriority(rawValue:)` of it; the list of `queuePriority.rawValue` read back.
  D27 gives 0, 0, 4, 4, 0, 0, -4, 8, -8; the other answers are the value kept or the nearest
  case.
- E6 (cycle 61). A service level that is no case's (E2 shows `init(rawValue:)` keeps it): for
  the raw values 20 and 0, `qualityOfService` of a new `Operation()`, of an unstarted
  `Thread()` and of a new `OperationQueue()` set to `QualityOfService(rawValue:)` of it and
  read back; the six `rawValue`s read (kept, or moved to a case as E3 moves a priority).
  Since no page gives the service levels, the answer is a datum for each point of the raw
  values and the code may hold only what is recorded whole (`nashi-implementer.md` R68): the same is
  asked of each class in a probe of its own, one new object per value, for every integer from -2 to
  40 (the five cases among them), and in another probe of its own for values far outside it:
  `Int.min`, `Int32.min - 1`, `Int32.min`, -1000, -100, -3, 41, 48, 63, 64, 100, 255, 256, 1000,
  `Int32.max`, `Int32.max + 1` and `Int.max`, recorded as decimal strings.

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
  starting the operation (`isExecuting` and `isFinished` `false`). Settled in part: the counts
  are 1 then 2, no block has run and the operation neither executes nor has finished
  (`b1_execution_blocks_count_call`); calling a block by hand ended the process and stays open
  (P1, X19).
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
- B8 (cycle 61, was X19; may end the process). Reading an element of `executionBlocks` apart
  from calling it: a `BlockOperation(block:)` given a second block, not started. The probe
  records each step as soon as it is done: the count (2); then `let b = op.executionBlocks[1]`
  and a record `"read"` `true`; then the count again; then `b()` and the second block's
  counter (1), the first block's counter (0), and `isExecuting` and `isFinished`. P1's run
  ended somewhere in `op.executionBlocks[1]()`; the last record made tells where.
- B9 (cycle 61; may end the process). `op.executionBlocks.first` of the same kind of
  operation: record whether it is not `nil`; then call it and record the first block's
  counter.
- B10 (cycle 61; may end the process). Iterating without a subscript and without calling: `for
  _ in op.executionBlocks` counting the turns (2), recorded; then `op.executionBlocks.map { _
  in 1 }.count` (2), recorded; no block has run (both counters 0).
- B11 (cycle 61; may end the process). An element of a finished operation: a block operation of
  two blocks started by hand; record `isFinished` and the count (2 by B5); `let b =
  op.executionBlocks[0]` and a record `"read"` `true`; then `b()` and the first block's
  counter (2 if the call ran it again).
- Settled for B8 to B11 by the run of cycle 61: reading an element ended the process in each of
  them (P10). B9, B10 and B11 were rewritten to take the nearest state in which no element is
  read, a `BlockOperation()` given no block: B9 records whether `first` is `nil` and
  `isEmpty`, B10 the turns of the for-in and the count of the map, and B11, once that operation
  was started by hand, `isFinished`, whether `first` is `nil` and the turns of a for-in. B8's
  probe was removed; `b1_execution_blocks_count_call` and `b5_blocks_after_finish` stop one step
  short of it.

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
- Q25 (cycle 61, restructured). A barrier block on an empty queue of the probe's own (D44):
  a thread of the probe's own calls `waitUntilAllOperationsAreFinished()` and sets a flag when
  it returns; the block holds itself open until that flag is set or 0.5 seconds pass, and
  records which came first (`true` if the wait does not cover a barrier block, `false` if it
  does, since a covering wait cannot return while the block runs; Q13's count of operations
  leaves this open). The order is forced either way, so no race decides the record. Then a
  bounded wait for the block to have run (`true`). Inside the block: `Thread.isMainThread`
  (`false`) and whether `OperationQueue.current === queue`.
- Q26 (cycle 61). Two barrier blocks added to a suspended empty queue: `operationCount` right
  after (0 by Q13); after a bounded wait of 0.05 seconds neither has run (two `Bool`s);
  resumed, and after a bounded wait for both: the log of the order in which they ran
  (`["0", "1"]`, the order of adding).
- Q27 (cycle 61). A barrier block and `cancelAllOperations()` (D40 speaks of operations only):
  a suspended queue holds two operations and then a barrier block; `cancelAllOperations()`;
  resumed, waited for, and 0.2 seconds more (bounded): the `main()` counts of the two
  operations (0 and 0) and the number of times the barrier block ran (0 or 1).
- Q28 (cycle 61). `cancelAllOperations()` on an empty queue: it returns; `operationCount` is 0;
  a block added afterwards runs (count 1 after the wait): cancelling does not mark the queue.
- Q29 (cycle 61). `cancelAllOperations()` while an operation runs (D33, D40): a queue of one at
  a time holds an operation whose `main()` signals that it began, waits on the probe's
  condition to be released, and then records its own `isCancelled`; and a second operation
  behind it; both have completion blocks. The probe waits until the first began, calls
  `cancelAllOperations()`, records `isCancelled` of both (`true`, `true`) and the first's
  `isExecuting` (`true`), releases the first and waits for the queue: `isCancelled` as the
  first saw it (`true`), the second's `main()` count (0), `isFinished` of both, and after a
  bounded wait the number of completion blocks that ran (2).
- Q30 (cycle 61). Cancelling frees an operation from a dependency that never finishes (D40):
  `b` is added to a queue of the probe's own and depends on `a`, which is in no queue and not
  started. After a bounded wait of 0.05 seconds `b.isFinished` is `false`. Then
  `cancelAllOperations()`, and a bounded wait of 0.5 seconds with the predicate `b.isFinished`:
  the value at the end (`true` if the queue finishes a cancelled operation whatever its
  dependencies), and `b`'s `main()` count (0). Before it returns the probe starts `a` by hand
  and waits for the queue, so that nothing is left waiting.
- Q31 (cycle 61). `OperationQueue.current` where no operation runs and the thread is not the
  main thread (D53; Q23 has it for a `Thread`): inside a block given to
  `DispatchQueue.global().async`, whether it is `nil` (`Bool`); and inside a block given
  directly to `async` of a dispatch queue of the probe's own that is the `underlyingQueue` of
  an operation queue of the probe's own: whether it is `nil`, and whether it `===` that
  operation queue (two `Bool`s). Both are read after a bounded wait for the block.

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

### A: asked after the run (cycle 61)

What the answers of cycle 55 left open and the code has to hold.

- A1 (was X18). The text of a lock: `description` of a new `NSLock`, `NSRecursiveLock` and
  `NSCondition`, each without a name and with `name = "probe.lock"`, with addresses masked
  ("Means of observation"); and whether `debugDescription == description` for each (`Bool`).
  G2 shows that the text holds the name; this item asks where.
- A2 (was X18). The text of the other classes, addresses masked: `description` of a new
  `Operation()`, of a `BlockOperation()`, of a new `OperationQueue()` and of one with `name =
  "probe.queue"`. For an unstarted `Thread()` without a name and with `name = "probe.thread"`,
  the text with addresses masked and, after that, every run of decimal digits replaced by
  `<n>` (a number the process assigns must not be recorded, R67).
- A3. The default name of a queue (D49, Q1): `name` of a new `OperationQueue()` with addresses
  masked; and whether the text holds the queue's own address, that is whether it contains
  `String(UInt(bitPattern: Unmanaged.passUnretained(q).toOpaque()), radix: 16)` (`Bool`).
- A4. The priority a thread reads after one was set (D22; T13 read 0.258065 after 0.25 and
  0.758065 after 0.75, T14 read 0.5 after 0.5): for each value of 0.0, 0.05, 0.1, 0.2, 0.25,
  0.26, 0.27, 0.3, 0.4, 0.45, 0.5, 0.55, 0.6, 0.7, 0.75, 0.8, 0.9, 0.95 and 1.0, a thread of
  its own calls `Thread.setThreadPriority(_:)` and then `Thread.threadPriority()`, so that a
  call that does not return leaves the others to be read; under one limit, whether each call
  returned, the result (`Bool`) of each that did and the value read after it, rounded to 6
  places, in the order of the inputs. The same for the values near the lowest step and at
  halves of a step: 0.001, 0.005, 0.008, 0.01, 0.012, 0.015, 1/62, 0.02, 0.03, 0.05, and 0.5,
  1.5, 2.5, 15.5, 30.5, 31.5, 60.5 and 61.5 sixty-seconds. The same for the inputs between
  step 3 and step 6: 3.5, 4, 4.5, 5, 5.5 and 6 sixty-seconds, and 0.06, 0.07, 0.08 and 0.09.
  No page gives the mapping, and the lists are what the code may hold of it
  (`nashi-implementer.md` R68). The third list gave no golden (three runs did not agree); S1 asks
  its inputs again, each alone (cycle 63).
- A5. The same through the instance property before `start()`, which is how T13 set it: for
  each of 0.0, 0.1, 0.4, 0.6, 0.9 and 1.0 a `Thread(block:)` of its own with `threadPriority`
  set before `start()`, whose block records `Thread.threadPriority()`; the list of the values
  read, each rounded to 6 places, in the order of the inputs. And for each value of A4's second
  list, and again of its third, a thread of its own with the property set, all started together
  under one limit: whether each block reported and the value it read. The third list gave no
  golden; S2 asks its inputs again, each alone (cycle 63).
- A6. A thread's dictionary around its life (D20; T8 read `nil` after the thread finished for a
  value set inside it): the probe keeps `let d = t.threadDictionary` of an unstarted
  `Thread(block:)` and sets a key in it before `start()`. Inside the thread: whether
  `Thread.current.threadDictionary` holds that key (`Bool`) and whether it `=== d` (`Bool`,
  compared in the probe's class). After a bounded wait for `isFinished`: `d.count`,
  `t.threadDictionary.count`, and whether `t.threadDictionary === d`. The answers tell a
  dictionary that is emptied when the thread ends from one that is replaced.
- A7. A thread that `Thread` did not start: inside a block given to
  `DispatchQueue.global().async`, read after a bounded wait: `Thread.isMainThread` (`false`),
  whether two reads of `Thread.current` are `===`, and of `Thread.current`: `isExecuting`,
  `isFinished`, `isCancelled`, `isMainThread`, and whether `name` is `nil`, with the string
  when it is not `nil` and holds no `0x`. Its service level is not recorded: the system may
  have raised it for other work of the host (R67). And of `Thread.main`, read in the probe's
  body (main): `isExecuting`, `isFinished`, `isCancelled`.

### S: steps 4 and 5 of the priority scale (cycle 63)

What is open. D22 and A4 show that an input `p` from 0.1 up is read back as `(p * 62).rounded()`
sixty-seconds (halves away from zero), that the call with an input of steps 0 to 3 had not
returned within the limit, and that step 6 returned. At the start of cycle 63, the inputs
that round to step 4 or 5 had no grouped golden. The two original probes (A4's and A5's
third lists) started ten threads together against one limit, and each was quarantined after
three oracle runs disagreed.
No page says at which step the call begins to return [Thm], [G-TM]. The open answers for each
of the two steps are: the call does not return, as at step 3; it returns `true` and the thread
reads that step in 62nds, as at step 6; it returns `false`; or it returns and the thread reads
another value. The items below ask each input alone, so that the only threads of the probe's
own making are the one under test and the probe's thread, which only waits.

Common form of S1 to S3, for every input but those of step 4, which S4 asks in a form of its
own. One input, one thread, one probe. The thread is a `Thread(block:)`
the probe starts (never the probe's thread) and no other thread, queue or timer of the probe's
exists while it runs. The steps are recorded as T14's are, each as soon as the thread reaches
it and under a lock: the body began (`Bool`); the call returned (`Bool`) and its result
(`Bool`); the value of `Thread.threadPriority()` read after it, rounded to 6 places; whether
the thread finished (`Bool`). The probe's thread waits as "Means of observation" says for
T14's probes, with the same limit, and what the thread had not reached at the limit is
recorded as not reached; a thread that has not returned is left behind as T40's is. Nothing
else is recorded: no time, no count of waits, no order between threads.

- S1. `Thread.setThreadPriority(_:)` called inside the thread, with each of these inputs in a
  probe of its own: 4/62 and 5/62 (the two steps exactly); 0.07 and 0.08 (4.34 and 4.96
  sixty-seconds, which round to steps 4 and 5); 3.5/62 and 4.5/62 (the halves, which round
  away from zero to steps 4 and 5 if the rule of A4 holds below step 6, and to steps 3 and 4
  if the halves go the other way there); 0.06 (3.72, step 4); 0.09 and 5.5/62 (5.58 and the
  half, step 6 by the rule). The fractions are written as the division of two `Double` literals
  (`4.0 / 62.0`), not as a rounded decimal. Since the run of cycle 63 the four inputs of step
  4 (4/62, 0.07, 3.5/62 and 0.06) are asked as S4 says, here and in S2; 0.07 through the call
  and 3.5/62 through the property are also asked in the common form, by the probes whose
  goldens of three agreeing runs predate S4 (restored after the review of the third run, R48);
  the answer for 4.5/62 ("Observed": it reads 5/62) settled the direction of the halves, so
  3.5/62 is an input of step 4.
- S2. The same inputs through the instance property: `threadPriority` of the `Thread(block:)`
  set before `start()`, whose block only reads `Thread.threadPriority()`. Recorded: whether
  the block began, the value it read rounded to 6 places, whether the thread finished. This is
  how T13 and A5 set a priority; A5 shows that with 0.0 the block never reported, so the open
  answers are those of S1 with "the block never begins" in place of "the call does not
  return".
- S3. The two neighbors in the same form, as controls that the form itself agrees with what
  the goldens already hold: 3/62 (step 3: A4's fine list records that 2.5/62, which rounds to
  step 3, had not returned) and 6/62 (step 6: returns `true` and reads 0.096774), each through
  S1's call and through S2's property. A control whose answer differs from the older golden
  means the form changed the answer, and then S1 and S2 are not evidence of the mapping.

- S4 (after cycle 63). An input of step 4, asked for what the API decides only. The inputs
  are the four of S1's list whose nearest step is 4: `4.0 / 62.0` (the step exactly), 0.07
  (4.34 sixty-seconds), `3.5 / 62.0` (the half, which rounds away from zero) and 0.06 (3.72).
  Each is asked through both routes, one input and one route in a probe of its own, eight
  cases in all, built as the common form says (one `Thread(block:)`, the only thread, queue
  or timer of the probe's own; the probe's thread only waits, at most 0.6 seconds over all its
  waits, and leaves behind a thread that has not returned). What differs is what is recorded.
  - Through the call (the route of S1): the block marks that it began, calls
    `Thread.setThreadPriority(_:)` with the input, then reads `Thread.threadPriority()`.
    Recorded: whether the body began (`Bool`; it begins before the priority changes, so this
    does not depend on the step), and one `Bool` that is `true` only if the call returned and
    either gave `false` or was followed by a value `v` of `Thread.threadPriority()` with
    `(v * 62.0).rounded() != 4.0`. A call that has not returned at the limit leaves it `false`,
    exactly as a call that returned `true` and read step 4 does. Two records, no third.
  - Through the property (the route of S2): `threadPriority` of the unstarted thread is set to
    the input before `start()`, and the block reads `Thread.threadPriority()`. Recorded: one
    `Bool` that is `true` only if the block began and read a value `v` with
    `(v * 62.0).rounded() != 4.0`. A block that has not begun at the limit leaves it `false`.
    One record, no second.
  - Never recorded in S4's form, in these probes or in any other probe of the area written
    from now on: whether a call with an input of step 4 returned within a limit, whether a
    block of a thread set to step 4 began within a limit, the value read, whether the thread
    finished, any time or count of waits. The oracle has been asked whether the call returns
    or the block begins in two designs. The first (the common form, cycle 63) ended with four
    of six public probes quarantined, their three runs not agreeing. The second (S4's form
    with a record `returned` beside the call's two and a record `began` beside the
    property's one, after the review of the third run) ended with the three runs disagreeing
    for each of the four public inputs: 4/62 and 3.5/62 through the call, 4/62 and 0.07
    through the property. No golden of that second design was written and the probes are
    back at the text above (ADR-0059). The value is one the scheduling of the host decides
    and the API does not (`nashi-probe-author.md` R67; PROMPT.md §3, a behavior that is
    nondeterministic on the simulator), and the question is closed: it is not asked a third time,
    under these names or under new ones.
  - What the `Bool` of S4 tells apart: of the four open answers of S ("does not return",
    "returns `true` and reads step 4", "returns `false`", "returns and reads another value")
    a `true` shows one of the last two in some run; `false` in all three runs leaves the first
    two, between which S4's form does not decide. A step-4 input whose value is read as step 3
    or step 5 when the call does return (the rounding rule failing below step 5) also gives
    `true`, so the item covers the rule as well as the result of the call.
  - What is left to the code. In S4's form the two remaining answers are both met, so for
    what S4 asks the implementation may take either behavior the documentation permits (X25).
    The two probes of the common form that S1 keeps at step 4 (0.07 through the call, 3.5/62
    through the property) are not of S4's form: they have goldens of three agreeing runs that
    record the steps reached, and a golden binds the code whatever the memo thinks of how the
    agreement came about (PROMPT.md §3 and §2.3 items 3 and 4). "Observed" (S) says
    what they hold and X25 what that leaves of the choice.

What the answers decide. If the three oracle runs of a probe of S1 or S2 agree, its golden is
the answer for that input, and the answers together give the step at which the call begins to
return and the direction of the halves below step 6. If three runs again do not agree for an
input although its thread is the only one the probe made, the simulator gives that input no
single answer: what is recorded is then decided by the scheduling of the host and not by the
API (`nashi-probe-author.md` R67), the probe is quarantined by the rule of PROMPT.md §7.2, and the
memo records the input under "Not probed" as one the oracle does not answer the same way twice.
Whether the unit can be finished with such an input is not for this memo to say (X25, R68;
PROMPT.md §3).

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

Added in cycle 61:

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `detachNewThreadSelector(_:toTarget:with:)` | T28 | T29 | T30 |
| `callStackSymbols`, `callStackReturnAddresses` | T23 | T32 | T31 |
| `sleep(forTimeInterval:)`, `sleep(until:)` | T33 | T22 | T34 |
| `exit()` | T20 | T36, T37 | T35, T30 |
| `setThreadPriority(_:)` | T14 | T38, T40 | T39, A4 |
| `threadPriority` (instance), `threadPriority()` | T13 | A5 | T39 |
| `stackSize` | T10 | T27 (20480, 32768) | T10 (after start) |

Added in cycle 63:

| Symbols | Normal | Boundary | Interaction |
|---|---|---|---|
| `setThreadPriority(_:)` | S3 (6/62) | S1, S3 (3/62) | S1 with `threadPriority()` |
| `threadPriority` (instance) | S3 (6/62) | S2, S3 (3/62) | S2 with `start()` |
| `threadDictionary` | T8 | T8 (count) | A6 |
| `current`, `isMainThread`, the state properties | T1, T3 | A7 | A7 (Dispatch) |
| `NSThreadWillExit` | T20 | T21 | T30, T36 |
| `NSWillBecomeMultiThreaded`, `NSDidBecomeSingleThreaded` | N1 | N2 | N3, N4 |
| `Operation.QueuePriority`, `queuePriority` | E1 | E5 | Q5 |
| `QualityOfService`, the three `qualityOfService` | E1 | E6 | E6 |
| `executionBlocks` | B1 | B9, B10 (no block) | B11 (no block, finished) |
| `addBarrierBlock(_:)` | Q13, Q25 | Q26 | Q27 |
| `cancelAllOperations()` | Q10 | Q28 | Q29, Q30, Q27 |
| `OperationQueue.current` | Q2 | Q31 | Q25 |
| `description`, `debugDescription` of the seven classes | A1, A2 | A1 (no name) | G2 |
| `name` (queue) | Q18 | A3 | A2 |

## Not probed

Each case is left unobserved on purpose; the inputs that would settle it are named
(`nashi-implementer.md` R62).

- X1. `lock()` of an `NSLock` the thread already holds: D2 says it blocks for good, and a probe
  that blocks cannot end. It would be settled by a thread of the probe's own that is never
  joined, which no probe may leave behind; L4 bounds it with limits instead.
- X2. `unlock()` of an `NSLock` or `NSRecursiveLock` from a thread that does not hold it: D2
  calls it undefined. It would be settled by a worker that unlocks the probe's held lock and
  the probe's `try()` from a third thread afterwards. Nashi writes the message of D2 on
  standard error and leaves the lock held.
- X3. `wait()` and `wait(until:)` of an `NSCondition` that the caller has not locked (D9), and
  `signal()`/`broadcast()` without the lock: undefined by the pages. It would be settled by
  calling `wait(until: Date.distantPast)` unlocked and recording the result, with R64 handling
  if the process ends. Nashi's wait does not wait there, writes the message of D2 and returns
  `false`; `signal()` and `broadcast()` act the same with the lock or without it.
- X4. Waits with a limit that is NaN or infinite, `Thread.sleep(forTimeInterval:)` with NaN,
  infinity, or a long interval, and `sleep(until: Date.distantFuture)`: a call that may block
  for good cannot be bounded. A thread of the probe's own that is never joined would settle
  whether the NaN cases return. Nashi returns at once from a sleep of NaN, and
  `setThreadPriority(.nan)` returns `false` and changes nothing.
- X5. `NSWillBecomeMultiThreaded` (D25): it is posted at most once per process, and the
  oracle's host has become multithreaded before any probe runs. It would be settled by a
  process of one probe that starts no other thread before the probe registers an observer.
  N3 asks only that it is not posted a second time.
- X6. `NSDidBecomeSingleThreaded`: described as not implemented (D25); a probe could only
  record that it was not posted in some stretch of time, which says nothing.
- X7. `isMultiThreaded()` before any thread was started, for the reason of X5.
- X8. Whether the thread of `init(target:selector:object:)` releases its target and argument
  when it exits (D15): a weak reference read after the thread finished depends on when that
  thread's autorelease pool drains (`nashi-probe-author.md` R67). It would be settled by a target
  whose `deinit` signals the probe's condition, waited for with a bound.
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
- X18. What each class's `description` and `debugDescription` give beyond G2 was left out
  because the texts hold addresses; A1 and A2 now ask for them with the addresses masked.
  Still not probed: the texts of an operation or a queue that holds work, and of a thread
  that runs.
- X19. Whether a block read from `executionBlocks` can be called by hand: reading the element
  ended the process (P10), so the call is never reached.
- X20. The values below 16384 and the values above it that are not multiples of 4096 ended the
  process wherever one was run (P8, P11); T27's two probes ask for 20480 and 32768. Still not
  probed: the other multiples of 4096 above 16384 that are not multiples of 16384; they would be
  settled by the probe of 20480 with the value changed.
- X21. Whether `detachNewThreadSelector(_:toTarget:with:)` releases its target and argument
  when the thread ends (D56), for the reason of X8; and a selector that takes no argument or
  returns a value, which D56 excludes.
- X23. The text of a thread that runs, of a thread of Dispatch and of `Thread.main`: A2
  recorded `name = main` for an unstarted `Thread()` without a name, which Nashi writes for
  every thread whose name is `nil` or empty. It would be settled by A2's probe reading the
  description inside a running `Thread(block:)`, inside a block of Dispatch, and of
  `Thread.main`.
- X24. The name of a queue after `nil` was set: Q18 shows that it is not `nil` and holds no
  `0x`, not what it is. Nashi gives the empty string. It would be settled by Q18 recording the
  text.
- X25. Steps 4 and 5 of the priority scale, the inputs above 0.05 and below 0.1 (3.5/62 to
  5.5/62): the goldens of cycle 61 show that steps 0 to 3 are not returned from and step 6 is.
  These points are of the kind `nashi-probe-author.md` R68 names. A4's and A5's third lists asked
  them with ten threads against one limit. Three oracle runs disagreed, and both originals
  were quarantined and later discarded. Their grouped replacements have goldens for the
  observed steps outside step 4 and the unexpected-result flags at step 4 (see the public
  replacements below). S1 to S3 also asked them, one input on one thread per probe
  (cycle 63): step 5 is returned from; of step 4 four probes were quarantined, three runs not
  agreeing although each made one thread, and two had runs that agreed ("Observed", S). S4's
  form with a record of the return or of the start of the block was then asked for the four
  public inputs, and the three runs did not agree for any of them (S4, ADR-0059). By the
  closing paragraph of S, whether the call returns (or the block begins) at step 4 is decided
  by the host's scheduling and not by the API (R67); whether the unit can be finished with it
  is not for this memo to say (R68; PROMPT.md §3). What is unobserved, and stays here, is the
  rule: no source and no set of agreeing runs says that step 4 is always returned from or
  never.
  What the goldens of step 4 leave. Those of S4's form answer `false` ("Observed", S4): in no
  run did a call that returned give `false` or read another step, and they do not record
  whether the call returned. Two behaviors meet them: the call returns `true` and the thread
  reads 4/62, and the call does not return within the limit (through the property: the block
  does not begin). The first is what [Thm] describes of the call and what the rounding rule
  of the steps from 5 up gives; the second is what steps 0 to 3 showed. While the two probes
  of the common form at step 4 were in S4's form too, nothing told the two apart, R62 asked
  for the first, and Nashi took it in commit 4639989e (steps 0 to 3 stop, step 4 and above
  run; it had stopped step 4 as well from commit 0e1d9bd2 until then). Those two probes are
  in the common form again, and their goldens of three agreeing runs, which the oracle wrote
  again for that source (commit dc5dd4e2), record for 0.07 through the call that the body began and the
  call had not returned at the limit, and for 3.5/62 through the property that the block had
  not begun ("Observed", S). R62 chooses only where no golden decides, and here two do: of
  the two behaviors only the second meets them, and a rule stated by step, as
  `nashi-implementer.md` R10 requires (never by the two inputs), that meets every golden of step 4
  is that a thread at step 4 is not returned to within the limit, on both routes, as at steps 0
  to 3. That is a statement about what the gate compares, not about what the simulator always does:
  in other runs of the same question it returned (the quarantined probes). Nashi takes that rule
  again (steps 0 to 4 stop, step 5 and above run), as from commit 0e1d9bd2 until 4639989e.
  Should a later oracle run rewrite those two goldens otherwise, the two behaviors are both
  met again and the choice of R62 is the first.
  The inputs that would settle the rule are those of S4 with the return of the call
  recorded, on a host whose runs agree; the oracle's did not, twice, and the question is not
  put again (S4). The
  goldens of steps 0 to 3 record only that the call had not returned within the probe's 0.6 s
  limit, not that the thread never runs again; no probe within the one second of PROMPT.md
  §7.1 tells the two apart.
- X27. Whether a queue lets an operation go before or after its completion block runs, and
  so whether `operationCount` counts it and `waitUntilAllOperationsAreFinished()` waits for
  the block (D34, D45): Nashi lets it go first, so a completion block that waits for its own
  queue returns. It would be settled by a probe recording `operationCount` and
  `operations.contains(op)` inside the completion block of the only operation of a queue.
- X26. Which threads run the blocks of a `BlockOperation` beyond the first (D37, [G-Op]):
  B3 shows the first on the calling thread. Nashi runs the others on Dispatch's global queue at
  the same time and returns when all are done (B4). It would be settled by a probe recording
  `Thread.current === probe's thread` in each of three blocks.
- X22. The Objective-C side of the classes (the selectors of "What Nashi declares" sent from
  Objective-C code, a subclass written in Objective-C): a probe is Swift source and reaches
  the members by their Swift names only.
- X28. A service level whose raw value lies below -2 or above 40 and is not one of the far
  values E6 lists: E6's goldens hold every integer from -2 to 40 and the far samples, and the
  domain is every `Int`, which no set of probes records whole (`nashi-probe-author.md` R68). No page
  says what a level that is no case reads back as (D26). The far samples all read `default`, and
  the rule the code may hold is the one that assumes no further exception: outside -2 to 40
  every value reads `default` on an operation, a thread and a queue. It would be settled, for
  any one value, by E6's probes with that value added.
- X29. The instance property `threadPriority` set from another thread on a thread that
  already runs, and NaN set through the property before `start()`: every probe sets the
  property before `start()` (T13, A5, S2) or calls the class method inside the thread (T14,
  A4, S1), and X4 holds only the class method with NaN. The page of the property [Thm] says
  of it what D22 says of the scale, and nothing of when it may be set or of a value that
  is no number. The open answers for a running thread are that the property reads
  back the value as it was set while `Thread.threadPriority()` inside the thread is
  unchanged, that both read the value rounded to 62nds as after the class method (D22), or
  that the property reads back what it read before. It would be settled by a `Thread(block:)`
  that has reported that it runs and waits on the probe's condition: the probe sets
  `t.threadPriority = 0.75`, records `t.threadPriority` rounded to 6 places and lets the
  thread go on, which records `Thread.threadPriority()` rounded to 6 places. The input stays
  at 0.1 or above: below it a thread may not be returned to (D22, X25), and S4 says why
  that is not asked again. NaN through the property would be settled by S2's form with
  `.nan`, recording what the property reads before `start()` and nothing of whether the block
  begins. Until a golden says otherwise the choice of R62 is the one that adds no rule: a
  value set on a running thread is treated as the same value given to the class method on
  that thread would be, so that the two routes never give two answers for one value, and NaN
  through the property changes nothing, as X4 has it for the class method, so that the
  thread starts as one whose priority was never set. Set on the calling thread itself the
  property is the class method, the stop of X25 included. Set from another thread on a thread
  whose `start()` has returned and that has not finished, the value goes onto the scale as the class method puts it, and that thread runs
  on at every step, step 4 and below included: no source says a running thread stops, the
  stop of X25 rests on goldens the host's scheduler may decide (S4, `nashi-probe-author.md` R67),
  and stopping a thread from outside at a point it does not choose could leave a lock it holds
  taken for good.
- X30. One operation given twice in the array of `addOperations(_:waitUntilFinished:)`: D42
  has the call raise for any operation of the array that is in a queue, executes or has
  finished, and P7 records that `addOperation(_:)` of an operation waiting in the same queue
  ended the process. No page and no golden says whether the second occurrence counts as
  already in the queue. P7's precondition, as stated there, is met by the second occurrence
  once the first has been taken, so the choice of R62 is that the call ends as P7's does and
  the operation is never held twice. It would be settled by a probe of its own, handled as
  `nashi-probe-author.md` R64 says: a suspended queue of the probe's own, `addOperations([op, op],
  waitUntilFinished: false)` with one `BlockOperation`, and `operationCount` recorded after
  the call if it returns.

## Observed

Source: the public goldens of the oracle runs of cycle 55 and of cycle 61 (iOS 26.2), each
named in backquotes; `_other` after a name means that the golden of that name with the suffix
shows the same with other inputs. Where a documented statement and the simulator disagree the
simulator decides (PROMPT.md §3). The answers of the items of cycle 61 are under "Cycle 61" at the
end.

Where the simulator contradicts a documented statement:

- D50, Q1: `qualityOfService` of a new queue of one's own reads `default`, not `background`
  (`q1_defaults`).
- D21, T11: `stackSize` of `Thread.main` reads 524288, not [G-TM]'s 1 MiB
  (`t11_stacksize_main`).
- D29 with [G-Op], O6, O7: a second `start()` of a finished operation did not end the process
  and did not run `main()` again (`o6_start_twice_finished`, `o7_start_after_cancel_start`).
- D34 with [G-Op], O19: setting `completionBlock` on a finished operation did not end the
  process; the property reads back set and the block never runs
  (`o19_completion_after_finish`).
- D33, O4: `cancel()` of an operation in no queue leaves `isFinished` `false` (cancelled and
  ready); a later `start()` runs nothing and finishes it (`o4_cancel_unqueued`). The page of
  the class is right and the page of `cancel()` is not.
- D32, O15: an operation whose dependency was cancelled and not started is not ready; it
  becomes ready once the dependency's `start()` was called (`o15_cancelled_dependency`).
- D2, L9, L10: an extra `unlock()` of a free `NSLock` or `NSRecursiveLock` did not end the
  process, and `try()` afterwards is `true` (`l9_nslock_unlock_unlocked`,
  `l10_recursive_unlock_unlocked`).
- D20, T8: a value set in a thread's own dictionary inside the thread reads `nil` from the
  probe after the thread finished (`t8_dictionary_per_thread`, `_other`).

K, G:

- K1: the six classes without an initializer page are made with `()` (`k1_init_inherited`).
  K2: `try()` builds bare and in backquotes (`k2_try_bare`, `k2_try_backquoted`). K3: the
  property takes and returns a `DispatchQueue` (`k3_underlying_dispatchqueue`). K4: both
  `rawValue`s are `Int` (`k4_rawvalue_int`). K5: the deprecated members build
  (`k5_deprecated_members`).
- G1: for all seven classes an instance equals itself, two instances differ, and the hash of
  one instance is stable (`g1_equality_identity`). G2: `description` of each lock class holds
  the name set (`g2_lock_description_name`, `_other`).

L, W, C:

- L1: `name` of a new lock of each of the three classes is `nil`, reads back what was set,
  and is `nil` again after `nil` was set (`l1_name_nslock`, `_other`, `l1_name_recursive`,
  `l1_name_condition`).
- L2: `try()` gives `true`, `false`, `true` (`l2_try_free_held`).
- L3: `lock(before: .distantPast)` takes a free `NSLock` and a free `NSRecursiveLock`
  (`l3_before_past_nslock`, `l3_before_past_recursive`). L4: on the thread that holds an
  `NSLock` it is `false` for a past limit and for one 0.05 seconds ahead, and the lock stays
  held (`l4_before_self_held`, `_other`).
- L5: while another thread holds the lock, `try()` and both limits give `false`; `true` after
  its release (`l5_held_by_other`, `_other`). L6: a waiter in `lock(before:)` gets the lock
  when it is unlocked (`l6_waiter_released`).
- L7: the holder of an `NSRecursiveLock` gets `true` from `try()` and from `lock(before:
  .distantPast)` (`l7_recursive_one_thread`, `_other`). L8: taken three times, another thread
  gets it only after the third `unlock()` (`l8_recursive_count`).
- W1: the body's result is returned, the lock is held inside and free after
  (`w1_withlock_result`, `_other`). W2: the body's error is rethrown and the lock is free
  after (`w2_withlock_throws`). W3: on a held `NSRecursiveLock` the body runs, and one
  `unlock()` after it frees the lock (`w3_withlock_recursive_held`, `_other`). W4: on an
  `NSCondition` the body holds the condition's lock (`w4_withlock_condition`).
- C1: `wait(until: .distantPast)` is `false` and the caller holds the lock again
  (`c1_wait_past_returns_false`, `_other`). C2: a signal or broadcast without a waiter is not
  kept (`c2_signal_not_kept`). C3: a waiter signaled before its limit gets `true`
  (`c3_signal_before_limit`, `_other`). C4: `wait()` returns after `signal()`
  (`c4_wait_signal_loop`). C5: one `signal()` released one of two waiters, a second the other
  (`c5_signal_one_of_two`). C6: `broadcast()` released two and three waiters
  (`c6_broadcast_two`, `_other`). C7: an unsignaled `wait(until:)` is `false` and does not
  return before its limit (`c7_wait_limit_elapsed`).

T, N:

- T1: on the main thread `Thread.current` and `Thread.main` are one object, each stable
  across reads, and both `isMainThread` are `true` (`t1_identity_main`).
- T2: an unstarted thread, made with a block or with `init()`: the four state properties
  `false`, `name` `nil`, `stackSize` 524288, `qualityOfService` `default`, `threadPriority`
  0.5 (`t2_unstarted_block`, `t2_unstarted_init`).
- T3: the block runs once, on the thread object itself, not the main thread; `isExecuting`
  is `true` and `isFinished` `false` inside, the reverse after (`t3_start_block`).
- T5: a thread cancelled before `start()` does not run its block, and is finished and still
  cancelled after `start()` (`t5_cancel_before_start`). T6: `cancel()` from outside is seen
  inside as `isCancelled` (`t6_cancel_while_running`, `_other`).
- T7: the second `start()` ended the process (P9); the bounding probes show one run
  (`t7_start_finished`, `t7_start_twice_running`).
- T8: two reads of `threadDictionary` give one object; a new thread's dictionary is empty;
  inside the thread `Thread.current.threadDictionary` is the thread object's
  (`t8_dictionary_identity`); a key of the probe's thread is absent from another thread's
  dictionary, inside it and after it finished (`t8_dictionary_per_thread`, `_other`).
- T9: `name` set before `start()` is read inside, and a name set inside is read after the
  thread finished (`t9_name_thread`); `name` of `Thread.main` is the empty string, not `nil`
  (`t9_name_main`).
- T10: 1048576, 524288, 16384, 2097152, 65536 and 49152 read back as set on an unstarted
  thread (`t10_stacksize_set`, `_other`); 1048576 set inside a running thread reads back
  (`t10_stacksize_running`); 1000 and 0 ended the process (P8).
- T12: `qualityOfService` of `Thread.main` is `userInteractive` (`t12_qos_main`); `utility`
  set before `start()` reads back at once and inside the thread, and `background` reads back
  (`t12_qos_set`).
- T13: `threadPriority` set to 0.25 before `start()` reads back 0.25, and
  `Thread.threadPriority()` inside reads 0.258065; 0.75 gives 0.75 and 0.758065
  (`t13_priority_set`, `_other`).
- T14: `setThreadPriority(0.5)` is `true` and the priority then reads 0.5
  (`t14_set_priority`); with 2.0 it is `true` and reads 1.0 (`t14_set_priority_above_one`);
  with -1.0 the thread entered its body, and when the probe's limit of 0.6 seconds ran out the
  call had not returned and the thread had not finished (`t14_set_priority_negative`: the
  steps after the call are recorded as not reached, and its `priority` is the value the probe
  holds for "not read").
- T15: a detached block runs once on a thread that is neither the main thread nor the
  probe's, and `isMultiThreaded()` is `true` after (`t15_detach`, `_other`). T16: `true` after
  a started thread finished (`t16_multithreaded_after_thread`).
- T17: the target's method runs once on the thread object's own thread with the argument
  given, or `nil` (`t17_target_selector`, `t17_target_selector_nil`). T18: an overridden
  `main()` runs once on the new thread, `Thread.current` being the subclass instance
  (`t18_subclass_main`, `_other`).
- T19: `main()` called directly runs the block once on the calling thread and leaves
  `isExecuting` and `isFinished` `false` (`t19_main_direct`).
- T20: after `Thread.exit()` nothing more of the block runs; `NSThreadWillExit` is delivered
  once, on the exiting thread, with the thread as object and no user info; the thread is
  finished (`t20_exit_notification`). T21: a thread that returns from its block normally
  posts it once too (`t21_normal_return_notification`, `_other`).
- T22: the four sleeps return (`t22_sleep_returns`). T23: both call-stack arrays are
  non-empty and of equal length, and a deeper frame has more entries (`t23_callstack`).
- T24: from another thread, `Thread.main.isMainThread` is `true`, `Thread.main` is not
  `Thread.current`, and `Thread.isMainThread` is `false` (`t24_from_other_thread`, `_other`).
- N1: the raw values are `"NSThreadWillExitNotification"`,
  `"NSWillBecomeMultiThreadedNotification"` and `"NSDidBecomeSingleThreadedNotification"`
  (`n1_raw_values`).

E:

- E1: `userInteractive` 33, `userInitiated` 25, `utility` 17, `background` 9, `default` -1
  (`e1_qos_raw_values`); `veryLow` -8, `low` -4, `normal` 0, `high` 4, `veryHigh` 8
  (`e1_queuepriority_raw_values`).
- E2: `init(rawValue:)` gives each case back from its raw value, and for a raw value that is
  no case's it is not `nil` and keeps the value: -2, 0 and 34 for the service level, -9, -7,
  9, -18, 1 and 18 for the priority (`e2_qos_init_rawvalue`,
  `e2_queuepriority_init_rawvalue`, `_other`).
- E3: `queuePriority` set to the raw values -9, -7 and 9 reads back `veryLow` (-8), `low`
  (-4) and `veryHigh` (8), as D27 says (`e3_queuepriority_adjust`).
- E4: different cases hash differently and one case hashes the same twice (`e4_hashable`,
  `_other`).

O, B:

- O1: a new operation is ready, not executing, not finished, not cancelled, neither
  asynchronous nor concurrent, without dependencies or completion block, `queuePriority`
  `normal`, `qualityOfService` `default`, `name` `nil`, `threadPriority` 0.5 (`o1_defaults`).
- O2: after `start()` a plain operation is finished, not executing, not cancelled, and
  `isReady` is `true` (`o2_start_plain`). O3: an overridden `main()` runs once on the calling
  thread before `start()` returns, executing and not finished inside, the reverse after
  (`o3_subclass_start`); `OperationQueue.current` inside it, started by hand on the main
  thread, is the main queue (`o3_queue_current_inside`).
- O5: `cancel()` of a finished operation leaves `isCancelled` `false` (`o5_cancel_finished`).
- O8, O9: the calls ended the process (P3, P4); the bounding probes show the states one step
  short (`o8_start_unready`, `o9_start_reentrant`).
- O10: a dependency is listed and makes the receiver not ready; ready once it finished and
  still listed; gone after `removeDependency(_:)` (`o10_dependency_lifecycle`). O11: removing
  an unfinished dependency makes the receiver ready and startable
  (`o11_remove_unfinished_dependency`, `_other`). O12: a finished dependency is listed and
  leaves the receiver ready (`o12_add_finished_dependency`, `_other`). O13: `dependencies`
  keeps the order of adding, and the receiver is ready only when all have finished
  (`o13_two_dependencies`).
- O14: a cancelled operation with an unfinished dependency is ready and keeps its
  dependencies; `start()` then runs nothing and finishes it (`o14_cancel_with_dependency`,
  `_other`).
- O16: the completion block of an operation started by hand runs once, sees `isFinished`
  `true`, and the property is `nil` afterwards (`o16_completion_by_hand`). O17: it also runs
  once for an operation cancelled before `start()`, whose `main()` does not run
  (`o17_completion_cancelled`, `_other`). O18: a block set and then cleared does not run
  (`o18_completion_cleared`).
- O20: `waitUntilFinished()` returns at once for a finished operation and after the end of a
  queued one (`o20_wait_finished_returns`, `_other`, `o20_wait_cross_queue`).
- O21: `name`, `queuePriority` and `qualityOfService` read back what was set, `name` `nil`
  after `nil` (`o21_properties_roundtrip`). O22: `threadPriority` reads back 0.25 and 0.8
  (`o22_thread_priority`, `_other`).
- B1: the counts are 1, 2 and 3 as blocks are added, none has run, and the operation neither
  executes nor has finished (`b1_execution_blocks_count_call`, `_other`); the call of an
  element ended the process (P1). B2: without a block the count is 0 and `start()` finishes
  the operation (`b2_no_block`). B3: one block runs on the calling thread before `start()`
  returns (`b3_one_block_thread`). B4: three blocks have all run when `start()` returns, and
  the operation is finished (`b4_three_blocks_at_return`). B5: the count is kept after the
  operation finished (`b5_blocks_after_finish`, `_other`). B6: adding to a finished operation
  ended the process (P2; `b6_add_after_finish` one step short). B7: in a queue each of three
  blocks runs once and the completion block once, after all three
  (`b7_queue_with_completion`).

Q, M:

- Q1: `maxConcurrentOperationCount` equals `defaultMaxConcurrentOperationCount`, which is
  -1; not suspended, no operations, no underlying queue, `qualityOfService` `default`; `name`
  is not `nil`, holds `0x` and starts with `NSOperationQueue` (`q1_defaults`).
- Q2: a block runs once, off the main thread and off the caller's, with
  `OperationQueue.current` the queue; the queue is empty after (`q2_block_runs`). Q3: an
  operation runs once, is finished and not cancelled, and its completion block runs
  (`q3_operation_runs`, `_other`).
- Q4: with a count of 1, five blocks run in the order added (`q4_serial_order`). Q5: on a
  resumed queue of one at a time the operations run by priority, highest first
  (`q5_priority_order`). Q6: an operation that is not ready waits for its dependency whatever
  its priority (`q6_readiness_first`, `_other`). Q7: a dependency in a suspended second queue
  holds the operation back; resumed, the order is that of the dependencies
  (`q7_cross_queue_dependency`, `_other`).
- Q8: a suspended queue counts what is added and runs nothing until resumed
  (`q8_suspension`). Q9: `operations` holds the operations in the order added and is empty
  after they finished (`q9_operations_list`, `_other`).
- Q10: `cancelAllOperations()` on a suspended queue cancels all three at once and leaves the
  count at 3; resumed, none runs `main()`, all finish, the count is 0, and the three
  completion blocks run (`q10_cancel_all`). Q11: a cancelled operation among others does not
  run, the others do (`q11_cancel_one`, `_other`).
- Q12: with `true` all operations have finished at the return (`q12_add_operations_wait`);
  with `false` on a suspended queue the call returns, the count is that of the array, and
  nothing runs until resumed (`q12_add_operations_nowait`, `_other`).
- Q13: a barrier block is not counted by `operationCount` (3 after three operations and the
  barrier); it runs after the three earlier operations finished and before either later one
  starts (`q13_barrier`).
- Q14: waiting on an empty queue returns, suspended or not (`q14_wait_empty`).
- Q15: 4, 2 and 0 read back, and so does the default (`q15_max_count_roundtrip`, `_other`).
  Q16: -5 ended the process (P5); the default, -1, set after 1 reads back -1
  (`q16_max_count_negative`).
- Q17: with a count of 2 two operations run at once, with 3 three (`q17_concurrency_two`,
  `_other`).
- Q18: `name` reads back what was set; after `nil` it is not `nil` and holds no `0x`
  (`q18_name_roundtrip`, `_other`). The text it then holds was not recorded.
- Q19: `qualityOfService` of a queue reads back `utility`; an operation without a level of
  its own reads `default` inside it (`q19_qos_queue`).
- Q20: the dispatch queue set reads back, and the queue's blocks run on it
  (`q20_underlying_queue`, `_other`). Q21: set on a queue that holds an operation it ended the
  process (P6); set once the queue has drained it reads back (`q21_underlying_nonempty`).
- Q22: the three calls ended the process (P7; `q22_add_finished`, `q22_add_in_other_queue`,
  `q22_add_same_queue` one step short).
- Q23: `OperationQueue.current` on a thread of one's own is `nil` (`q23_current_on_thread`,
  `_other`). Q24: `waitUntilFinished()` returns once the queued operation ran
  (`q24_wait_until_finished`).
- M1: the main queue is one object; `maxConcurrentOperationCount` 1, `qualityOfService`
  `userInteractive`, `name` `"NSOperationQueue Main Queue"`, `underlyingQueue` the main
  dispatch queue (`m1_main_properties`). M2: its `qualityOfService` set to `background` still
  reads `userInteractive` (`m2_main_qos_set`).
- M3: `OperationQueue.current` in the probe's body on the main thread is the main queue, not
  `nil` (`m3_current_in_body`).
- M4: a block added to the main queue from the main thread has not run when
  `addOperation(_:)` returns; it runs when the loop is driven, on the main thread, with
  `OperationQueue.current` the main queue (`m4_main_block`). M5: blocks run in the order added
  (`m5_main_order`, `_other`). M6: a block added from another thread runs on the main thread
  (`m6_main_from_thread`).
- M7: the block did not run while the main loop ran in a mode of the probe's own, and ran in
  the default mode (`m7_main_modes`).

Cycle 61:

- T27: 20480 reads back 32768, and 32768 reads back as set (`t27_stacksize_20480`,
  `t27_stacksize_32768`); 8192, 12288 and 20000 ended the process (P11).
- T28: the target's method ran once, off the main thread and off the probe's, with the
  argument given, and `isMultiThreaded()` is `true` after (`t28_detach_selector`). T29: with
  `nil` it ran once and received `nil` (`t29_detach_selector_nil`). T30: the detached thread's
  `NSThreadWillExit` was delivered once, on the exiting thread (`t30_detach_selector_exit`).
- T31: on a thread of the probe's own both call-stack arrays are non-empty and of equal length
  (`t31_callstack_thread`). T32: every symbol is a non-empty string, and two reads in a row
  give equal counts (`t32_callstack_elements`).
- T33: a sleep of 0.05 seconds and a sleep until a date 0.05 seconds ahead each last until
  their limit (`t33_sleep_duration`). T34: a block on the main queue did not run during a sleep
  of the main thread and ran once the loop was driven (`t34_sleep_no_runloop`).
- T35: `Thread.exit()` in an overridden `main()` ends it there; the thread is finished, not
  executing, not cancelled (`t35_exit_subclass_main`). T36: two calls below the block nothing
  after the exit runs (`["block", "f", "g"]`), and each of two observers got the notification
  once (`t36_exit_nested`). T37: as the observer runs the thread is executing, not finished and
  not cancelled; it is finished afterwards (`t37_exit_state`).
- T38: `setThreadPriority(1.0)` is `true` and reads back 1.0 (`t38_set_priority_one`); with
  0.0 the thread entered the call and had not returned when the limit of 0.6 seconds ran out
  (`t38_set_priority_zero`). T40: the same with -0.5 (`t40_set_priority_negative_half`).
- T39: after `setThreadPriority(0.25)` the class method and the instance property both read
  0.258065, and the instance property reads it after the thread finished
  (`t39_priority_class_instance`).
- N2: each name equals, and hashes as, the name remade from its raw value, and the three
  differ (`n2_names_values`). N3: neither `NSWillBecomeMultiThreaded` nor
  `NSDidBecomeSingleThreaded` was delivered once a thread had been started before
  (`n3_not_posted_again`). N4: posted by hand, each reaches its own observers only (1 and 0,
  then 1 and 1) (`n4_ordinary_names`).
- E5: the raw values 1, 3, 5, 7, -1, -3, -5, 1000 and -1000 read back 0, 0, 4, 4, 0, 0, -4, 8
  and -8, as D27 says (`e5_queuepriority_between`). E6: a service level of raw value 20 or 0
  reads back `default` (-1) on an operation, a thread and a queue (`e6_qos_noncase`). Of every
  integer from -2 to 40, an operation and a queue keep the five cases and 5 and read `default`
  for every other; a thread keeps only the five cases, 5 included in its `default`
  (`e6_qos_noncase_operation`, `_queue`, `_thread`); each of the far values reads `default` on
  all three (`e6_qos_far_operation`, `_queue`, `_thread`). No page names the level 5.
- B9 to B11: `executionBlocks` of a `BlockOperation()` with no block is empty: `first` is nil,
  a for-in turns 0 times and a map gives 0 elements, before and after the operation finished
  (`b9_execution_blocks_first`, `b10_execution_blocks_iterate`,
  `b11_execution_block_finished`); reading an element of an array that holds a block ended the
  process (P10).
- Q25: `waitUntilAllOperationsAreFinished()`, called on a thread of the probe's own, returned
  while a barrier block on an empty queue was still running (the block saw the wait's flag
  within its 0.5 seconds: `wait_returned_while_barrier_ran` `true`), so the wait does not
  cover a barrier block; the block ran, off the main thread, with `OperationQueue.current` not
  the queue (`q25_barrier_empty`, oracle re-run after the probe change). The probe's earlier
  record `ran_at_wait_return` was a race, not a documented order: nothing ordered the
  barrier's thread against the return of the wait on an empty queue (`make check` of
  Foundation/RetiredRuleReference read `true`, the golden `false`), against "Making a race
  impossible, not unlikely" above; the block itself now forces the order (Q25 above). Q26: two barriers on a suspended empty queue are not counted, ran
  while the queue was suspended, in the order added (`q26_barriers_suspended`). Q27: a barrier
  behind two operations of a suspended queue never ran once `cancelAllOperations()` was called;
  neither operation ran `main()` and both are cancelled (`q27_barrier_cancel_all`).
- Q28: `cancelAllOperations()` on an empty queue returns, and a block added afterwards runs
  (`q28_cancel_all_empty`). Q29: called while the first of two operations runs, both are
  cancelled at once, the first still executes and sees itself cancelled, the second never runs
  `main()`, both finish, and both completion blocks run (`q29_cancel_all_running`). Q30: a
  cancelled operation whose dependency never finishes is finished by its queue without running
  (`q30_cancel_frees_dependency`). Q31: `OperationQueue.current` is `nil` in a block of
  Dispatch's global queue and in a block given directly to the underlying dispatch queue of an
  operation queue (`q31_current_dispatch`).
- A1: `<NSLock: 0x…>{name = nil}`, `{name = 'probe.lock'}` with the name set;
  `<NSRecursiveLock: 0x…>{recursion count = 0, name = nil}`; `<NSCondition: 0x…>{name =
  nil}`; `debugDescription` equals `description` for each (`a1_lock_description`).
- A2: `<NSOperation: 0x…>`, `<NSBlockOperation: 0x…>`, `<NSOperationQueue: 0x…>{name =
  'NSOperationQueue 0x…'}` and `{name = 'probe.queue'}` with the name set
  (`a2_description_operation_queue`); an unstarted `Thread()` gives `<NSThread: 0x…>{number =
  <n>, name = main}` without a name and `name = probe.thread` with it (`a2_description_thread`).
- A3: the default name of a queue is `NSOperationQueue 0x…` and holds the queue's own address
  (`a3_queue_default_name`).
- A4: with a thread per value, 0.0 and 0.05 had not returned within the limit; from 0.1 every
  call returned `true` and read a whole number of 62nds, `(p * 62).rounded()` with halves away
  from zero (0.1 read 6/62, 0.25 16/62, 0.26 16/62, 0.27 17/62) (`a4_priority_mapping`). Of the
  fine list, every value up to 0.05 and 2.5/62, that is steps 0 to 3, had not returned; 15.5,
  30.5, 31.5, 60.5 and 61.5 sixty-seconds read 16, 31, 32, 61 and 62 62nds
  (`a4_priority_mapping_fine`), and the same set through the instance property before
  `start()` gave the same (`a5_priority_instance_fine`). A5: set before `start()`, 0.1, 0.4, 0.6, 0.9 and
  1.0 read inside as 0.096774, 0.403226, 0.596774, 0.903226 and 1.0 (6, 25, 37, 56 and 62
  62nds); with 0.0 the block never reported (`a5_priority_instance_before_start`).
- A6: inside the thread its dictionary is the object kept before `start()` and holds the key;
  after the thread finished the kept object still holds 1 entry, while `t.threadDictionary` is
  a new, empty one (`a6_dictionary_life`).
- A7: on a thread of Dispatch, `Thread.current` is one object across reads, executing, not
  finished, not cancelled, not the main thread, named `""` (`a7_dispatch_thread`); `Thread.main`
  is executing, not finished, not cancelled (`a7_main_state`).

Source for S: the public goldens of the oracle run of cycle 63 (iOS 26.2).

- S3, the controls, agree with the older goldens: 3/62 had not returned through the call
  (`s3_set_priority_step3`) and the block never began through the property
  (`s3_instance_priority_step3`); 6/62 returned `true` and read 0.096774 through both
  (`s3_set_priority_step6`, `s3_instance_priority_step6`).
- Step 5 is returned from: through the call, 5/62 and 4.5/62 returned `true` and read 0.080645
  (5/62) and the thread finished (`s1_set_priority_step5`, `s1_set_priority_half_4_5`), and
  0.09 and 5.5/62 read 0.096774 (`s1_set_priority_0_09`, `s1_set_priority_half_5_5`); through
  the property the same four inputs began and read the same values
  (`s2_instance_priority_step5`, `s2_instance_priority_half_4_5`, `s2_instance_priority_0_09`,
  `s2_instance_priority_half_5_5`). So the halves round away from zero below step 6 as well.
- Step 4 has no answer: four of its probes (`s1_set_priority_step4`, `s1_set_priority_half_3_5`,
  `s2_instance_priority_step4`, `s2_instance_priority_0_07`) were quarantined, their three runs
  not reaching the same steps within the limit although each made one thread, so in some run
  of each the call returned or the block began and in another it had not. Two probes of the
  same form and the same step had runs that agreed on not having returned (0.07 through the
  call, 3.5/62 through the property); with the siblings disagreeing, that agreement is taken
  as chance, and step 4 as an input the host decides (S, R67). Their goldens (commit
  dd6f21ab) are goldens all the same: `s1_set_priority_0_07` recorded `entered` `true`,
  `returned`, `result`, `read_back` and `finished` `false` and `priority` -1.0, and
  `s2_instance_priority_half_3_5` recorded `entered`, `read_back` and `finished` `false` and
  `priority` -1.0. The two probes were rewritten in S4's form for one run (their goldens of
  commit 90ca9e56 then held `entered` `true` with `returned_otherwise` `false`, and
  `began_otherwise` `false`) and restored to the common form after the review of the third
  run (R48). Their source is again the one the goldens of dd6f21ab name, and the oracle
  wrote those goldens again for it in commit dc5dd4e2, with the same records as dd6f21ab.
- S4, the four public cases under their own names (cycle 63, commit 8892d724): 4/62 and
  3.5/62 through the call began their bodies and gave `returned_otherwise` `false`
  (`s4_set_priority_step4`, `s4_set_priority_half_3_5`), and 4/62 and 0.07 through the
  property gave `began_otherwise` `false` (`s4_instance_priority_step4`,
  `s4_instance_priority_0_07`). None of these goldens shows a call that returned `false` or a
  value other than step 4, and none shows that a value was read: a call that had not returned
  and a block that had not begun give the same `false`. (These cases were first asked by
  probes quarantined in the common form, rewritten in S4's form and discarded with their
  quarantine lines in commit 4e78c004, PROMPT.md §7.6 step 5; the names above ask them
  again.)
- S4 with the return recorded: after the review of the third run each of those four probes
  also recorded whether the call returned (`returned`) or the block began (`began`). The
  oracle's three runs of each did not agree, no golden was written for that source, and the
  four files are back at the source of the goldens above (ADR-0059). So for 4/62 and 3.5/62
  through the call and for 4/62 and 0.07 through the property the simulator returned from
  the call, or began the block, in some run and not in another. This is the second design in
  which the question had no single answer, and S4 does not ask it again.

## Ended the process

Source: the oracle run of cycle 55 of this area. Each public probe named below ended the oracle
host's process in every run, at the call named, so it has no golden for that call; the fault is
not in the probes' own code. Each probe was rewritten to stop one step short of the call or to
take the nearest other state, under its own name, and those rewritten probes bound the case
(R64). Nashi traps on the stated precondition and on nothing narrower or wider.

- P1. The expression `op.executionBlocks[1]()` on a `BlockOperation` made with one block and
  given a second with `addExecutionBlock(_:)`, neither started nor finished (B1,
  `b1_execution_blocks_count_call` in its first source). `count` of the same array had been
  read twice before it without harm. The subscript and the call were one expression with no
  record between them, so the run does not tell whether the read of the element or the call of
  the block ended the process. Precondition: none can be given; the case is X19 under "Not
  probed" (R64, R62), and B1's question whether a block read from the array can be called by
  hand stays open. Bounded only by: `b1_execution_blocks_count_call` (the counts, one step
  short), `b2_no_block` (an operation with no block) and `b5_blocks_after_finish` (the count of
  a finished operation); no public probe reads an element without calling it, reads `first`,
  or iterates the array.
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
  and was removed). Precondition: a value below 16384, the least that [G-TM] says may be asked
  for; both recorded cases meet it and no golden contradicts it. Bounded by:
  `t10_stacksize_set` (1048576, 524288 and 16384, accepted and read back as set),
  `t10_stacksize_set_other` (2097152, 65536 and 49152, likewise), `t10_stacksize_running`, and T2
  (the value of an unstarted thread, 524288). Between 1000 and 16384 no value was run: T10's
  8192 never ran (the first source ended at 1000 before it), so no golden shows a value between
  the two recorded cases and the least accepted one. A value at or above 16384 that is not a
  multiple of 4096, which D21's granularity alone does not say is refused, is X20 under "Not
  probed". The run of cycle 61 filled the gap: see P11.
- P9. `start()` a second time on a `Thread(block:)` that had finished (`t7_start_finished`), and
  on one whose block still waited (`t7_start_twice_running`). Precondition: the thread was started
  before, whatever its state since. Bounded by: the two probes, each one step short (finished and
  run once; begun, released, run once), and T3.

- P10. Reading an element of `executionBlocks` of a `BlockOperation` of two blocks, made with
  `init(block:)` and given a second with `addExecutionBlock(_:)`: through the subscript `[1]`
  and through `first` on one not started (B8, B9), through a for-in on one not started (B10),
  and through the subscript `[0]` on one started by hand that had finished (B11). Each probe had
  recorded what came before (the count 2, `isFinished` `true` for B11) and nothing after the
  read, so the call of a block was never reached. Precondition: an element of the array is read
  while the array holds at least one block, whatever the state of the operation; the recorded
  cases meet it and no golden contradicts it. Bounded by: `b1_execution_blocks_count_call` and
  `b5_blocks_after_finish` (the count of the same operations, one step short),
  `b2_no_block`, and the rewritten `b9_execution_blocks_first`,
  `b10_execution_blocks_iterate` and `b11_execution_block_finished` (`first`, a for-in and a
  map of the array of a `BlockOperation()` with no block, unstarted and finished). Whether one
  block alone fails the same way is reached only by analogy.
- P11. `stackSize = 8192`, `= 12288` and `= 20000`, each on a new unstarted `Thread(block:)`
  (T25, T26, T27); each probe recorded the value before the assignment and not the read back.
  Precondition: a value below 16384 (as P8), or a value that is not a multiple of the
  granularity D21 gives; the recorded cases meet it and no golden contradicts it. Whether that
  granularity is 4096, as D21 says, or 16384, of which every value read back as set so far is a
  multiple, is what `t27_stacksize_20480` asks. Bounded by: `t10_stacksize_set` (16384 accepted),
  `t10_stacksize_set_other` (49152 accepted), `t27_stacksize_20480`, `t27_stacksize_32768`, and
  T2 (the value before any assignment).

## Probes

519 probes: 423 public and 96 holdout (18.5%), under `conformance/probes/Foundation/Threading/`
and `conformance/holdout/Foundation/Threading/`. The bullets up to the last but five describe the
429 probes of the baseline unit (cycle 55); the next three bullets describe the 63 of cycle 61,
the next the 22 of cycle 63, and the last the 5 written after it for R26.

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
  (K3). Beside them, 35 compile probes are in the holdout (one in six of the 209), spread over the
  types in the proportion of their entries (9 of the protocol and the three lock classes, 7 of
  `Thread`, 1 of the notification names, 3 of each enumeration, 5 of `Operation`, 2 of
  `BlockOperation`, 5 of `OperationQueue`); each reaches the declaration of one entry whose public
  compile probe exists, through another form (a member of an instance, an assignment and a read,
  a closure, a key path from a contextual root, a generic requirement met by a value).
- Behavior probes: each name starts with the item it answers, and every item of "Unspecified"
  has at least one public probe with the inputs the item names that records the value telling
  its open answers apart (R59), except T4, which the item itself says is never recorded. Items
  with separate cases have a probe each: K2 for the bare and the backquoted spelling (the build
  of each settles the item), L1 per lock class, L3 for `NSLock` and `NSRecursiveLock`, T2 for
  `Thread(block:)` and `Thread()`, T7 for a finished and for a running thread, T8 for identity
  and for what each thread's dictionary holds, T9 for a thread of the probe and for
  `Thread.main`, T10 for an unstarted and a running thread, T14 per value (0.5, 2.0, -1.0), T12 for `Thread.main` and for a
  thread of the probe, T17 with an object and with `nil`, E1 and E2 per enumeration, O3 for the
  run and for `OperationQueue.current` inside `main()`, O20 for a finished operation and for the
  wait across two queues, Q12 for `true` and for `false`, and Q22 for an operation of another
  queue, a finished operation, and one already in the same queue. E2 and E3 compute their
  values that are no case's from the raw values read at run time and record them under a key of
  their own.
- Means of observation as applied: every probe that waits for another thread does so through a
  file-private class that holds its fields under an `NSCondition` of its own and waits on it at
  most 0.5 seconds (0.8 where the item's limit is longer, and one limit of 0.6 seconds shared by
  all the waits of a T14 probe) in steps of 0.02 seconds, the dates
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
- The holdout: 44 behavior probes of the 220 (20.0%), drawn group by group in about a fifth of
  each group's probes: B 2 of 11, C 3 of 13, E 2 of 10, G 1 of 4, K 1 of 7, L 4 of 21, M 2 of 10,
  O 8 of 38, Q 10 of 48, T 10 of 50, W 1 of 7, and none of N's one probe or of the items that may
  end the process. Each holdout probe observes the behavior of one public probe of the same item
  with other inputs (other limits, names, counts, orders of priorities, values, a second instance,
  a detached thread for one started with `start()`) and records nothing that no public probe
  records (R60); their names are kept out of this memo (R56). The draw of cycle 55 moved 40
  probes of the earlier holdout to `conformance/probes/Foundation/Threading/` with their source
  unchanged and moved none the other way.
- Whether a probe builds on Linux was not checked and did not shape any probe; the oracle's
  build decides the names and types, and the simulator the values.
- Cycle 61: 41 public and 12 holdout probes for the items marked "(cycle 61)" and the new entry.
  `compile_Thread_detachNewThreadSelector` binds the class method to a constant of its function
  type, and one holdout compile probe reaches the same declaration through a closure that calls
  it. Every item of cycle 61 has a public probe named after it with the inputs the item gives
  (R59): T27 two, named after the value (T25 and T26 none, their probes having ended the
  process, P11); T28 to T37 and T39 one each; T38 one
  for 0.0 and one for 1.0, and T40 one for -0.5, built as the probes of T14 with their shared
  limit of 0.6 seconds; N2, N3, N4, E5 and E6 one each; B9 to B11 one each, rewritten after P10
  to the operation with no block (B8 none); Q25 to Q31 one
  each; A1, A3, A4, A5 and A6 one each; A2 one for the operations and queues and one for the
  thread; A7 one for a thread of Dispatch and one for `Thread.main` (main). The probes of the
  items that may end the process (`t27_stacksize_20480`) and of T40 record each value before
  the call in question, and none of them is in the holdout.
  A4 gives each value a thread of its own, all started together under one limit of 0.6
  seconds, and records whether each call returned, so that a call that does not return leaves
  the others to be read. The texts of A1 to A3
  are recorded with every `0x` and the hexadecimal digits after it replaced by `0x<addr>`,
  done character by character in the probe; A2's thread texts then have every run of ASCII
  digits replaced by `<n>`, as the item says, the `0` of `0x<addr>` included.
- Asked again after the fixer's run of cycle 61 (R68, R59): E6 a probe per class over every
  integer from -2 to 40 and another per class over the far values
  (`e6_qos_noncase_operation`, `_thread`, `_queue`, `e6_qos_far_operation`, `_thread`,
  `_queue`); A4 `a4_priority_mapping` rewritten to a thread per value and
  `a4_priority_mapping_fine` for the points near the first step and at halves of a step; A5
  `a5_priority_instance_fine` for the same points through the instance property. All nine are
  public. Asked after the second review (R68): A4 `a4_priority_mapping_gap` and A5
  `a5_priority_instance_gap` for the inputs between step 3 and step 6, both public and both
  quarantined (three runs did not agree; no golden). The far values are apart from the near ones so that a value that ends the process
  leaves the range of -2 to 40 recorded.
- The holdout of cycle 61: 11 behavior probes of 51 (21.6%) and 1 compile probe of 2: T 5 of
  21, N 1 of 4, E 2 of 4, Q 2 of 9, A 1 of 10, B none of 3. Each observes the behavior of the
  public probe of its item with other inputs (another argument object, a detached thread for
  one started with `start()`, another interval, one level deeper, another priority, the other
  order of posting, other raw values, three barriers for two, a second call, two keys for one)
  and records only keys that public probe records (R60).
- Cycle 63 and after: 22 behavior probes for S, 18 public and 4 holdout (18.2%), each built as
  T14's and T40's (one `Thread(block:)`, the only thread, queue or timer of the probe's own; one
  limit of 0.6 seconds shared by all its waits, in steps of 0.02 seconds; a thread that has not
  returned is left behind). The fractions are written as the division of two `Double` literals.
  - S1 and S2 in the common form, the inputs not of step 4 and two of step 4: the probes of S1
    (`s1_set_priority_*`) record `entered`, `returned`, `result`, `read_back`, `priority` and
    `finished`; those of S2 (`s2_instance_priority_*`) set `threadPriority` before `start()` and
    record `entered`, `read_back`, `priority` and `finished`. Public for both routes (R59):
    `step5` (5/62), `half_4_5`, `0_09` and `half_5_5`; of step 4, `s1_set_priority_0_07` and
    `s2_instance_priority_half_3_5`, restored to this form after the review of the third run
    (their rewrite in af4b8204 had dropped what they recorded, R48). S3 has `s3_set_priority_step3`,
    `s3_set_priority_step6`, `s3_instance_priority_step3` and `s3_instance_priority_step6`, all
    public.
  - S4, the cases of step 4 in S4's form: through the call `s4_set_priority_step4` (4/62) and
    `s4_set_priority_half_3_5` (3.5/62) record `entered` and `returned_otherwise`; through
    the property `s4_instance_priority_step4` (4/62) and `s4_instance_priority_0_07` (0.07)
    record `began_otherwise`; all four public, and none records whether the call returned or
    the block began (S4: the records `returned` and `began` added after the review of the
    third run were taken back, ADR-0059). The input 0.06 is asked through
    each route by a holdout probe. The new public probes ask again, under new names and with the
    source of af4b8204, the four public cases whose probes were discarded in 4e78c004, and the
    holdout likewise asks again under a new name its case discarded there; the two older public
    names that remain kept their goldens.
  - The holdout holds four probes of S, two of each route, each with an input of S1's list that
    is neither an exact step nor a half. Each records only the keys the public probes of its
    step and route record, and those public probes observe the same behavior with other inputs
    (R60): for step 4 through the call `s4_set_priority_step4` and
    `s4_set_priority_half_3_5`; for step 4 through the property `s4_instance_priority_step4`
    and `s4_instance_priority_0_07`; for step 5 through the call
    `s1_set_priority_step5` and `s1_set_priority_half_4_5`; for step 5 through the property
    `s2_instance_priority_step5` and `s2_instance_priority_half_4_5`. Their names are kept out of
    this memo (R56).
  - The quarantined `a4_priority_mapping_gap` and `a5_priority_instance_gap` were discarded.
    Their replacements, `a4_priority_mapping_observed_steps` and
    `a5_priority_instance_observed_steps`, group the same ten inputs on each route under
    one 0.6-second deadline. For the six inputs outside step 4, each records the observed
    priority in whole steps or null when there was no read. For the four step-4 inputs,
    each records only S4's unexpected-result flag for that route. Three simulator runs
    agreed for each replacement. Both goldens record steps `[5, 5, 5, 6, 6, 6]` for
    `[4.5/62, 5/62, 0.08, 5.5/62, 0.09, 6/62]`. Both record
    `[false, false, false, false]` for `[3.5/62, 0.06, 4/62, 0.07]`.
    A false flag also covers reaching the deadline without a read (S4).
- After cycle 63, for R26 (at least three probes per symbol): `init(target:selector:object:)`,
  `isAsynchronous`, `isConcurrent` and the `name` of an operation had fewer than three public
  behavior probes. Four public probes of items already listed, with the documented behavior of
  D14, D30 and O21 and nothing the items leave open: `t17_target_selector_state` (the states
  of the thread and `isMainThread` inside the target's method and after it, with `object:
  nil`), `o1_flags_after_run` (the two flags of an `Operation()` after `start()`, and of a
  cancelled one before and after `start()`), `q2_operation_flags_inside` (the two flags,
  `isExecuting` and `isFinished` inside `main()` of a subclass a queue of the probe's own runs,
  and the flags after), and `o21_name_in_queue` (the name listed by a suspended queue, read
  inside `main()` and after the run). One holdout probe of O1 observes what
  `o1_flags_after_run` records, with a `BlockOperation` of one block in place of
  `Operation()`, and records only its keys (R60). Over the area the holdout is 96 of 519: 36
  compile probes of 211 and 60 behavior probes of 308.

## For the implementer

Not a statement about Apple's behavior.

- The code is in `Sources/Foundation/Threading/` and the area is listed in
  `conformance/TARGET_AREAS.txt`. `ThreadingSupport.m` adds the `description` of the locks, of
  `Thread` and of `OperationQueue`, the frames of `backtrace(3)` and the array of
  `executionBlocks`; the tests of what no probe sees are
  `Sources/Foundation/Bridge/Tests/ThreadingTests.swift` with the program
  `Sources/Foundation/Threading/Tests/Programs/Threads`.
- The locks keep their holder and count under a mutex of the C library; `NSCondition` waits on
  a condition variable of its own. Threads are threads of the C library; `Thread.exit()` ends
  one with `pthread_exit` after the notification. Operations and queues share one recursive
  lock; queues run operations through Dispatch (the underlying queue when one is set), and the
  main queue through `RunLoop.main.perform(_:)`, that is in the common modes (D52, M4 to M7),
  without changing `Sources/Foundation/RunLoop/`.
- Each call of "Ended the process" traps on its stated precondition with the member's name.
- M1's record of `underlyingQueue === DispatchQueue.main` failed on the target in cycle 61
  because the overlay of Dispatch built for the target made a new `DispatchQueue` object for
  `DispatchQueue.main` at every read. `M4/dispatch-main-identity` (main `1f5370a5`) changed the
  overlay so that `DispatchQueue.main` is one object, and in the run of cycle 63 `make conform
  FILTER=Foundation/Threading` passed `m1_main_properties`.
- Nashi has no key-value observing, by which an operation that finishes after its `start()`
  returns (the asynchronous pattern of [Op], D30) tells its queue and its waiters. In its place
  a queue whose operation's `isFinished` reads false when `start()` returns keeps the operation
  and its place among the running ones, and a thread of Dispatch reads `isFinished` again at
  every change of an operation or queue and at least every hundredth of a second until it reads
  true; `waitUntilFinished()` reads it the same way. An operation in a queue that finishes by a
  call of the base `start()` from elsewhere leaves the queue then (D38, D45), and one the queue
  ran leaves it before its completion block runs (X27).
- E6: an operation and a queue keep the five cases and the raw value 5, a thread only the five
  cases, and every other value reads `default`, as the goldens of every integer from -2 to 40
  and of the far values show; the values beyond -2 to 40 other than the far samples are
  unrecorded, and the code reads them like the far samples.
- X28 to X30 as the code holds them (run of cycle 66): every level other than the five cases,
  and 5 on an operation and a queue, reads `default` (`isCase`, `isOperationLevel` in
  `Thread.swift`); the setter of `threadPriority` ignores NaN, keeps a value set before
  `start()` as set, calls the class method when the thread is the caller, and puts a value set
  on another running thread onto the scale; `addOperations(_:waitUntilFinished:)` and
  `addOperation(_:)` trap, each with its own name, before anything is added, on an operation
  of P7's precondition and on one given twice in the same call. The program `Threads` checks
  each.
- The choices R62 asks for are X2 to X4 and X23 to X30 under "Not probed". Of the
  priority scale, the goldens show steps 0 to 3 not returned from within the limit and step 5
  and above returned from (S1 to S3: `s3_set_priority_step3`, `s1_set_priority_step5`,
  `s2_instance_priority_step5`). Of step 4 the goldens of S4's form ("Observed", S4) are met
  by a call that returns `true` and reads 4/62 as well as by one that does not return within
  the limit. The two probes of the common form at step 4 (`s1_set_priority_0_07`,
  `s2_instance_priority_half_3_5`) have goldens again (commit dc5dd4e2) that record that the
  call had not returned and the block had not begun, which a code that runs step 4 fails, so
  the code takes the rule by step of commit 0e1d9bd2 again, in place of the choice of commit
  4639989e: steps 0 to 4 are not returned to within the limit on either route, step 5 and
  above are (X25). The checks of the program `Threads` that 0.07 is not returned from and
  that a thread set to 3.5/62 never begins follow the code. No branch
  on 0.07 or 3.5/62 themselves (R10).
