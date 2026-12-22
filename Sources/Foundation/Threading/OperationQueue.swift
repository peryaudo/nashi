// SPDX-License-Identifier: Apache-2.0
// The operation queue class, declared from
// https://developer.apple.com/documentation/foundation/operationqueue and the pages of its members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages. `defaultMaxConcurrentOperationCount` is a constant of Objective-C and has none;
// neither has `underlyingQueue`, since the target's `DispatchQueue` is a Swift class.
//
// A program that imports Foundation has the names of Dispatch, as the pages of this class use
// `DispatchQueue` without another import: Foundation exports the module here.
//
// A queue keeps its operations and barriers in the order they were added. Whenever something
// changes it starts, of the operations that are ready and may run, those of the highest priority
// first (D39), as long as fewer than its count run; a barrier runs once everything added before
// it has left the queue, and nothing added after it starts before it has run (D44). Operations run
// through Dispatch, on the underlying queue if there is one, and those of the main queue from the
// main thread's run loop in its common modes (D52).

import ObjectiveC
import FoundationEssentials
@_exported import Dispatch
import Glibc
internal import NashiRuntime

/// A block given to `addBarrierBlock(_:)`, waiting in a queue until it has run.
private final class QueueBarrier {
    let block: @Sendable () -> Void
    var cancelled = false
    var started = false

    init(_ block: @escaping @Sendable () -> Void) {
        self.block = block
    }
}

private enum QueueEntry {
    case operation(Operation)
    case barrier(QueueBarrier)
}

/// The key of the C library that holds, unretained, the queue whose operation the calling
/// thread runs.
private let currentQueueKey: pthread_key_t = {
    var key = pthread_key_t()
    pthread_key_create(&key, nil)
    return key
}()

/// The queues that hold operations or barriers, which they keep alive until those have left
/// (D38). Read and written with operationLock held.
nonisolated(unsafe) private var busyQueues: [ObjectIdentifier: OperationQueue] = [:]

/// Whether a queue of `max` operations may start another while `running` run.
private func roomFor(_ running: Int, max: Int) -> Bool {
    max == OperationQueue.defaultMaxConcurrentOperationCount || running < max
}

@objc(NSOperationQueue)
open class OperationQueue: NSObject, ProgressReporting, @unchecked Sendable {
    // All of it is read and written with operationLock held.
    private var entries: [QueueEntry] = []
    private var running = 0
    private var storedMaxCount = OperationQueue.defaultMaxConcurrentOperationCount
    private var suspended = false
    private var storedName: String?
    private var storedProgress: Progress?
    private var storedQualityOfService: QualityOfService = .default
    private var storedUnderlyingQueue: DispatchQueue?
    private let isMain: Bool

    private static let mainQueue = OperationQueue(main: ())

    private init(main: ()) {
        isMain = true
        storedMaxCount = 1
        storedName = "NSOperationQueue Main Queue"
        storedQualityOfService = .userInteractive
        storedUnderlyingQueue = DispatchQueue.main
        super.init()
    }

    public override init() {
        isMain = false
        super.init()
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        storedName = "NSOperationQueue 0x\(address)"
    }

    @objc(progress)
    open var progress: Progress {
        operationLock.held {
            if let storedProgress { return storedProgress }
            let made = Progress.discreteProgress(totalUnitCount: 0)
            storedProgress = made
            return made
        }
    }

    /// An operation this queue holds has returned from `main()`.
    internal func operationRan() {
        operationLock.held { storedProgress }?.completeUnit()
    }

    @objc(mainQueue)
    open class var main: OperationQueue { mainQueue }

    /// D53: the queue whose operation the calling thread runs; on the main thread outside one,
    /// the main queue (M3, O3); elsewhere nil (Q23, Q31).
    @objc(currentQueue)
    open class var current: OperationQueue? {
        if let queue = pthread_getspecific(currentQueueKey) {
            return Unmanaged<OperationQueue>.fromOpaque(queue).takeUnretainedValue()
        }
        return runLoopOnMainThread() != 0 ? mainQueue : nil
    }

    /// -1, as the probe `q1_defaults` records (docs/spec/Foundation/Threading.md, D54).
    open class var defaultMaxConcurrentOperationCount: Int { -1 }

    @objc(addOperation:)
    open func addOperation(_ op: Operation) {
        add([op], waitUntilFinished: false, member: "OperationQueue.addOperation(_:)")
    }

    @objc(addOperations:waitUntilFinished:)
    open func addOperations(_ ops: [Operation], waitUntilFinished wait: Bool) {
        add(ops, waitUntilFinished: wait, member: "OperationQueue.addOperations(_:waitUntilFinished:)")
    }

    /// D42: an operation that is in a queue, executes or has finished ends the process (P7),
    /// and so does an operation given a second time in the same call, which the first has put
    /// in this queue (X30). Nothing is added when the process ends.
    private func add(_ ops: [Operation], waitUntilFinished wait: Bool, member: String) {
        operationLock.lock()
        var seen = Set<ObjectIdentifier>()
        for op in ops where op.enqueued || op.hasBegun || !seen.insert(ObjectIdentifier(op)).inserted {
            operationLock.unlock()
            fatalError("\(member): the operation is in a queue, executes, or has finished")
        }
        for op in ops {
            op.enqueued = true
            op.queue = self
            entries.append(.operation(op))
        }
        if !entries.isEmpty {
            busyQueues[ObjectIdentifier(self)] = self
        }
        operationLock.unlock()
        schedule()
        if wait {
            for op in ops {
                op.waitUntilFinished()
            }
        }
    }

    @objc(addOperationWithBlock:)
    open func addOperation(_ block: @escaping @Sendable () -> Void) {
        addOperation(BlockOperation(block: block))
    }

    /// D44: a barrier is neither listed nor counted, is not waited for, runs while the queue is
    /// suspended, and is dropped by `cancelAllOperations()` (Q13, Q25 to Q27).
    @objc(addBarrierBlock:)
    open func addBarrierBlock(_ barrier: @escaping @Sendable () -> Void) {
        operationLock.held {
            entries.append(.barrier(QueueBarrier(barrier)))
            busyQueues[ObjectIdentifier(self)] = self
        }
        schedule()
    }

    /// D40: cancels every operation in the queue and every barrier waiting in it.
    @objc(cancelAllOperations)
    open func cancelAllOperations() {
        let ops = operationLock.held { () -> [Operation] in
            var ops: [Operation] = []
            for entry in entries {
                switch entry {
                case .operation(let op): ops.append(op)
                case .barrier(let barrier): barrier.cancelled = true
                }
            }
            return ops
        }
        for op in ops {
            op.cancel()
        }
        schedule()
    }

    /// D45: returns once no operation is in the queue; barriers are not waited for (Q25).
    @objc(waitUntilAllOperationsAreFinished)
    open func waitUntilAllOperationsAreFinished() {
        operationLock.held {
            while !queuedOperations.isEmpty {
                operationLock.wait()
            }
        }
    }

    private var queuedOperations: [Operation] {
        entries.compactMap { entry in
            if case .operation(let op) = entry { return op }
            return nil
        }
    }

    @objc(operations)
    open var operations: [Operation] { operationLock.held { queuedOperations } }

    @objc(operationCount)
    open var operationCount: Int { operationLock.held { queuedOperations.count } }

    /// D50: the main queue keeps `userInteractive` (M2); a raw value that is neither a case's
    /// nor 5 reads `default` (E6).
    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { operationLock.held { storedQualityOfService } }
        @objc(setQualityOfService:) set {
            let level = newValue.isOperationLevel ? newValue : .default
            operationLock.held {
                if !isMain {
                    storedQualityOfService = level
                }
            }
        }
    }

    /// D47: a count below 0 other than the default ends the process (P5). The main queue runs
    /// one operation at a time whatever is set (D52).
    @objc(maxConcurrentOperationCount)
    open var maxConcurrentOperationCount: Int {
        get { operationLock.held { storedMaxCount } }
        @objc(setMaxConcurrentOperationCount:) set {
            if newValue < 0 && newValue != OperationQueue.defaultMaxConcurrentOperationCount {
                fatalError("OperationQueue.maxConcurrentOperationCount: the count must not be below 0 unless it is defaultMaxConcurrentOperationCount, not \(newValue)")
            }
            operationLock.held {
                if !isMain {
                    storedMaxCount = newValue
                }
            }
            schedule()
        }
    }

    @objc(suspended)
    open var isSuspended: Bool {
        @objc(isSuspended) get { operationLock.held { suspended } }
        @objc(setSuspended:) set {
            operationLock.held { suspended = newValue }
            schedule()
        }
    }

    /// D49: a new queue is named after its address (A3); set to nil, the name is the empty
    /// string, which is not nil and holds no address (Q18).
    @objc(name)
    open var name: String? {
        get { operationLock.held { storedName } }
        @objc(setName:) set { operationLock.held { storedName = newValue ?? "" } }
    }

    /// D51: set while an operation is in the queue it ends the process (P6). The main queue
    /// keeps the main dispatch queue (D52).
    unowned(unsafe) open var underlyingQueue: DispatchQueue? {
        get { operationLock.held { storedUnderlyingQueue } }
        set {
            operationLock.lock()
            defer { operationLock.unlock() }
            if !queuedOperations.isEmpty {
                operationLock.unlock()
                fatalError("OperationQueue.underlyingQueue: the queue must hold no operation when it is set")
            }
            if !isMain {
                storedUnderlyingQueue = newValue
            }
        }
    }

    // MARK: - Running

    /// Lets every queue that holds something start what it now may, after an operation changed
    /// in a way that may make another ready.
    internal static func operationsChanged() {
        let queues = operationLock.held { Array(busyQueues.values) }
        for queue in queues {
            queue.schedule()
        }
        operationLock.held { operationLock.broadcast() }
    }

    /// Starts what may start now.
    private func schedule() {
        var startOperations: [Operation] = []
        var startBarriers: [QueueBarrier] = []
        operationLock.held {
            var waiting: [(op: Operation, order: Int)] = []
            var everythingBeforeLeft = true
            scan: for (order, entry) in entries.enumerated() {
                switch entry {
                case .barrier(let barrier):
                    if everythingBeforeLeft && !barrier.started {
                        barrier.started = true
                        startBarriers.append(barrier)
                    }
                    break scan
                case .operation(let op):
                    everythingBeforeLeft = false
                    if !op.hasBegun && !startedByQueue.contains(ObjectIdentifier(op)) {
                        waiting.append((op, order))
                    }
                }
            }
            guard !suspended else {
                return
            }
            let ready = waiting.filter { $0.op.isReady }.sorted {
                ($0.op.queuePriority.rawValue, -$0.order) > ($1.op.queuePriority.rawValue, -$1.order)
            }
            for (op, _) in ready where roomFor(running, max: storedMaxCount) {
                running += 1
                startedByQueue.insert(ObjectIdentifier(op))
                startOperations.append(op)
            }
        }
        for op in startOperations {
            submit { self.run(op) }
        }
        for barrier in startBarriers {
            submit { self.run(barrier) }
        }
    }

    /// The operations this queue has started and that have not yet left it.
    private var startedByQueue: Set<ObjectIdentifier> = []

    private func submit(_ work: @escaping @Sendable () -> Void) {
        if isMain {
            RunLoop.main.perform(work)
        } else if let underlying = operationLock.held({ storedUnderlyingQueue }) {
            underlying.async(execute: work)
        } else {
            DispatchQueue.global().async(execute: work)
        }
    }

    private func run(_ op: Operation) {
        let outer = pthread_getspecific(currentQueueKey)
        pthread_setspecific(currentQueueKey, Unmanaged.passUnretained(self).toOpaque())
        op.start()
        pthread_setspecific(currentQueueKey, outer)
        if op.isFinished {
            release(op)
        } else {
            // D30: an operation that finishes after start() returns keeps its place until its
            // isFinished reads true.
            DispatchQueue.global().async {
                op.waitForFinish()
                self.release(op)
            }
        }
    }

    /// Lets a finished operation leave the queue, whoever started it: the queue's own run, or
    /// a call of `start()` from elsewhere (D38, D45). An operation that has left already is
    /// let go once.
    internal func release(_ op: Operation) {
        let changed = operationLock.held { () -> Bool in
            let ran = startedByQueue.remove(ObjectIdentifier(op)) != nil
            if ran {
                running -= 1
            }
            let count = entries.count
            entries.removeAll { entry in
                if case .operation(let queued) = entry { return queued === op }
                return false
            }
            return ran || entries.count != count
        }
        if changed {
            left()
        }
    }

    private func run(_ barrier: QueueBarrier) {
        if !operationLock.held({ barrier.cancelled }) {
            barrier.block()
        }
        operationLock.held {
            entries.removeAll { entry in
                if case .barrier(let queued) = entry { return queued === barrier }
                return false
            }
        }
        left()
    }

    /// After something left the queue: starts what may start, and lets the queue go once it
    /// holds nothing.
    private func left() {
        operationLock.held {
            if entries.isEmpty {
                busyQueues[ObjectIdentifier(self)] = nil
            }
            operationLock.broadcast()
        }
        OperationQueue.operationsChanged()
    }

    /// The text of `description`, which ThreadingSupport.m answers with (A2).
    internal func describe() -> String {
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        return "<NSOperationQueue: 0x\(address)>{name = '\(name ?? "")'}"
    }
}
