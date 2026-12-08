// SPDX-License-Identifier: Apache-2.0
// The thread class and the three notification names of its page, declared from
// https://developer.apple.com/documentation/foundation/thread and the pages of its members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages; `sleep(until:)` has none, since `Date` converts to no Objective-C class yet.
// `init()` is the designated initializer, as its page says.
//
// A thread of one's own is a thread of the C library. The object of the calling thread is kept
// in a key of the C library; the main thread's is `Thread.main`, and a thread that this class
// did not start (one of Dispatch) gets an object the first time it asks (A7).

import ObjectiveC
import FoundationEssentials
import Glibc
internal import NashiRuntime

/// The one lock of the state of every thread object.
private let threadLock = ThreadingMonitor(recursive: true)

/// The key of the C library that holds the object of the calling thread, retained.
private let currentThreadKey: pthread_key_t = {
    var key = pthread_key_t()
    pthread_key_create(&key) { thread in
        if let thread {
            Unmanaged<Thread>.fromOpaque(thread).release()
        }
    }
    return key
}()

/// Whether a thread was ever started by this class, and the number the next thread object gets.
nonisolated(unsafe) private var becameMultiThreaded = false
nonisolated(unsafe) private var nextThreadNumber = 2

/// The scale `Thread.threadPriority()` reads in: a priority p is the step `(p * 62).rounded()`,
/// and a step is read back divided by 62 (T13, T39, A5).
private let priorityScale = 62.0

/// The highest step on which a thread is not run again: steps 0 to 4 never returned and step 5
/// is the lowest that did (A4, A5, S1 to S3).
private let highestStoppedStep = 4.0

@objc(NSThread)
open class Thread: NSObject {
    private enum Body {
        case nothing
        case block(@Sendable () -> Void)
        case message(target: AnyObject, selector: Selector, argument: Any?)
    }

    private enum Kind {
        case own
        case main
        /// A thread that this class did not start.
        case foreign
    }

    // All of it is read and written with threadLock held.
    private var body: Body = .nothing
    private var kind: Kind = .own
    private var number: Int
    private var started = false
    private var executing = false
    private var finished = false
    private var cancelled = false
    private var storedName: String?
    private var storedStackSize = 524_288
    private var storedQualityOfService: QualityOfService = .default
    private var storedPriority = 0.5
    /// Whether `start()` found the priority on `highestStoppedStep` or below.
    private var stopsWhenRun = false
    private var dictionary: NSMutableDictionary?

    private static let mainThread = Thread(becoming: .main)

    /// A thread object that stands for a thread this class did not start, which runs already.
    private convenience init(becoming kind: Kind) {
        self.init()
        threadLock.held {
            self.kind = kind
            started = true
            executing = true
            storedName = ""
            if kind == .main {
                number = 1
                storedQualityOfService = .userInteractive
            }
        }
    }

    @objc(currentThread)
    open class var current: Thread {
        if runLoopOnMainThread() != 0 {
            return mainThread
        }
        if let current = pthread_getspecific(currentThreadKey) {
            return Unmanaged<Thread>.fromOpaque(current).takeUnretainedValue()
        }
        let made = Thread(becoming: .foreign)
        pthread_setspecific(currentThreadKey, Unmanaged.passRetained(made).toOpaque())
        return made
    }

    @objc(mainThread)
    open class var main: Thread { mainThread }

    @objc(isMainThread)
    open class var isMainThread: Bool { runLoopOnMainThread() != 0 }

    @objc(isMultiThreaded)
    open class func isMultiThreaded() -> Bool {
        threadLock.held { becameMultiThreaded }
    }

    @objc(detachNewThreadWithBlock:)
    open class func detachNewThread(_ block: @escaping @Sendable () -> Void) {
        Thread(block: block).start()
    }

    @objc(detachNewThreadSelector:toTarget:withObject:)
    open class func detachNewThreadSelector(_ selector: Selector, toTarget target: Any, with argument: Any?) {
        Thread(target: target, selector: selector, object: argument).start()
    }

    open class func sleep(until date: Date) {
        sleep(forTimeInterval: date.timeIntervalSinceNow)
    }

    /// D23: blocks the thread for the interval, running nothing meanwhile. An interval that is
    /// not positive, or no number, returns at once.
    @objc(sleepForTimeInterval:)
    open class func sleep(forTimeInterval ti: TimeInterval) {
        guard ti > 0 else {
            return
        }
        let seconds = min(ti, Double(Int32.max))
        let whole = seconds.rounded(.down)
        var request = timespec(tv_sec: Int(whole), tv_nsec: Int((seconds - whole) * 1.0e9))
        var remaining = timespec()
        while nanosleep(&request, &remaining) != 0 && errno == EINTR {
            request = remaining
        }
    }

    /// D18: posts NSThreadWillExit on the calling thread, marks it finished and ends it.
    @objc(exit)
    open class func exit() {
        current.finishRunning()
        pthread_exit(nil)
    }

    @objc(threadPriority)
    open class func threadPriority() -> Double {
        let thread = current
        return threadLock.held { thread.storedPriority }
    }

    /// D22: the priority goes onto the scale of `priorityScale`, a value above 1.0 to its top.
    /// A thread put on `highestStoppedStep` or below is not run again: the call does not return
    /// (T14, T38, T40, A4, A5, S1). A priority that is no number changes nothing.
    @objc(setThreadPriority:)
    open class func setThreadPriority(_ p: Double) -> Bool {
        guard !p.isNaN else {
            return false
        }
        let step = (min(p, 1.0) * priorityScale).rounded()
        if step <= highestStoppedStep {
            neverRunAgain()
        }
        let thread = current
        threadLock.held { thread.storedPriority = step / priorityScale }
        return true
    }

    private static func neverRunAgain() -> Never {
        while true {
            pause()
        }
    }

    @objc(callStackReturnAddresses)
    open class var callStackReturnAddresses: [NSNumber] {
        callStack().map { NSNumber(value: UInt(bitPattern: $0)) }
    }

    /// D24: one line per frame, as `backtrace_symbols(3)` writes it.
    @objc(callStackSymbols)
    open class var callStackSymbols: [String] {
        var frames = callStack().map { UnsafeMutableRawPointer(bitPattern: $0) }
        guard let lines = threadingSymbols(&frames, Int32(frames.count)) else {
            return frames.map { "0x" + String(UInt(bitPattern: $0), radix: 16) }
        }
        defer { free(lines) }
        return (0..<frames.count).map { lines[$0].map { String(cString: $0) } ?? "" }
    }

    /// The return addresses of the caller's caller and the frames outside it.
    private static func callStack() -> [Int] {
        var size: Int32 = 128
        while true {
            var buffer = [UnsafeMutableRawPointer?](repeating: nil, count: Int(size))
            let count = threadingCallStack(&buffer, size)
            if count < size {
                return buffer.prefix(Int(count)).map { Int(bitPattern: $0) }
            }
            size *= 2
        }
    }

    @objc(init)
    public override init() {
        number = threadLock.held { () -> Int in
            defer { nextThreadNumber += 1 }
            return nextThreadNumber
        }
        super.init()
    }

    @objc(initWithTarget:selector:object:)
    public convenience init(target: Any, selector: Selector, object argument: Any?) {
        self.init()
        body = .message(target: target as AnyObject, selector: selector, argument: argument)
    }

    @objc(initWithBlock:)
    public convenience init(block: @escaping @Sendable () -> Void) {
        self.init()
        body = .block(block)
    }

    /// D14: runs `main()` on a new thread. A thread cancelled before it is started finishes
    /// without running (T5); a thread started before ends the process (P9).
    @objc(start)
    open func start() {
        threadLock.lock()
        if started {
            threadLock.unlock()
            fatalError("Thread.start(): the thread was started before")
        }
        started = true
        if cancelled {
            finished = true
            threadLock.unlock()
            return
        }
        let first = !becameMultiThreaded
        becameMultiThreaded = true
        let stackSize = storedStackSize
        let step = (min(storedPriority, 1.0) * priorityScale).rounded()
        if step > highestStoppedStep {
            storedPriority = step / priorityScale
        } else {
            stopsWhenRun = true
        }
        threadLock.unlock()
        if first {
            NotificationCenter.default.post(name: .NSWillBecomeMultiThreaded, object: nil)
        }
        var attributes = pthread_attr_t()
        pthread_attr_init(&attributes)
        defer { pthread_attr_destroy(&attributes) }
        // The stack the system gives is never smaller than the one of a secondary thread, which
        // Swift code needs; `stackSize` still reads what was set.
        pthread_attr_setstacksize(&attributes, max(stackSize, 524_288))
        pthread_attr_setdetachstate(&attributes, CInt(PTHREAD_CREATE_DETACHED))
        var thread = pthread_t()
        let status = pthread_create(&thread, &attributes, { context in
            let thread = Unmanaged<Thread>.fromOpaque(context!).takeUnretainedValue()
            pthread_setspecific(currentThreadKey, context)
            thread.run()
            return nil
        }, Unmanaged.passRetained(self).toOpaque())
        if status != 0 {
            fatalError("Thread.start(): the system cannot start a thread (pthread_create gave \(status))")
        }
    }

    /// The body of a started thread, on that thread.
    private func run() {
        let stops = threadLock.held { () -> Bool in
            executing = true
            return stopsWhenRun
        }
        if stops {
            Thread.neverRunAgain()
        }
        main()
        finishRunning()
    }

    /// D18, T21, T37: posts NSThreadWillExit while the thread still executes, then marks it
    /// finished; what the thread put in its dictionary goes with it (T8, A6).
    private func finishRunning() {
        NotificationCenter.default.post(name: .NSThreadWillExit, object: self)
        threadLock.held {
            executing = false
            finished = true
            dictionary = nil
        }
    }

    @objc(main)
    open func main() {
        switch threadLock.held({ body }) {
        case .nothing:
            break
        case .block(let block):
            block()
        case .message(let target, let selector, let argument):
            _ = target.perform(selector, with: argument)
        }
    }

    @objc(cancel)
    open func cancel() {
        threadLock.held { cancelled = true }
    }

    @objc(executing)
    open var isExecuting: Bool {
        @objc(isExecuting) get { threadLock.held { executing } }
    }

    @objc(finished)
    open var isFinished: Bool {
        @objc(isFinished) get { threadLock.held { finished } }
    }

    @objc(cancelled)
    open var isCancelled: Bool {
        @objc(isCancelled) get { threadLock.held { cancelled } }
    }

    @objc(isMainThread)
    open var isMainThread: Bool { threadLock.held { kind == .main } }

    @objc(threadDictionary)
    open var threadDictionary: NSMutableDictionary {
        threadLock.held {
            if let dictionary {
                return dictionary
            }
            let made = NSMutableDictionary()
            dictionary = made
            return made
        }
    }

    @objc(name)
    open var name: String? {
        get { threadLock.held { storedName } }
        @objc(setName:) set { threadLock.held { storedName = newValue } }
    }

    /// D21: a multiple of 4096 of at least 16384 is rounded up to a multiple of 16384 (T10,
    /// T27); any other value ends the process (P8, P11).
    @objc(stackSize)
    open var stackSize: Int {
        get { threadLock.held { storedStackSize } }
        @objc(setStackSize:) set {
            guard newValue >= 16_384, newValue % 4_096 == 0 else {
                fatalError("Thread.stackSize: the size must be a multiple of 4096 bytes of at least 16384, not \(newValue)")
            }
            let rounded = (newValue + 16_383) / 16_384 * 16_384
            threadLock.held { storedStackSize = rounded }
        }
    }

    /// A raw value that is no case's reads `default`, 5 included (E6).
    @objc(qualityOfService)
    open var qualityOfService: QualityOfService {
        get { threadLock.held { storedQualityOfService } }
        @objc(setQualityOfService:) set {
            let level = newValue.isCase ? newValue : .default
            threadLock.held { storedQualityOfService = level }
        }
    }

    /// Before `start()` the value is kept as set and `start()` puts it onto the scale (T13, A5,
    /// S2). On the calling thread it is the class method; on another thread that was started and
    /// has not finished it goes onto the scale as the class method puts it, and that thread runs
    /// on. A value that is no number changes nothing (X29).
    @objc(threadPriority)
    open var threadPriority: Double {
        get { threadLock.held { storedPriority } }
        @objc(setThreadPriority:) set {
            guard !newValue.isNaN else {
                return
            }
            if Thread.current === self {
                _ = Thread.setThreadPriority(newValue)
                return
            }
            threadLock.held {
                if started && !finished {
                    storedPriority = (min(newValue, 1.0) * priorityScale).rounded() / priorityScale
                } else {
                    storedPriority = newValue
                }
            }
        }
    }

    /// The text of `description`, which ThreadingSupport.m answers with (A2): the address, the
    /// number of the thread, and its name, `main` for a thread without one.
    internal func describe() -> String {
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        let name = self.name.flatMap { $0.isEmpty ? nil : $0 } ?? "main"
        return "<NSThread: 0x\(address)>{number = \(number), name = \(name)}"
    }
}

extension QualityOfService {
    /// Whether the value is one of the five cases (E1), the levels a thread keeps (E6).
    internal var isCase: Bool {
        [QualityOfService.userInteractive, .userInitiated, .utility, .background, .default].contains(self)
    }

    /// The levels an operation and a queue keep: the five cases and the raw value 5, which
    /// they read back as set while a thread reads `default` for it (E6).
    internal var isOperationLevel: Bool {
        isCase || rawValue == 5
    }
}

// https://developer.apple.com/documentation/foundation/nsnotification/name-swift.struct/nsthreadwillexit,
// .../nswillbecomemultithreaded and .../nsdidbecomesinglethreaded; the raw values are those
// of N1 (`n1_raw_values`).
extension NSNotification.Name {
    public static let NSThreadWillExit = NSNotification.Name(rawValue: "NSThreadWillExitNotification")

    public static let NSWillBecomeMultiThreaded = NSNotification.Name(rawValue: "NSWillBecomeMultiThreadedNotification")

    public static let NSDidBecomeSingleThreaded = NSNotification.Name(rawValue: "NSDidBecomeSingleThreadedNotification")
}
