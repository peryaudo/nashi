// SPDX-License-Identifier: Apache-2.0
// The run loop class, its mode type, and the port class as far as a run loop names it, from
// https://developer.apple.com/documentation/foundation/runloop and the pages of its members;
// docs/spec/Foundation/RunLoop.md states every behavior and where it is taken from. A member
// whose signature names Date or RunLoop.Mode has no selector yet, since neither type converts to
// an Objective-C class. A result may be discarded, as the result of every method that Swift
// imports from Objective-C may.
//
// A run is one call of `pass(in:before:)`. Each iteration of it sends the messages scheduled
// for the mode, runs the queued blocks, waits, fires the timers that are due and runs the blocks
// again, until the limit is reached, the mode holds nothing, or the main queue is serviced.

import ObjectiveC
import FoundationEssentials
import Glibc
internal import NashiRuntime
internal import NashiRuntime

/// What one mode of a loop holds. The timers are in the order they fire in.
internal struct RunLoopModeItems {
    var timers: [Timer] = []
    var ports: [(port: Port, count: Int)] = []
}

internal struct RunLoopBlock {
    var modes: [String]
    var body: @Sendable () -> Void
}

internal struct RunLoopMessage {
    var id: UInt64
    var selector: Selector
    var target: Any
    var argument: Any?
    /// The order as Objective-C's unsigned integer, and no more than `Int.max`.
    var order: UInt
    var modes: [String]

    func send() {
        _ = (target as AnyObject).perform(selector, with: argument)
    }
}

internal enum RunLoopPassEnd {
    /// The mode held nothing, so the loop was not run.
    case notStarted
    /// The mode held nothing any more after something was handled.
    case finished
    case handledSource
    case limitReached
}

@objc(NSRunLoop)
open class RunLoop: NSObject {
    // All of it is read and written with RunLoopLock held.
    internal var modes: [String: RunLoopModeItems] = [:]
    internal var commonModes: Set<String> = [RunLoop.Mode.default.rawValue]
    internal var blocks: [RunLoopBlock] = []
    internal var messages: [RunLoopMessage] = []
    internal var currentModeName: String?
    internal var wakePending = false
    internal var sendingMessages = false
    /// The limit of the run that is running, as `timeIntervalSinceReferenceDate`.
    private var passLimit: TimeInterval = 0
    internal var lastMessageID: UInt64 = 0
    internal let condition: UnsafeMutablePointer<pthread_cond_t> = {
        let condition = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)
        pthread_cond_init(condition, nil)
        return condition
    }()

    private static let mainWakeFD = runLoopMakeWakeFD()
    private var waitingForDispatch = false
    private var drainingDispatch = false

    private static let mainLoop = RunLoop()

    /// Whether the loop is the one of the main thread. A loop made with the initializer the
    /// class inherits belongs to no thread.
    private var isMain: Bool { self === RunLoop.mainLoop }

    private static let threadKey: pthread_key_t = {
        var key = pthread_key_t()
        pthread_key_create(&key) { loop in
            if let loop {
                Unmanaged<RunLoop>.fromOpaque(loop).release()
            }
        }
        return key
    }()

    deinit {
        pthread_cond_destroy(condition)
        condition.deallocate()
    }

    @objc(currentRunLoop)
    open class var current: RunLoop {
        if runLoopOnMainThread() != 0 {
            return mainLoop
        }
        if let made = pthread_getspecific(threadKey) {
            return Unmanaged<RunLoop>.fromOpaque(made).takeUnretainedValue()
        }
        let loop = RunLoop()
        pthread_setspecific(threadKey, Unmanaged.passRetained(loop).toOpaque())
        return loop
    }

    @objc(mainRunLoop)
    open class var main: RunLoop { mainLoop }

    open var currentMode: RunLoop.Mode? {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        return currentModeName.map { RunLoop.Mode(rawValue: $0) }
    }

    @objc
    open func getCFRunLoop() -> CFRunLoop {
        nashiUnimplemented("RunLoop.getCFRunLoop()")
    }

    @discardableResult
    open func limitDate(forMode mode: RunLoop.Mode) -> Date? {
        let name = mode.rawValue
        _ = pass(in: name, before: -.infinity)
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        if isEmpty(name) {
            return nil
        }
        // The date of the mode's first timer, one that is firing included, and the distant future
        // for no timer; a date of zero seconds is how the loop says "no timer" and reads the same.
        let seconds = modes[name]?.timers.first?.nextFireDate ?? 0
        return seconds == 0 ? Date.distantFuture : Date(timeIntervalSinceReferenceDate: seconds)
    }

    open func add(_ timer: Timer, forMode mode: RunLoop.Mode) {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        guard timer.valid, timer.loop == nil || timer.loop === self else {
            return
        }
        timer.loop = self
        for name in members(of: mode.rawValue) where !timer.modeNames.contains(name) {
            timer.modeNames.append(name)
            insert(timer, into: name)
        }
        signalWaiters()
    }

    open func add(_ aPort: Port, forMode mode: RunLoop.Mode) {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        for name in members(of: mode.rawValue) {
            if let index = modes[name]?.ports.firstIndex(where: { $0.port === aPort }) {
                modes[name]?.ports[index].count += 1
            } else {
                modes[name, default: RunLoopModeItems()].ports.append((aPort, 1))
            }
        }
    }

    open func remove(_ aPort: Port, forMode mode: RunLoop.Mode) {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        for name in members(of: mode.rawValue) {
            guard let index = modes[name]?.ports.firstIndex(where: { $0.port === aPort }) else {
                continue
            }
            modes[name]?.ports[index].count -= 1
            if modes[name]?.ports[index].count == 0 {
                modes[name]?.ports.remove(at: index)
            }
        }
    }

    @objc
    open func run() {
        while run(mode: .default, before: Date.distantFuture) {}
    }

    @discardableResult
    open func run(mode: RunLoop.Mode, before limitDate: Date) -> Bool {
        pass(in: mode.rawValue, before: limitDate.timeIntervalSinceReferenceDate) != .notStarted
    }

    open func run(until limitDate: Date) {
        let limit = limitDate.timeIntervalSinceReferenceDate
        while run(mode: .default, before: limitDate), RunLoopClock.now().seconds < limit {}
    }

    open func acceptInput(forMode mode: RunLoop.Mode, before limitDate: Date) {
        _ = pass(in: mode.rawValue, before: limitDate.timeIntervalSinceReferenceDate)
    }

    @objc(performBlock:)
    open func perform(_ block: @escaping @Sendable () -> Void) {
        queue(block, for: [RunLoop.Mode.common.rawValue])
    }

    open func perform(inModes modes: [RunLoop.Mode], block: @escaping @Sendable () -> Void) {
        if modes.isEmpty {
            fatalError("RunLoop.perform(inModes:block:): the modes of a block must have at least one element")
        }
        queue(block, for: modes.map(\.rawValue))
    }

    open func perform(_ aSelector: Selector, target: Any, argument arg: Any?, order: Int, modes: [RunLoop.Mode]) {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        lastMessageID += 1
        let message = RunLoopMessage(id: lastMessageID, selector: aSelector, target: target, argument: arg,
                                     order: min(UInt(bitPattern: order), UInt(Int.max)), modes: modes.map(\.rawValue))
        let index = messages.firstIndex { $0.order > message.order } ?? messages.count
        messages.insert(message, at: index)
        // A run that is waiting goes round for the message, unless the loop is sending its
        // messages now: one scheduled by a performed method waits for the next iteration.
        if !sendingMessages {
            wakePending = true
            signalWaiters()
        }
    }

    @objc(cancelPerformSelector:target:argument:)
    open func cancelPerform(_ aSelector: Selector, target: Any, argument arg: Any?) {
        let argument = arg.map { $0 as AnyObject }
        cancelMessages { scheduled in
            guard scheduled.selector == aSelector, RunLoop.equal(scheduled.target as AnyObject, target as AnyObject) else {
                return false
            }
            switch (scheduled.argument, argument) {
            case (nil, nil): return true
            case (let mine?, let given?): return RunLoop.equal(mine as AnyObject, given)
            default: return false
            }
        }
    }

    @objc(cancelPerformSelectorsWithTarget:)
    open func cancelPerformSelectors(withTarget target: Any) {
        cancelMessages { RunLoop.equal($0.target as AnyObject, target as AnyObject) }
    }

    // MARK: - The loop

    private func signalWaiters() {
        pthread_cond_broadcast(condition)
        if waitingForDispatch {
            runLoopSignalWakeFD(Self.mainWakeFD)
        }
    }

    /// Queues a block and wakes the loop, so that a run that is waiting goes round for it.
    private func queue(_ block: @escaping @Sendable () -> Void, for modes: [String]) {
        RunLoopLock.lock()
        blocks.append(RunLoopBlock(modes: modes, body: block))
        wakePending = true
        signalWaiters()
        RunLoopLock.unlock()
    }

    /// Whether a block or a message for `modes` is one for a run in the mode `name`.
    private func applies(_ modes: [String], to name: String) -> Bool {
        modes.contains(name) || (commonModes.contains(name) && modes.contains(RunLoop.Mode.common.rawValue))
    }

    /// The modes an item added under `name` goes into: every common mode for the common name.
    private func members(of name: String) -> [String] {
        name == RunLoop.Mode.common.rawValue ? commonModes.sorted() : [name]
    }

    /// Whether a run in the mode would have nothing to wait for. The main thread's loop always
    /// has something in its common modes: what the system puts on the main thread.
    private func isEmpty(_ name: String) -> Bool {
        if isMain && commonModes.contains(name) {
            return false
        }
        if let items = modes[name], !items.timers.isEmpty || !items.ports.isEmpty {
            return false
        }
        return !blocks.contains { applies($0.modes, to: name) }
    }

    private func pass(in name: String, before limit: TimeInterval) -> RunLoopPassEnd {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        if name == RunLoop.Mode.common.rawValue || isEmpty(name) {
            return .notStarted
        }
        let outer = (mode: currentModeName, sending: sendingMessages, limit: passLimit)
        currentModeName = name
        sendingMessages = false
        passLimit = limit
        Self.running.append(self)
        defer {
            (currentModeName, sendingMessages, passLimit) = outer
            if let index = Self.running.lastIndex(where: { $0 === self }) { Self.running.remove(at: index) }
        }
        _ = Self.clockSource
        SessionClock.shared?.changed()
        // A wake from before the run is for nothing the first iteration does not do anyway.
        wakePending = false
        let servicesDispatch = isMain && runLoopOnMainThread() != 0
            && commonModes.contains(name) && !drainingDispatch
        // In the probe host the main loop moves the session's clock, where it would wait.
        let driven = isMain ? SessionClock.shared.flatMap { $0.drivenByLoops ? $0 : nil } : nil
        while true {
            sendMessages(in: name)
            runBlocks(in: name)
            var limitReached = false
            var ranDueAtLimit = false
            while true {
                var now = RunLoopClock.now()
                var next = nextFire(in: name)
                if servicesDispatch {
                    // An expired limit still allows an already-ready input source.
                    let deadline = driven != nil || wakePending || !(now.seconds < limit)
                        ? now.nanoseconds : RunLoopClock.nanoseconds(limit - now.seconds, after: now)
                    waitingForDispatch = true
                    let dispatchReady = RunLoopClock.waitForDispatch(wakeFD: Self.mainWakeFD,
                                                                    until: driven != nil ? deadline : min(deadline, next ?? deadline),
                                                                    from: now)
                    waitingForDispatch = false
                    if dispatchReady {
                        drainDispatch()
                        runBlocks(in: name)
                        return .handledSource
                    }
                    now = RunLoopClock.now()
                    next = nextFire(in: name)
                }
                if wakePending {
                    wakePending = false
                    break
                }
                if let next, next <= now.nanoseconds {
                    break
                }
                if let driven, !ranDueAtLimit, runDue(driven) {
                    // What this queued is served once more, also where the run ends now.
                    ranDueAtLimit = !(now.seconds < limit)
                    continue
                }
                guard now.seconds < limit else {
                    limitReached = true
                    break
                }
                if let driven {
                    move(driven, before: limit, servicingDispatch: servicesDispatch)
                } else if !servicesDispatch {
                    let deadline = RunLoopClock.nanoseconds(limit - now.seconds, after: now)
                    let wanted = min(deadline, next ?? deadline)
                    if isMain && drainingDispatch, let clock = SessionClock.shared {
                        moveBlocked(clock, in: name, before: limit)
                    } else {
                        RunLoopClock.wait(on: condition, until: wanted)
                    }
                }
            }
            fireTimers(in: name)
            runBlocks(in: name)
            if limitReached || !(RunLoopClock.now().seconds < limit) {
                return .limitReached
            }
            if isEmpty(name) {
                return .finished
            }
        }
    }

    // MARK: - The session's clock

    /// The loops that are running, under the lock of the run loops.
    nonisolated(unsafe) private static var running: [RunLoop] = []

    private static let clockSource: Void = {
        if let clock = SessionClock.shared {
            let drivenByLoops = clock.drivenByLoops
            clock.addSource(next: { RunLoop.nextVirtualDeadline(drivenByLoops: drivenByLoops) },
                            wake: { RunLoop.wakeRunning() })
        }
    }()

    /// The earliest uptime a running loop waits for: a timer of its mode, or the limit of its run.
    private static func nextVirtualDeadline(drivenByLoops: Bool) -> Int64? {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        let now = RunLoopClock.now()
        return running.flatMap { loop -> [Int64] in
            var deadlines: [Int64] = []
            // The main loop cannot service another thread's overdue work.
            let futureOnly = drivenByLoops && !loop.isMain
            if let mode = loop.currentModeName,
               let next = loop.nextFire(in: mode, after: futureOnly ? now.nanoseconds : nil) {
                deadlines.append(next)
            }
            let remaining = loop.passLimit - now.seconds
            if remaining < RunLoopClock.intervalLimit, !futureOnly || remaining > 0 {
                deadlines.append(RunLoopClock.nanoseconds(remaining, after: now))
            }
            return deadlines
        }.min()
    }

    private static func wakeRunning() {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        for loop in running { loop.signalWaiters() }
    }

    /// Runs what is due on the clock. Called with the lock held.
    private func runDue(_ clock: SessionClock) -> Bool {
        RunLoopLock.unlock()
        defer { RunLoopLock.lock() }
        return clock.runDue()
    }

    /// A wait of the main loop of the probe host: the other threads finish what they do, which
    /// may queue work here, and then the clock goes to the next deadline or the run's limit.
    /// Called with the lock held.
    private func move(_ clock: SessionClock, before limit: TimeInterval, servicingDispatch: Bool) {
        RunLoopLock.unlock()
        clock.awaitThreads()
        let queued = servicingDispatch && runLoopDispatchIsReady()
        RunLoopLock.lock()
        if queued || wakePending { return }
        let now = RunLoopClock.now()
        let end = limit - now.seconds < RunLoopClock.intervalLimit
            ? RunLoopClock.nanoseconds(limit - now.seconds, after: now) : nil
        RunLoopLock.unlock()
        let progressed = clock.move(toward: end)
        RunLoopLock.lock()
        if !progressed && !wakePending {
            RunLoopClock.waitBriefly(on: condition)
        }
    }

    /// A wait of the main loop run from inside a block of the main queue: the driver cannot run
    /// and no command can be served, so only the loop can move the clock, in either mode. It goes
    /// to the next timer, limit or queued block; with none of them another thread has to wake
    /// the loop. Called with the lock held.
    private func moveBlocked(_ clock: SessionClock, in name: String, before limit: TimeInterval) {
        RunLoopLock.unlock()
        clock.awaitThreads()
        RunLoopLock.lock()
        if wakePending { return }
        let now = RunLoopClock.now()
        var ends = nextFire(in: name).map { [$0] } ?? []
        if limit - now.seconds < RunLoopClock.intervalLimit {
            ends.append(RunLoopClock.nanoseconds(limit - now.seconds, after: now))
        }
        RunLoopLock.unlock()
        let moved = clock.advanceForWait(until: ends.min())
        RunLoopLock.lock()
        if !moved && !wakePending {
            RunLoopClock.waitBriefly(on: condition)
        }
    }

    private func drainDispatch() {
        drainingDispatch = true
        RunLoopLock.unlock()
        runLoopDrainDispatch()
        RunLoopLock.lock()
        drainingDispatch = false
    }

    /// Sends the messages that are scheduled for the mode now, lowest order first. One that is
    /// cancelled before its turn is not sent; one that is scheduled meanwhile waits for the next
    /// iteration, which scheduling it does not bring about.
    private func sendMessages(in name: String) {
        let scheduled = messages.filter { applies($0.modes, to: name) }.map(\.id)
        sendingMessages = true
        defer { sendingMessages = false }
        for id in scheduled {
            guard let index = messages.firstIndex(where: { $0.id == id }) else {
                continue
            }
            var message: RunLoopMessage? = messages.remove(at: index)
            RunLoopLock.unlock()
            message?.send()
            message = nil
            RunLoopLock.lock()
        }
    }

    /// Runs the blocks that are queued for the mode now, in the order they were queued. A block
    /// queued meanwhile waits for the next time.
    private func runBlocks(in name: String) {
        var queued = blocks
        blocks = []
        var kept: [RunLoopBlock] = []
        for index in queued.indices {
            guard applies(queued[index].modes, to: name) else {
                kept.append(queued[index])
                continue
            }
            var body: (@Sendable () -> Void)? = queued[index].body
            queued[index].body = {}
            RunLoopLock.unlock()
            body?()
            body = nil
            RunLoopLock.lock()
        }
        blocks = kept + blocks
    }

    /// When the first timer of the mode that is not firing is due.
    private func nextFire(in name: String, after cutoff: Int64? = nil) -> Int64? {
        modes[name]?.timers.first { timer in
            !timer.firing && (cutoff.map { timer.fireNanoseconds > $0 } ?? true)
        }?.fireNanoseconds
    }

    private func fireTimers(in name: String) {
        let now = RunLoopClock.now().nanoseconds
        var due = modes[name]?.timers.filter { $0.fireNanoseconds <= now } ?? []
        for index in due.indices {
            let timer = due[index]
            guard timer.valid, !timer.firing, timer.fireNanoseconds <= now, timer.loop === self else {
                continue
            }
            timer.firing = true
            let scheduled = timer.fireNanoseconds
            RunLoopLock.unlock()
            timer.callOut()
            RunLoopLock.lock()
            timer.firing = false
            if !timer.repeats {
                timer.invalidateNow()
            } else if timer.valid, timer.fireNanoseconds <= scheduled {
                timer.schedule(after: scheduled)
                reposition(timer)
            }
        }
        RunLoopLock.unlock()
        if !due.isEmpty { SessionClock.shared?.taken() }
        due.removeAll()
        RunLoopLock.lock()
    }

    private func insert(_ timer: Timer, into name: String) {
        _ = Self.clockSource
        SessionClock.shared?.changed()
        var items = modes[name] ?? RunLoopModeItems()
        let index = items.timers.firstIndex { $0.fireNanoseconds > timer.fireNanoseconds } ?? items.timers.count
        items.timers.insert(timer, at: index)
        modes[name] = items
    }

    /// Puts a timer whose fire time has changed where it belongs in each of its modes.
    internal func reposition(_ timer: Timer) {
        for name in timer.modeNames {
            modes[name]?.timers.removeAll { $0 === timer }
            insert(timer, into: name)
        }
        signalWaiters()
    }

    /// Takes a timer out of every mode it is in.
    internal func remove(_ timer: Timer) {
        for name in timer.modeNames {
            modes[name]?.timers.removeAll { $0 === timer }
        }
    }

    private static func equal(_ one: AnyObject, _ other: AnyObject) -> Bool {
        one === other || one.isEqual(other)
    }

    /// Takes the scheduled messages for which `matches` holds off the loop. `matches` may call
    /// out (`isEqual(_:)`), so it is asked without the lock.
    private func cancelMessages(where matches: (RunLoopMessage) -> Bool) {
        RunLoopLock.lock()
        let scheduled = messages
        RunLoopLock.unlock()
        let cancelled = Set(scheduled.filter(matches).map(\.id))
        RunLoopLock.lock()
        var dropped = messages.filter { cancelled.contains($0.id) }
        messages.removeAll { cancelled.contains($0.id) }
        RunLoopLock.unlock()
        dropped.removeAll()
    }

    /// The text of `description`: the loop, its modes and what each holds, and the reading of
    /// the clock it was made at.
    fileprivate func describe() -> String {
        RunLoopLock.lock()
        defer { RunLoopLock.unlock() }
        let now = RunLoopClock.now()
        let address = String(UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()), radix: 16)
        let held = modes.keys.sorted().map { name in
            "\(name): \(modes[name]?.timers.count ?? 0) timers, \(modes[name]?.ports.count ?? 0) ports"
        }
        return "<NSRunLoop: 0x\(address)>{current mode = \(currentModeName ?? "(none)"), common modes = \(commonModes.sorted()), "
            + "modes = [\(held.joined(separator: "; "))], currently \(now.seconds) (\(now.nanoseconds))}"
    }
}

@_cdecl("_NashiRunLoopDescription")
internal func runLoopDescription(_ loop: RunLoop) -> NSString {
    loop.describe()._bridgeToObjectiveC()
}

extension RunLoop {
    public typealias Mode = __NSRunLoopMode
}

extension RunLoop.Mode {
    public static let `default` = RunLoop.Mode(rawValue: "kCFRunLoopDefaultMode")

    public static let common = RunLoop.Mode(rawValue: "kCFRunLoopCommonModes")
}

// https://developer.apple.com/documentation/foundation/port: the class alone, as the type of the
// two members of RunLoop that take a port. Its own members are not declared.
@objc(NSPort)
open class Port: NSObject {
    public override init() {
        super.init()
    }
}
