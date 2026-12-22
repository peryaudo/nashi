// SPDX-License-Identifier: Apache-2.0
// The operation classes, declared from https://developer.apple.com/documentation/foundation/operation,
// https://developer.apple.com/documentation/foundation/blockoperation and the pages of their
// members (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of
// the same pages. `BlockOperation.init(block:)` is a class method of Objective-C
// (`blockOperationWithBlock:`), whose selector an initializer cannot carry.
//
// The state of every operation and queue is kept under the one lock `operationLock`, whose
// condition is broadcast whenever an operation finishes or a queue changes. No code of the
// program (a task, a completion block, an override) is called while this file holds it, except
// `isReady` and `isFinished` while a queue chooses what to start or a waiter reads whether the
// operation has finished.

import ObjectiveC
import FoundationEssentials
import Dispatch
internal import NashiRuntime

internal let operationLock = ThreadingMonitor(recursive: true)

@objc(NSOperation)
open class Operation: NSObject, @unchecked Sendable {
    // https://developer.apple.com/documentation/foundation/operation/queuepriority-swift.enum:
    // the enumeration of include/Foundation/NSOperation.h under the name its page gives.
    public typealias QueuePriority = __NSOperationQueuePriority

    // All of it is read and written with operationLock held.
    private var cancelled = false
    private var executing = false
    private var finished = false
    private var storedDependencies: [Operation] = []
    private var storedCompletionBlock: (@Sendable () -> Void)?
    private var storedName: String?
    private var storedQualityOfService: QualityOfService = .default
    private var storedPriority = 0.5
    private var storedQueuePriority: QueuePriority = .normal
    /// The queue the operation was added to, from then on.
    internal weak var queue: OperationQueue?
    internal var enqueued = false

    /// D29: runs `main()` on the calling thread unless the operation was cancelled or has
    /// finished. An operation that executes (P4) or is not ready (P3) ends the process.
    @objc(start)
    open func start() {
        let ready = isReady
        operationLock.lock()
        if executing {
            operationLock.unlock()
            fatalError("Operation.start(): the operation is executing")
        }
        if finished {
            operationLock.unlock()
            return
        }
        if !cancelled && !ready {
            operationLock.unlock()
            fatalError("Operation.start(): the operation is not ready")
        }
        let runs = !cancelled
        executing = runs
        operationLock.unlock()
        if runs {
            main()
            queue?.operationRan()
        }
        finish()
    }

    /// Marks the operation finished and runs its completion block once, which the property no
    /// longer holds from then on (D34, O16, O17).
    private func finish() {
        let completion = operationLock.held { () -> (@Sendable () -> Void)? in
            executing = false
            finished = true
            let completion = storedCompletionBlock
            storedCompletionBlock = nil
            operationLock.broadcast()
            return completion
        }
        queue?.release(self)
        OperationQueue.operationsChanged()
        completion?()
    }

    @objc(main)
    open func main() {
        // D28: `Operation` itself does nothing in `main()`.
    }

    /// D33: sets `isCancelled` unless the operation has finished (O5).
    @objc(cancel)
    open func cancel() {
        let changed = operationLock.held { () -> Bool in
            guard !finished, !cancelled else {
                return false
            }
            cancelled = true
            return true
        }
        if changed {
            OperationQueue.operationsChanged()
        }
    }

    /// Returns once `isFinished`, which a subclass may override, reads true (D30).
    @objc(waitUntilFinished)
    open func waitUntilFinished() {
        waitForFinish()
    }

    /// Waits until the operation has finished. A subclass that keeps its own state tells of the
    /// change by key-value observing, which Nashi lacks, so its `isFinished` is read again
    /// after every wakeup and at least every hundredth of a second.
    internal func waitForFinish() {
        operationLock.held {
            while !finished && !isFinished {
                operationLock.waitBriefly()
            }
        }
    }

    @objc(addDependency:)
    open func addDependency(_ op: Operation) {
        operationLock.held { storedDependencies.append(op) }
        OperationQueue.operationsChanged()
    }

    @objc(removeDependency:)
    open func removeDependency(_ op: Operation) {
        operationLock.held {
            if let index = storedDependencies.firstIndex(where: { $0 === op }) {
                storedDependencies.remove(at: index)
            }
        }
        OperationQueue.operationsChanged()
    }

    @objc(dependencies)
    open var dependencies: [Operation] { operationLock.held { storedDependencies } }

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { operationLock.held { cancelled } }
    }

    @objc(executing)
    open var isExecuting: Bool {
        @objc(isExecuting) get { operationLock.held { executing } }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { operationLock.held { finished } }
    }

    /// D30: false by default.
    @objc(concurrent)
    open var isConcurrent: Bool {
        @objc(isConcurrent) get { false }
    }

    /// D30: false by default.
    @objc(asynchronous)
    open var isAsynchronous: Bool {
        @objc(isAsynchronous) get { false }
    }

    /// D31, D33: ready when every dependency has finished, or once cancelled. A dependency that
    /// was cancelled and not started has not finished (O15).
    @objc(ready)
    open var isReady: Bool {
        @objc(isReady) get {
            let (cancelled, dependencies) = operationLock.held { (self.cancelled, storedDependencies) }
            return cancelled || dependencies.allSatisfy { $0.isFinished }
        }
    }

    @objc(completionBlock)
    open var completionBlock: (@Sendable () -> Void)? {
        get { operationLock.held { storedCompletionBlock } }
        @objc(setCompletionBlock:) set { operationLock.held { storedCompletionBlock = newValue } }
    }

    @objc(name)
    open var name: String? {
        get { operationLock.held { storedName } }
        @objc(setName:) set { operationLock.held { storedName = newValue } }
    }

    /// A raw value that is neither a case's nor 5 reads `default` (E6).
    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { operationLock.held { storedQualityOfService } }
        @objc(setQualityOfService:) set {
            let level = newValue.isOperationLevel ? newValue : .default
            operationLock.held { storedQualityOfService = level }
        }
    }

    @objc(threadPriority)
    open var threadPriority: Double {
        get { operationLock.held { storedPriority } }
        @objc(setThreadPriority:) set { operationLock.held { storedPriority = newValue } }
    }

    /// D27: a raw value that is no case's is moved toward `normal` until it meets a case (E3,
    /// E5).
    @objc(queuePriority)
    open var queuePriority: Operation.QueuePriority {
        get { operationLock.held { storedQueuePriority } }
        @objc(setQueuePriority:) set {
            let raw = newValue.rawValue
            let step = Operation.QueuePriority.high.rawValue
            let magnitude = min(raw.magnitude / step.magnitude, 2) * step.magnitude
            let priority = Operation.QueuePriority(rawValue: raw < 0 ? -Int(magnitude) : Int(magnitude))!
            operationLock.held { storedQueuePriority = priority }
        }
    }

    /// Whether the operation has begun to run or has finished: what may no longer be added to a
    /// queue or given another block.
    internal var hasBegun: Bool { executing || finished }
}

@objc(NSBlockOperation)
open class BlockOperation: Operation, @unchecked Sendable {
    private var blocks: [@Sendable () -> Void] = []

    public convenience init(block: @escaping @Sendable () -> Void) {
        self.init()
        blocks = [block]
    }

    /// D37: ends the process for an operation that executes or has finished (P2).
    @objc(addExecutionBlock:)
    open func addExecutionBlock(_ block: @escaping @Sendable () -> Void) {
        operationLock.lock()
        if hasBegun {
            operationLock.unlock()
            fatalError("BlockOperation.addExecutionBlock(_:): the operation executes or has finished")
        }
        blocks.append(block)
        operationLock.unlock()
    }

    /// An array of as many elements as the operation has blocks, any of which ends the process
    /// when it is read (P10); counting them and reading an empty array is harmless (B1, B9 to
    /// B11).
    @objc(executionBlocks)
    open var executionBlocks: [@Sendable @convention(block) () -> Void] {
        let count = operationLock.held { blocks.count }
        if count == 0 {
            return []
        }
        return [@Sendable @convention(block) () -> Void](_immutableCocoaArray: executionBlocksArray(count))
    }

    /// D37: the first block runs on the calling thread and the others at the same time on
    /// Dispatch's concurrent queue; the task is done when all of them are (B3, B4).
    open override func main() {
        let blocks = operationLock.held { self.blocks }
        guard let first = blocks.first else {
            return
        }
        let group = DispatchGroup()
        for block in blocks.dropFirst() {
            DispatchQueue.global().async(group: group, execute: block)
        }
        first()
        group.wait()
    }
}

@_silgen_name("_NashiThreadingExecutionBlocks")
private func executionBlocksArray(_ count: Int) -> AnyObject

/// Where ThreadingSupport.m ends the process when an element of `executionBlocks` is read.
@_cdecl("_NashiThreadingExecutionBlockRead")
internal func executionBlockRead() -> Never {
    fatalError("BlockOperation.executionBlocks: an element of the array cannot be read")
}
