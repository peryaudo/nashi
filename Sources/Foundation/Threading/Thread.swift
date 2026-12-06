// SPDX-License-Identifier: Apache-2.0
// The thread class and the three notification names of its page, declared from
// https://developer.apple.com/documentation/foundation/thread and the pages of its members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages; `sleep(until:)` has none, since `Date` converts to no Objective-C class yet.
// `init()` is the designated initializer, as its page says.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSThread)
open class Thread: NSObject {
    @objc(currentThread)
    open class var current: Thread { nashiUnimplemented("Thread.current") }

    @objc(mainThread)
    open class var main: Thread { nashiUnimplemented("Thread.main") }

    @objc(isMainThread)
    open class var isMainThread: Bool { nashiUnimplemented("Thread.isMainThread") }

    @objc(isMultiThreaded)
    open class func isMultiThreaded() -> Bool {
        nashiUnimplemented("Thread.isMultiThreaded()")
    }

    @objc(detachNewThreadWithBlock:)
    open class func detachNewThread(_ block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("Thread.detachNewThread(_:)")
    }

    @objc(detachNewThreadSelector:toTarget:withObject:)
    open class func detachNewThreadSelector(_ selector: Selector, toTarget target: Any, with argument: Any?) {
        nashiUnimplemented("Thread.detachNewThreadSelector(_:toTarget:with:)")
    }

    open class func sleep(until date: Date) {
        nashiUnimplemented("Thread.sleep(until:)")
    }

    @objc(sleepForTimeInterval:)
    open class func sleep(forTimeInterval ti: TimeInterval) {
        nashiUnimplemented("Thread.sleep(forTimeInterval:)")
    }

    @objc(exit)
    open class func exit() {
        nashiUnimplemented("Thread.exit()")
    }

    @objc(threadPriority)
    open class func threadPriority() -> Double {
        nashiUnimplemented("Thread.threadPriority()")
    }

    @objc(setThreadPriority:)
    open class func setThreadPriority(_ p: Double) -> Bool {
        nashiUnimplemented("Thread.setThreadPriority(_:)")
    }

    @objc(callStackReturnAddresses)
    open class var callStackReturnAddresses: [NSNumber] { nashiUnimplemented("Thread.callStackReturnAddresses") }

    @objc(callStackSymbols)
    open class var callStackSymbols: [String] { nashiUnimplemented("Thread.callStackSymbols") }

    @objc(init)
    public override init() {
        nashiUnimplemented("Thread.init()")
    }

    @objc(initWithTarget:selector:object:)
    public convenience init(target: Any, selector: Selector, object argument: Any?) {
        nashiUnimplemented("Thread.init(target:selector:object:)")
    }

    @objc(initWithBlock:)
    public convenience init(block: @escaping @Sendable () -> Void) {
        nashiUnimplemented("Thread.init(block:)")
    }

    @objc(start)
    open func start() {
        nashiUnimplemented("Thread.start()")
    }

    @objc(main)
    open func main() {
        nashiUnimplemented("Thread.main()")
    }

    @objc(cancel)
    open func cancel() {
        nashiUnimplemented("Thread.cancel()")
    }

    @objc(executing)
    open var isExecuting: Bool {
        @objc(isExecuting) get { nashiUnimplemented("Thread.isExecuting") }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { nashiUnimplemented("Thread.isFinished") }
    }

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { nashiUnimplemented("Thread.isCancelled") }
    }

    @objc(isMainThread)
    open var isMainThread: Bool { nashiUnimplemented("Thread.isMainThread") }

    @objc(threadDictionary)
    open var threadDictionary: NSMutableDictionary { nashiUnimplemented("Thread.threadDictionary") }

    @objc(name)
    open var name: String? {
        get { nashiUnimplemented("Thread.name") }
        @objc(setName:) set { nashiUnimplemented("Thread.name") }
    }

    @objc(stackSize)
    open var stackSize: Int {
        get { nashiUnimplemented("Thread.stackSize") }
        @objc(setStackSize:) set { nashiUnimplemented("Thread.stackSize") }
    }

    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { nashiUnimplemented("Thread.qualityOfService") }
        @objc(setQualityOfService:) set { nashiUnimplemented("Thread.qualityOfService") }
    }

    @objc(threadPriority)
    open var threadPriority: Double {
        get { nashiUnimplemented("Thread.threadPriority") }
        @objc(setThreadPriority:) set { nashiUnimplemented("Thread.threadPriority") }
    }
}

// https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nsthreadwillexit,
// .../nswillbecomemultithreaded and .../nsdidbecomesinglethreaded.
extension NSNotification.Name {
    public static let NSThreadWillExit: NSNotification.Name = { nashiUnimplemented("NSNotification.Name.NSThreadWillExit") }()

    public static let NSWillBecomeMultiThreaded: NSNotification.Name = { nashiUnimplemented("NSNotification.Name.NSWillBecomeMultiThreaded") }()

    public static let NSDidBecomeSingleThreaded: NSNotification.Name = { nashiUnimplemented("NSNotification.Name.NSDidBecomeSingleThreaded") }()
}
