// SPDX-License-Identifier: Apache-2.0
// The operation classes, declared from https://developer.apple.com/documentation/foundation/operation,
// https://developer.apple.com/documentation/foundation/blockoperation and the pages of their
// members (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of
// the same pages. `BlockOperation.init(block:)` is a class method of Objective-C
// (`blockOperationWithBlock:`), whose selector an initializer cannot carry.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSOperation)
open class Operation: NSObject, @unchecked Sendable {
    // https://developer.apple.com/documentation/foundation/operation/queuepriority-swift.enum:
    // the enumeration of include/Foundation/NSOperation.h under the name its page gives.
    public typealias QueuePriority = __NSOperationQueuePriority

    @objc(start)
    open func start() {
        nashiUnimplemented("Operation.start()")
    }

    @objc(main)
    open func main() {
        nashiUnimplemented("Operation.main()")
    }

    @objc(cancel)
    open func cancel() {
        nashiUnimplemented("Operation.cancel()")
    }

    @objc(waitUntilFinished)
    open func waitUntilFinished() {
        nashiUnimplemented("Operation.waitUntilFinished()")
    }

    @objc(addDependency:)
    open func addDependency(_ op: Operation) {
        nashiUnimplemented("Operation.addDependency(_:)")
    }

    @objc(removeDependency:)
    open func removeDependency(_ op: Operation) {
        nashiUnimplemented("Operation.removeDependency(_:)")
    }

    @objc(dependencies)
    open var dependencies: [Operation] { nashiUnimplemented("Operation.dependencies") }

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { nashiUnimplemented("Operation.isCancelled") }
    }

    @objc(executing)
    open var isExecuting: Bool {
        @objc(isExecuting) get { nashiUnimplemented("Operation.isExecuting") }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { nashiUnimplemented("Operation.isFinished") }
    }

    @objc(concurrent)
    open var isConcurrent: Bool {
        @objc(isConcurrent) get { nashiUnimplemented("Operation.isConcurrent") }
    }

    @objc(asynchronous)
    open var isAsynchronous: Bool {
        @objc(isAsynchronous) get { nashiUnimplemented("Operation.isAsynchronous") }
    }

    @objc(ready)
    open var isReady: Bool {
        @objc(isReady) get { nashiUnimplemented("Operation.isReady") }
    }

    @objc(completionBlock)
    open var completionBlock: (@Sendable () -> Void)? {
        get { nashiUnimplemented("Operation.completionBlock") }
        @objc(setCompletionBlock:) set { nashiUnimplemented("Operation.completionBlock") }
    }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("Operation.name") }
        @objc(setName:) set { nashiUnimplemented("Operation.name") }
    }

    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { nashiUnimplemented("Operation.qualityOfService") }
        @objc(setQualityOfService:) set { nashiUnimplemented("Operation.qualityOfService") }
    }

    @objc(threadPriority)
    open var threadPriority: Double {
        get { nashiUnimplemented("Operation.threadPriority") }
        @objc(setThreadPriority:) set { nashiUnimplemented("Operation.threadPriority") }
    }

    @objc(queuePriority)
    open var queuePriority: Operation.QueuePriority {
        get { nashiUnimplemented("Operation.queuePriority") }
        @objc(setQueuePriority:) set { nashiUnimplemented("Operation.queuePriority") }
    }
}

@objc(NSBlockOperation)
open class BlockOperation: Operation, @unchecked Sendable {
    public convenience init(block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("BlockOperation.init(block:)")
    }

    @objc(addExecutionBlock:)
    open func addExecutionBlock(_ block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("BlockOperation.addExecutionBlock(_:)")
    }

    @objc(executionBlocks)
    open var executionBlocks: [@Sendable @convention(block) () -> Void] { nashiUnimplemented("BlockOperation.executionBlocks") }
}
