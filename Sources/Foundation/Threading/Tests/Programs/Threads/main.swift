// SPDX-License-Identifier: Apache-2.0
// The program Threads: what the probes of Foundation/Threading cannot observe of the locks,
// threads, operations and queues on the Nashi target (docs/spec/Foundation/Threading.md): mutual
// exclusion under load, an unlock by a thread that does not hold the lock, the rules the code
// takes between and beyond the recorded values (the priority scale, the stack size, the queue
// priority), and the calls that end the process. Without an argument it prints one line for
// every check that fails and, last, the number of checks made, which the test states. With an
// argument it reaches the call the argument names and must not come back.

import Foundation

nonisolated(unsafe) var checks = 0

func check(_ holds: Bool, _ what: String, line: Int = #line) {
    checks += 1
    if !holds {
        print("main.swift:\(line): \(what)")
    }
}

/// What threads tell each other, behind a mutex of the C library, so that no class under test
/// guards it.
final class Shared: @unchecked Sendable {
    private let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    private var numbers: [String: Double] = [:]
    private var lists: [String: [String]] = [:]

    init() {
        pthread_mutex_init(mutex, nil)
    }

    subscript(name: String) -> Double {
        get { locked { numbers[name] ?? 0 } }
        set { locked { numbers[name] = newValue } }
    }

    func add(_ amount: Double, to name: String) {
        locked { numbers[name] = (numbers[name] ?? 0) + amount }
    }

    func append(_ item: String, to name: String) {
        locked { lists[name, default: []].append(item) }
    }

    func list(_ name: String) -> [String] {
        locked { lists[name] ?? [] }
    }

    private func locked<T>(_ body: () -> T) -> T {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        return body()
    }

    /// Waits, at most ten seconds, until `holds` is true.
    func wait(_ holds: () -> Bool) -> Bool {
        for _ in 0..<10_000 {
            if holds() {
                return true
            }
            usleep(1000)
        }
        return holds()
    }
}

final class Plain: Operation, @unchecked Sendable {}

/// An operation that keeps its own state and finishes within `start()` without the base class.
final class OwnState: Operation, @unchecked Sendable {
    let done = Shared()
    override var isFinished: Bool { done["finished"] == 1 }
    override func start() {
        done["finished"] = 1
    }
}

/// The asynchronous pattern of the Operation page: `start()` returns before the work is done.
final class Later: Operation, @unchecked Sendable {
    let done = Shared()
    override var isAsynchronous: Bool { true }
    override var isExecuting: Bool { done["started"] == 1 && done["finished"] == 0 }
    override var isFinished: Bool { done["finished"] == 1 }
    override func start() {
        done["started"] = 1
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.2) { self.done["finished"] = 1 }
    }
}

if CommandLine.arguments.count > 1 {
    switch CommandLine.arguments[1] {
    case "unlock-not-held":
        let lock = NSLock()
        lock.lock()
        let shared = Shared()
        Thread.detachNewThread {
            lock.unlock()
            shared["tried"] = lock.try() ? 2 : 1
        }
        _ = shared.wait { shared["tried"] != 0 }
        print("held by the other:", shared["tried"] == 1)
        exit(0)
    case "start-twice":
        let thread = Thread {}
        thread.start()
        thread.start()
    case "stack-size-small":
        Thread().stackSize = 12_288
    case "stack-size-odd":
        Thread().stackSize = 20_000
    case "max-count":
        OperationQueue().maxConcurrentOperationCount = -2
    case "underlying-nonempty":
        let queue = OperationQueue()
        queue.isSuspended = true
        queue.addOperation {}
        let dispatch = DispatchQueue(label: "nonempty")
        queue.underlyingQueue = dispatch
        withExtendedLifetime(dispatch) {}
    case "add-finished":
        let op = Operation()
        op.start()
        OperationQueue().addOperation(op)
    case "add-twice":
        let queue = OperationQueue()
        queue.isSuspended = true
        let op = Operation()
        queue.addOperation(op)
        OperationQueue().addOperation(op)
    case "add-same-in-array":
        let queue = OperationQueue()
        queue.isSuspended = true
        let op = Operation()
        queue.addOperations([op, op], waitUntilFinished: false)
    case "add-queued-in-array":
        let queue = OperationQueue()
        queue.isSuspended = true
        let op = Operation()
        queue.addOperation(op)
        OperationQueue().addOperations([Operation(), op], waitUntilFinished: false)
    case "block-after-finish":
        let op = BlockOperation {}
        op.start()
        op.addExecutionBlock {}
    case "start-unready":
        let op = Plain()
        op.addDependency(Operation())
        op.start()
    case "later-in-queue":
        let queue = OperationQueue()
        queue.maxConcurrentOperationCount = 1
        let first = Later()
        let second = Later()
        queue.addOperations([first, second], waitUntilFinished: false)
        usleep(100_000)
        print("while the first runs:", first.isExecuting, second.isExecuting, queue.operationCount)
        queue.waitUntilAllOperationsAreFinished()
        print("after:", first.isFinished, second.isFinished, queue.operationCount)
    case "later-wait":
        let op = Later()
        op.start()
        op.waitUntilFinished()
        print("finished:", op.isFinished)
    case "own-state-wait":
        let op = OwnState()
        DispatchQueue.global().asyncAfter(deadline: .now() + 0.05) { op.start() }
        op.waitUntilFinished()
        print("finished:", op.isFinished)
    case "started-in-queue":
        let queue = OperationQueue()
        queue.isSuspended = true
        let op = BlockOperation {}
        queue.addOperation(op)
        op.start()
        print("count:", queue.operationCount)
        queue.isSuspended = false
        queue.waitUntilAllOperationsAreFinished()
        print("finished:", op.isFinished)
    case "execution-block-read":
        let op = BlockOperation {}
        _ = op.executionBlocks[0]
    default:
        break
    }
    print("returned from", CommandLine.arguments[1])
    exit(0)
}

// MARK: - Locks

do {
    let shared = Shared()
    let lock = NSLock()
    final class Counter: @unchecked Sendable { var value = 0 }
    let total = Counter()
    for _ in 0..<4 {
        Thread.detachNewThread {
            for _ in 0..<2000 {
                lock.lock()
                total.value += 1
                lock.unlock()
            }
            shared.add(1, to: "done")
        }
    }
    check(shared.wait { shared["done"] == 4 }, "four threads end")
    check(lock.withLock { total.value } == 8000, "an NSLock keeps four threads apart")

    let recursive = NSRecursiveLock()
    recursive.lock()
    recursive.lock()
    check(recursive.description.hasSuffix("{recursion count = 2, name = nil}"), "the recursion count is described: \(recursive.description)")
    Thread.detachNewThread { shared["other"] = recursive.try() ? 2 : 1 }
    check(shared.wait { shared["other"] != 0 } && shared["other"] == 1, "another thread does not take a recursive lock held twice")
    recursive.unlock()
    recursive.unlock()
    check(recursive.description.hasSuffix("{recursion count = 0, name = nil}"), "a free recursive lock counts 0")

    struct Failure: Error {}
    do {
        try lock.withLock { throw Failure() }
        check(false, "withLock rethrows")
    } catch {
        check(lock.try(), "withLock gives the lock up when the body throws")
        lock.unlock()
    }

    let condition = NSCondition()
    condition.lock()
    let before = Date()
    check(!condition.wait(until: Date(timeIntervalSinceNow: 0.05)), "an unsignaled wait reaches its limit")
    check(Date().timeIntervalSince(before) >= 0.05, "the wait lasts until its limit")
    Thread.detachNewThread {
        condition.lock()
        shared["condition taken"] = 1
        condition.unlock()
    }
    usleep(50_000)
    check(shared["condition taken"] == 0, "the waiter holds the lock again after its wait")
    condition.unlock()
    check(shared.wait { shared["condition taken"] == 1 }, "the other thread takes it once it is unlocked")

    condition.name = "c"
    check(condition.debugDescription == condition.description && condition.description.hasSuffix("{name = 'c'}"),
          "a condition is described with its name, and debugDescription says the same")
}

// MARK: - Threads

do {
    let shared = Shared()
    check(Thread.current === Thread.main && Thread.main.isMainThread && Thread.main.name == "", "the main thread")
    check(Thread.main.description.hasSuffix("{number = 1, name = main}"), "the main thread is number 1: \(Thread.main.description)")

    // The priority scale between and beyond the values of T13, T39 and A5.
    let values: [Double] = [0.1, 0.15, 0.25, 0.5, 0.75, 1.0, 3.0]
    Thread.detachNewThread {
        for value in values {
            _ = Thread.setThreadPriority(value)
            shared.append(String(Thread.threadPriority()), to: "priorities")
        }
        let before = Thread.threadPriority()
        let refused = !Thread.setThreadPriority(.nan)
        shared["nan"] = refused && Thread.threadPriority() == before ? 1 : 2
    }
    check(shared.wait { shared["nan"] != 0 }, "the priorities are set")
    let expected = [6.0, 9.0, 16.0, 31.0, 47.0, 62.0, 62.0].map { String($0 / 62) }
    check(shared.list("priorities") == expected, "a priority goes onto 62 steps: \(shared.list("priorities"))")
    check(shared["nan"] == 1, "a priority that is no number is refused and changes nothing")

    Thread.detachNewThread {
        shared["entered"] = 1
        _ = Thread.setThreadPriority(0.05)
        shared["returned"] = 1
    }
    _ = shared.wait { shared["entered"] == 1 }
    usleep(200_000)
    check(shared["returned"] == 0, "a priority on step 3 is not returned from")

    // Steps 4 and 5 (S1 to S3, X25): 0.07 and the half 3.5/62 are step 4 and are not returned
    // from, 4.5/62 rounds up to step 5, which returns; through the property, 3.5/62 (step 4) and
    // 2.5/62 (step 3) never begin, while step 5 begins and reads 5/62.
    Thread.detachNewThread {
        shared["entered4"] = 1
        _ = Thread.setThreadPriority(0.07)
        shared["returned4"] = 1
    }
    Thread.detachNewThread {
        let result = Thread.setThreadPriority(4.5 / 62.0)
        shared.append(String(result), to: "step5")
        shared.append(String(Thread.threadPriority()), to: "step5")
    }
    Thread.detachNewThread {
        shared["enteredHalf4"] = 1
        _ = Thread.setThreadPriority(3.5 / 62.0)
        shared["returnedHalf4"] = 1
    }
    let stoppedByProperty = Thread { shared["began4"] = 1 }
    stoppedByProperty.threadPriority = 3.5 / 62.0
    stoppedByProperty.start()
    let stoppedOnStep3 = Thread { shared["began3"] = 1 }
    stoppedOnStep3.threadPriority = 2.5 / 62.0
    stoppedOnStep3.start()
    let runByProperty = Thread { shared.append(String(Thread.threadPriority()), to: "property5") }
    runByProperty.threadPriority = 5.0 / 62.0
    runByProperty.start()
    check(shared.wait { shared.list("step5").count == 2 && shared.list("property5").count == 1 }, "the threads on step 5 report")
    check(shared.list("step5") == ["true", String(5.0 / 62)], "a priority that rounds to step 5 returns true and reads 5/62: \(shared.list("step5"))")
    check(shared.list("property5") == [String(5.0 / 62)], "a thread set to step 5 runs and reads 5/62: \(shared.list("property5"))")
    _ = shared.wait { shared["entered4"] == 1 && shared["enteredHalf4"] == 1 }
    usleep(200_000)
    check(shared["entered4"] == 1 && shared["returned4"] == 0, "a priority on step 4 is not returned from")
    check(shared["enteredHalf4"] == 1 && shared["returnedHalf4"] == 0, "a priority on the half below step 4 is not returned from")
    check(shared["began3"] == 0 && !stoppedOnStep3.isFinished, "a thread set to the half below step 3 never begins")
    check(shared["began4"] == 0 && !stoppedByProperty.isFinished, "a thread set to the half below step 4 never begins")

    // The property on a running thread (X29): set from another thread it goes onto the scale and
    // the thread runs on, whatever the step; set on the calling thread it is the class method;
    // a value that is no number changes nothing, before `start()` and after.
    let running = Thread {
        shared["running"] = 1
        _ = shared.wait { shared["setFromMain"] == 2 }
        shared.append(String(Thread.threadPriority()), to: "fromMain")
        Thread.current.threadPriority = 0.25
        shared.append(String(Thread.threadPriority()), to: "fromMain")
        Thread.current.threadPriority = .nan
        shared.append(String(Thread.threadPriority()), to: "fromMain")
        shared["fromMainDone"] = 1
    }
    running.start()
    check(shared.wait { shared["running"] == 1 }, "the running thread reports")
    running.threadPriority = 0.75
    let setOnRunning = running.threadPriority
    running.threadPriority = .nan
    let nanOnRunning = running.threadPriority
    running.threadPriority = 0.0
    let zeroOnRunning = running.threadPriority
    running.threadPriority = 0.75
    shared["setFromMain"] = 2
    check(shared.wait { shared["fromMainDone"] == 1 }, "a running thread set from another thread runs on")
    check(setOnRunning == 47.0 / 62 && nanOnRunning == 47.0 / 62 && zeroOnRunning == 0, "a running thread's property goes onto the scale: \(setOnRunning) \(nanOnRunning) \(zeroOnRunning)")
    check(shared.list("fromMain") == [47.0, 16.0, 16.0].map { String($0 / 62) }, "the property on the thread itself is the class method: \(shared.list("fromMain"))")

    // Set from another thread at once after `start()`, before the new thread has begun: the
    // same answer as on a thread that reported that it runs.
    let setAtStart = Thread {
        _ = shared.wait { shared["setAtStart"] == 1 }
        shared.append(String(Thread.threadPriority()), to: "atStart")
    }
    setAtStart.start()
    setAtStart.threadPriority = 0.0
    let zeroAtStart = setAtStart.threadPriority
    shared["setAtStart"] = 1
    check(shared.wait { shared.list("atStart").count == 1 }, "a thread set to 0 at once after start() runs on")
    check(zeroAtStart == 0 && shared.list("atStart") == [String(0.0)], "and reads 0 inside and out: \(zeroAtStart) \(shared.list("atStart"))")
    var lostAtStart: [Double] = []
    for _ in 0..<50 {
        let raced = Thread {}
        raced.start()
        raced.threadPriority = 0.75
        let read = raced.threadPriority
        if !(read == 47.0 / 62 || (read == 0.75 && raced.isFinished)) {
            lostAtStart.append(read)
        }
    }
    check(lostAtStart.isEmpty, "a value set at once after start() is not lost: \(lostAtStart)")

    let stoppedBySelf = Thread {
        shared["enteredSelf0"] = 1
        Thread.current.threadPriority = 0.0
        shared["returnedSelf0"] = 1
    }
    stoppedBySelf.start()
    let unsetByNaN = Thread { shared.append(String(Thread.threadPriority()), to: "nanBeforeStart") }
    unsetByNaN.threadPriority = 0.25
    unsetByNaN.threadPriority = .nan
    let keptBeforeStart = unsetByNaN.threadPriority
    unsetByNaN.start()
    check(keptBeforeStart == 0.25, "a priority that is no number set before start() changes nothing: \(keptBeforeStart)")
    check(shared.wait { shared.list("nanBeforeStart").count == 1 }, "a thread whose property was given no number starts")
    check(shared.list("nanBeforeStart") == [String(16.0 / 62)], "and runs on the step of the value before: \(shared.list("nanBeforeStart"))")
    _ = shared.wait { shared["enteredSelf0"] == 1 }
    usleep(200_000)
    check(shared["enteredSelf0"] == 1 && shared["returnedSelf0"] == 0, "the property set to 0 on the thread itself is not returned from")

    // Thread.exit() posts once, ends the block and drops the dictionary.
    let thread = Thread {
        Thread.current.threadDictionary["k"] = NSNumber(value: 1)
        shared.append("before", to: "exit")
        Thread.exit()
        shared.append("after", to: "exit")
    }
    let token = NotificationCenter.default.addObserver(forName: .NSThreadWillExit, object: thread, queue: nil) { _ in
        shared.append(thread.isExecuting && !thread.isFinished && Thread.current === thread ? "posted" : "posted wrongly", to: "exit")
    }
    thread.start()
    check(shared.wait { thread.isFinished }, "an exited thread finishes")
    NotificationCenter.default.removeObserver(token)
    check(shared.list("exit") == ["before", "posted"], "exit posts on the thread and runs nothing after: \(shared.list("exit"))")
    check(thread.threadDictionary.count == 0, "a finished thread's dictionary is a new one")

    let sized = Thread()
    sized.stackSize = 20_480
    check(sized.stackSize == 32_768, "a stack size is rounded up to 16384")
    sized.stackSize = 4_096 * 13
    check(sized.stackSize == 65_536, "53248 is rounded up to 65536")
    sized.qualityOfService = QualityOfService(rawValue: 20)!
    let twenty = sized.qualityOfService
    sized.qualityOfService = QualityOfService(rawValue: 5)!
    check(twenty == .default && sized.qualityOfService == .default, "a level that is no case's, 5 included, is the default")
    for raw in [-3, 42, 69, 133, -1_000, Int.min, Int.max] {
        let level = QualityOfService(rawValue: raw)!
        sized.qualityOfService = level
        let op = Operation()
        op.qualityOfService = level
        let queue = OperationQueue()
        queue.qualityOfService = level
        check(sized.qualityOfService == .default && op.qualityOfService == .default && queue.qualityOfService == .default, "the level \(raw) reads default on a thread, an operation and a queue (X28)")
    }
    sized.name = "n"
    check(sized.description.contains(", name = n}"), "a named thread is described with its name")
}

// MARK: - Operations and queues

do {
    let shared = Shared()
    let op = Operation()
    op.qualityOfService = QualityOfService(rawValue: 5)!
    let five = op.qualityOfService.rawValue
    op.qualityOfService = QualityOfService(rawValue: 6)!
    let leveled = OperationQueue()
    leveled.qualityOfService = QualityOfService(rawValue: 5)!
    check(five == 5 && op.qualityOfService == .default && leveled.qualityOfService.rawValue == 5, "an operation and a queue keep the level 5 and no other that is no case's")
    for (raw, priority) in [(-100, -8), (-8, -8), (-6, -4), (-4, -4), (-2, 0), (2, 0), (4, 4), (6, 4), (8, 8), (100, 8)] {
        op.queuePriority = Operation.QueuePriority(rawValue: raw)!
        check(op.queuePriority.rawValue == priority, "queue priority \(raw) is moved to \(priority), not \(op.queuePriority.rawValue)")
    }

    let blocks = BlockOperation { shared.append("a", to: "blocks") }
    for name in ["b", "c", "d"] {
        blocks.addExecutionBlock { shared.append(name, to: "blocks") }
    }
    check(blocks.executionBlocks.count == 4, "four blocks are counted")
    blocks.start()
    check(shared.list("blocks").sorted() == ["a", "b", "c", "d"] && blocks.isFinished, "every block has run when start() returns")

    // Priority order on a queue of one at a time, and a barrier between operations.
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    queue.isSuspended = true
    for (name, priority) in [("low", Operation.QueuePriority.low), ("high", .high), ("normal", .normal)] {
        let op = BlockOperation { shared.append(name, to: "order") }
        op.queuePriority = priority
        queue.addOperation(op)
    }
    queue.addBarrierBlock { shared.append("barrier", to: "order") }
    queue.addOperation { shared.append("later", to: "order") }
    check(queue.operationCount == 4, "a barrier is not counted")
    queue.isSuspended = false
    queue.waitUntilAllOperationsAreFinished()
    check(shared.list("order") == ["high", "normal", "low", "barrier", "later"], "priority order and the barrier: \(shared.list("order"))")

    // A queue without a limit runs many operations at once.
    let wide = OperationQueue()
    for _ in 0..<8 {
        wide.addOperation {
            shared.add(1, to: "running")
            _ = shared.wait { shared["running"] == 8 }
        }
    }
    wide.waitUntilAllOperationsAreFinished()
    check(shared["running"] == 8, "eight operations run at once")

    let named = OperationQueue()
    check(named.name?.hasPrefix("NSOperationQueue 0x") == true && named.description.contains("{name = 'NSOperationQueue 0x"), "the default name")
    named.name = nil
    check(named.name == "", "a name set to nil is the empty string")

    check(named.responds(to: NSSelectorFromString("progress")) && !named.responds(to: NSSelectorFromString("mainQueue")),
          "the progress of a queue answers to its own name")
    check((OperationQueue.self as AnyObject).responds(to: NSSelectorFromString("mainQueue")), "the main queue answers to its name")

    let empty = BlockOperation()
    check(empty.executionBlocks.isEmpty, "an operation without blocks has none")
}

print("checks:", checks)
