// SPDX-License-Identifier: Apache-2.0
// The operation queue class, declared from
// https://developer.apple.com/documentation/foundation/operationqueue and the pages of its members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages. `defaultMaxConcurrentOperationCount` is a constant of Objective-C and has none;
// neither has `underlyingQueue`, since the target's `DispatchQueue` is a Swift class.
//
// A program that imports Foundation has the names of Dispatch, as the pages of this class use
// `DispatchQueue` without another import: Foundation exports the module here.

import ObjectiveC
import FoundationEssentials
@_exported import Dispatch
internal import NashiRuntime

@objc(NSOperationQueue)
open class OperationQueue: NSObject, @unchecked Sendable {
    @objc(mainQueue)
    open class var main: OperationQueue { nashiUnimplemented("OperationQueue.main") }

    @objc(currentQueue)
    open class var current: OperationQueue? { nashiUnimplemented("OperationQueue.current") }

    open class var defaultMaxConcurrentOperationCount: Int { nashiUnimplemented("OperationQueue.defaultMaxConcurrentOperationCount") }

    @objc(addOperation:)
    open func addOperation(_ op: Operation) {
        nashiUnimplemented("OperationQueue.addOperation(_:)")
    }

    @objc(addOperations:waitUntilFinished:)
    open func addOperations(_ ops: [Operation], waitUntilFinished wait: Bool) {
        nashiUnimplemented("OperationQueue.addOperations(_:waitUntilFinished:)")
    }

    @objc(addOperationWithBlock:)
    open func addOperation(_ block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("OperationQueue.addOperation(_:)")
    }

    @objc(addBarrierBlock:)
    open func addBarrierBlock(_ barrier: @escaping @Sendable () -> Void) {
        nashiUnimplemented("OperationQueue.addBarrierBlock(_:)")
    }

    @objc(cancelAllOperations)
    open func cancelAllOperations() {
        nashiUnimplemented("OperationQueue.cancelAllOperations()")
    }

    @objc(waitUntilAllOperationsAreFinished)
    open func waitUntilAllOperationsAreFinished() {
        nashiUnimplemented("OperationQueue.waitUntilAllOperationsAreFinished()")
    }

    @objc(operations)
    open var operations: [Operation] { nashiUnimplemented("OperationQueue.operations") }

    @objc(operationCount)
    open var operationCount: Int { nashiUnimplemented("OperationQueue.operationCount") }

    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { nashiUnimplemented("OperationQueue.qualityOfService") }
        @objc(setQualityOfService:) set { nashiUnimplemented("OperationQueue.qualityOfService") }
    }

    @objc(maxConcurrentOperationCount)
    open var maxConcurrentOperationCount: Int {
        get { nashiUnimplemented("OperationQueue.maxConcurrentOperationCount") }
        @objc(setMaxConcurrentOperationCount:) set { nashiUnimplemented("OperationQueue.maxConcurrentOperationCount") }
    }

    @objc(suspended)
    open var isSuspended: Bool {
        @objc(isSuspended) get { nashiUnimplemented("OperationQueue.isSuspended") }
        @objc(setSuspended:) set { nashiUnimplemented("OperationQueue.isSuspended") }
    }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("OperationQueue.name") }
        @objc(setName:) set { nashiUnimplemented("OperationQueue.name") }
    }

    unowned(unsafe) open var underlyingQueue: DispatchQueue? {
        get { nashiUnimplemented("OperationQueue.underlyingQueue") }
        set { nashiUnimplemented("OperationQueue.underlyingQueue") }
    }
}
