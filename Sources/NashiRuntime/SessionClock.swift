// SPDX-License-Identifier: Apache-2.0
// The virtual clock of a session of `nashi run`: docs/spec/NashiHost/VirtualClock.md.

#if canImport(Glibc)
import Dispatch
import Glibc

/// One timeline that moves only when the driver moves it, or with the machine's in the realtime
/// mode and, in the settled mode, while a live client's finger is down. `uptime` orders and measures
/// everything that waits; the wall time that `Date()` reads is a fixed distance from it,
/// which only `set` changes.
public final class SessionClock: @unchecked Sendable {
    public enum Mode: String, Sendable {
        case settled, manual, realtime
    }

    /// Nil in a program that neither `nashi run` nor the runner of target probes started: it keeps
    /// the machine's time.
    public static let shared: SessionClock? = {
        switch getenv("NASHI_CLOCK").map({ String(cString: $0) }) {
        case "virtual": SessionClock(drivenByLoops: false)
        case "loops": SessionClock(drivenByLoops: true)
        default: nil
        }
    }()

    /// Whether the main run loop moves the clock itself and no driver runs: the probe host,
    /// which serves no command and takes no input.
    public let drivenByLoops: Bool

    /// 2026-01-01T12:00:00Z, in seconds since the reference date.
    private static let startWallNanoseconds: Int64 = 788_961_600 * 1_000_000_000
    private static let startUptime: Int64 = 1_000 * 1_000_000_000
    /// How far a reading moves the clock of the probe host: the least a `Date` of today holds.
    private static let reading: Int64 = 1_000
    /// How far one input lets the settled clock go: 5 virtual seconds, and a microsecond for
    /// the rounding of a deadline that lies just there.
    private static let window: Int64 = 5_000_001_000
    /// The most deadlines one explicit advance stops at; what is left of it is one step, and a
    /// repeating timer fires once for all of it.
    private static let steps = 20_000
    /// The real time the driver gives other threads before it moves the clock or rests.
    private static let quiet = 20_000_000
    private static let turn = 1_000_000
    /// How often the driver looks for what has come due while the clock runs with the machine's,
    /// and whether the owner of a due timer has taken it where that owner did not say so.
    private static let tick = 4_000_000
    /// The turns a source is given to take what it is due for.
    private static let patience = 2_000
    /// The turns of the watch an owner is given to take what a stepping clock moved to.
    private static let watches = 100

    private struct Item {
        var deadline: Int64
        var id: UInt64
        /// Whether all the action does is to queue on the main queue.
        var queuesOnMain: Bool
        var action: @Sendable () -> Void
    }

    private struct Source {
        var next: @Sendable () -> Int64?
        var wake: @Sendable () -> Void
    }

    private let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
    private var uptime = SessionClock.startUptime
    private var offset = SessionClock.startWallNanoseconds - SessionClock.startUptime
    private var currentMode = Mode.settled
    private var fingerDown = false
    /// Where the machine's clock stood when `uptime` was last brought up to it; nil while the
    /// clock stands until the driver moves it.
    private var runningSince: Int64?
    /// Whether `uptime` moves with the machine's clock now. An advance under way moves it from
    /// deadline to deadline, and makes up for the machine's time it took when it has ended.
    private var running: Bool { runningSince != nil && target == nil }
    private var items: [Item] = []
    private var lastItem: UInt64 = 0
    /// What each timer source was last set to wait for.
    private var timers: [UInt: UInt64] = [:]
    private var sources: [Source] = []
    private var windowEnd = SessionClock.startUptime + SessionClock.window
    private var target: Int64?
    private var targetSteps = 0
    /// Who waits for the clock to rest; a running one releases them once what was due by
    /// `until` has run, since it never rests.
    private var waiters: [(until: Int64, done: @Sendable () -> Void)] = []
    private var driving = false
    private var quietDone = false
    /// An input or the launch has set work going that the driver has not yet given its time.
    private var stirred = true
    private var spins = 0
    private var busyTurns = 0
    private var timer: (any DispatchSourceTimer)?
    /// Whether the next turn of the driver is the owner's to ask for, by `taken`.
    private var awaitingOwner = false
    /// Asks for that turn when the owner does not, as long as the driver steps.
    private var watch: (any DispatchSourceTimer)?
    /// How often the stepping driver has asked for its next turn after a real wait, those for
    /// threads at work left out: as often on a busy machine as on an idle one.
    private var steppingWaits = 0

    /// Where `DispatchTime` stood when the session began.
    private let dispatchStart = Libdispatch.shared.time(0, 0)

    init(drivenByLoops: Bool) {
        self.drivenByLoops = drivenByLoops
        // A probe's dates are those of the day it runs, as on the simulator: the text of a date
        // near `Date()` is compared with one recorded there.
        if drivenByLoops {
            var time = timespec()
            clock_gettime(CLOCK_REALTIME, &time)
            offset = (Int64(time.tv_sec) - 978_307_200) * 1_000_000_000 + Int64(time.tv_nsec) - uptime
        }
        // Recursive: the driver arms its timer with the lock held, which comes back through the
        // replacement of `dispatch_source_set_timer` below.
        var attributes = pthread_mutexattr_t()
        pthread_mutexattr_init(&attributes)
        pthread_mutexattr_settype(&attributes, CInt(PTHREAD_MUTEX_RECURSIVE))
        pthread_mutex_init(lock, &attributes)
        pthread_mutexattr_destroy(&attributes)
        redirectConcurrencyClock()
    }

    private func locked<T>(_ body: () -> T) -> T {
        pthread_mutex_lock(lock)
        defer { pthread_mutex_unlock(lock) }
        if let since = runningSince, target == nil {
            let machine = Self.machineTime()
            uptime += machine - since
            runningSince = machine
        }
        return body()
    }

    private static func machineTime() -> Int64 {
        var time = timespec()
        clock_gettime(CLOCK_MONOTONIC, &time)
        return Int64(time.tv_sec) * 1_000_000_000 + Int64(time.tv_nsec)
    }

    /// Called with the lock held, after the finger or the mode has changed.
    private func startOrStopRunning() {
        let follows = currentMode == .realtime || fingerDown && currentMode == .settled
        runningSince = follows ? runningSince ?? Self.machineTime() : nil
    }

    // MARK: Reading

    /// Nanoseconds of uptime and, in seconds since the reference date, the wall time.
    public func now() -> (uptime: Int64, wall: Double) {
        locked {
            // No two readings of a clock are the same, and code counts on it: a date made
            // from one reading lies behind the next.
            if drivenByLoops { uptime += Self.reading }
            let wall = uptime + offset
            return (uptime, Double(wall / 1_000_000_000) + Double(wall % 1_000_000_000) * 1.0e-9)
        }
    }

    public var mode: Mode { locked { currentMode } }

    fileprivate var waitsOfStepping: Int { locked { steppingWaits } }

    /// The clock on the scale of `DispatchTime.uptimeNanoseconds`.
    fileprivate var dispatchUptimeNanoseconds: UInt64 {
        locked { dispatchStart + UInt64(uptime - Self.startUptime) }
    }

    /// The wall time in nanoseconds since 1970.
    fileprivate var unixNanoseconds: Int64 {
        locked { uptime + offset + 978_307_200 * 1_000_000_000 }
    }

    /// What Swift concurrency reads from the machine's clock `id`, or nil for a clock it keeps.
    func concurrencyNanoseconds(of id: clockid_t) -> Int64? {
        switch id {
        case CLOCK_BOOTTIME, CLOCK_MONOTONIC: Int64(dispatchUptimeNanoseconds)
        case CLOCK_REALTIME: unixNanoseconds
        default: nil
        }
    }

    /// How far `time`, on the scale of `DispatchTime`, lies ahead; nothing when it has passed.
    public func nanoseconds(until time: DispatchTime) -> Int64 {
        let now = dispatchUptimeNanoseconds, then = time.uptimeNanoseconds
        return then > now ? Int64(clamping: then - now) : 0
    }

    // MARK: What waits for the clock

    /// Something outside this file that waits: `next` gives the earliest uptime it waits for
    /// and `wake` makes it look at the clock again.
    public func addSource(next: @escaping @Sendable () -> Int64?, wake: @escaping @Sendable () -> Void) {
        locked { sources.append(Source(next: next, wake: wake)) }
    }

    /// A source has a new deadline.
    public func changed() {
        kick()
    }

    /// A source has run what it was due for.
    public func taken() {
        locked {
            guard awaitingOwner else { return }
            awaitingOwner = false
            goOn()
        }
    }

    /// Runs `action`, on the driver's thread, when the clock has moved `nanoseconds` on.
    @discardableResult
    public func schedule(after nanoseconds: Int64, _ action: @escaping @Sendable () -> Void) -> UInt64 {
        schedule(after: nanoseconds, queuesOnMain: false, action)
    }

    @discardableResult
    fileprivate func schedule(after nanoseconds: Int64, queuesOnMain: Bool,
                              _ action: @escaping @Sendable () -> Void) -> UInt64 {
        let id = locked {
            lastItem += 1
            let (sum, overflow) = uptime.addingReportingOverflow(max(0, nanoseconds))
            let deadline = overflow ? Int64.max : sum
            let index = items.firstIndex { $0.deadline > deadline } ?? items.count
            items.insert(Item(deadline: deadline, id: lastItem, queuesOnMain: queuesOnMain, action: action), at: index)
            return lastItem
        }
        kick()
        return id
    }

    public func cancel(_ id: UInt64) {
        // What the action holds is released after the lock is left.
        let removed = locked { () -> [Item] in
            let removed = items.filter { $0.id == id }
            items.removeAll { $0.id == id }
            return removed
        }
        _ = removed
    }

    fileprivate func scheduleTimer(of source: UnsafeMutableRawPointer, after nanoseconds: Int64,
                                   _ action: @escaping @Sendable () -> Void) {
        let id = schedule(after: nanoseconds, action)
        locked { timers[UInt(bitPattern: source)] = id }
    }

    fileprivate func cancelTimer(of source: UnsafeMutableRawPointer) {
        if let id = locked({ timers.removeValue(forKey: UInt(bitPattern: source)) }) { cancel(id) }
    }

    /// Runs `action` after `first` nanoseconds and then every `interval` until it is cancelled.
    public func repeating(after first: Int64, every interval: Int64,
                          _ action: @escaping @Sendable () -> Void) -> Repetition {
        let repetition = Repetition()
        rearm(repetition, after: first, every: max(1, interval), action)
        return repetition
    }

    private func rearm(_ repetition: Repetition, after nanoseconds: Int64, every interval: Int64,
                         _ action: @escaping @Sendable () -> Void) {
        schedule(after: nanoseconds) { [self] in
            guard !repetition.isCancelled else { return }
            rearm(repetition, after: interval, every: interval, action)
            action()
        }
    }

    public final class Repetition: @unchecked Sendable {
        private let lock = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        private var cancelled = false

        fileprivate init() {
            pthread_mutex_init(lock, nil)
        }

        deinit {
            pthread_mutex_destroy(lock)
            lock.deallocate()
        }

        fileprivate var isCancelled: Bool {
            pthread_mutex_lock(lock)
            defer { pthread_mutex_unlock(lock) }
            return cancelled
        }

        public func cancel() {
            pthread_mutex_lock(lock)
            cancelled = true
            pthread_mutex_unlock(lock)
        }
    }

    // MARK: Moving

    /// An input has reached the app: the settled clock may go 5 seconds from here.
    public func openWindow() {
        locked {
            windowEnd = uptime + Self.window
            quietDone = false
            stirred = true
        }
        kick()
    }

    /// A live client's first finger has come down or its last one is gone. In the settled mode
    /// the clock runs with the machine's in between, and after it settles as after an input.
    public func fingerIsDown(_ down: Bool) {
        let changed = locked {
            guard fingerDown != down else { return false }
            fingerDown = down
            startOrStopRunning()
            if !down {
                windowEnd = uptime + Self.window
                stirred = true
            }
            quietDone = false
            return true
        }
        if changed { kick() }
    }

    /// Waits in real time until no other thread has work, as the driver does before it moves the
    /// clock; a thread that never stops is given up on.
    public func awaitThreads() {
        var turns = 0
        while Self.othersAtWork() && turns < Self.patience {
            usleep(useconds_t(Self.turn / 1_000))
            turns += 1
        }
    }

    /// Moves the clock for a wait that nothing else can end, where the driver cannot run: to
    /// `deadline` or to the first queued block before it, and runs what is then due. False when
    /// there is neither, and while the clock runs by itself and nothing is due yet.
    public func advanceForWait(until deadline: Int64?) -> Bool {
        let taken: (due: [Item], watchers: [Source])? = locked {
            guard let next = [deadline, items.first?.deadline].compactMap({ $0 }).min(),
                  !running || next <= uptime else { return nil }
            uptime = max(uptime, next)
            return (takeDue(), sources)
        }
        guard let taken else { return false }
        for item in taken.due { item.action() }
        for source in taken.watchers { source.wake() }
        return true
    }

    /// Runs the blocks that are due, without moving the clock. False when there are none.
    public func runDue() -> Bool {
        let due = locked { takeDue() }
        for item in due { item.action() }
        return !due.isEmpty
    }

    /// Moves the clock to the first deadline ahead: a queued block's, a source's, or `limit`.
    /// Nothing runs: the owners are woken, and what is due is taken by them and by `runDue`,
    /// so that a timer of a run loop fires before a block of a queue. Returns true when the
    /// clock moved or a deadline is already due, so the caller can service it without waiting.
    public func move(toward limit: Int64?) -> Bool {
        enum Progress { case due, moved, idle }
        let watchers = locked { sources }
        let waiting = watchers.compactMap { $0.next() }.min()
        let progress = locked { () -> Progress in
            guard let next = [waiting, items.first?.deadline, limit].compactMap({ $0 }).min() else {
                return .idle
            }
            guard next > uptime else { return .due }
            uptime = next
            return .moved
        }
        if progress == .moved {
            for source in watchers { source.wake() }
        }
        return progress != .idle
    }

    /// Takes the blocks that are due off the queue. Called with the lock held.
    private func takeDue() -> [Item] {
        let count = items.firstIndex { $0.deadline > uptime } ?? items.count
        let due = Array(items.prefix(count))
        items.removeFirst(count)
        return due
    }

    /// Calls `done` on the main queue once nothing more is due within the clock's reach.
    public func rest(_ done: @escaping @Sendable () -> Void) {
        locked {
            waiters.append((target ?? uptime, done))
            quietDone = false
        }
        kick()
    }

    /// Moves the clock `nanoseconds` on, stopping at each deadline on the way.
    public func advance(by nanoseconds: Int64, _ done: @escaping @Sendable () -> Void) {
        locked {
            let (sum, overflow) = uptime.addingReportingOverflow(max(0, nanoseconds))
            target = overflow ? Int64.max / 2 : sum
            targetSteps = 0
            windowEnd = uptime
        }
        rest(done)
    }

    /// Makes the wall time `seconds` since the reference date. Forward is an advance; backward
    /// changes what `Date()` reads and leaves what is waited for as far off as it was.
    public func set(wall seconds: Double, _ done: @escaping @Sendable () -> Void) {
        let wanted = Int64(seconds * 1.0e9)
        let forward: Int64 = locked {
            let difference = wanted - (uptime + offset)
            if difference < 0 { offset += difference }
            return max(0, difference)
        }
        advance(by: forward, done)
    }

    public func setMode(_ mode: Mode, _ done: @escaping @Sendable () -> Void) {
        locked {
            currentMode = mode
            startOrStopRunning()
            windowEnd = uptime
        }
        rest(done)
    }

    // MARK: The driver

    private func kick() {
        guard !drivenByLoops else { return }
        locked {
            guard !driving else { return }
            driving = true
            quietDone = false
            arm(Self.quiet)
        }
    }

    /// Calls `step` on the main queue after `nanoseconds` of real time, behind what is queued
    /// there by then. Called with the lock held.
    /// A repeating timer source that the next turn cancels: the replacements below take
    /// `dispatch_after` and timers that fire once.
    private func arm(_ nanoseconds: Int) {
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now() + .nanoseconds(nanoseconds), repeating: .seconds(3600))
        source.setEventHandler { [self] in DispatchQueue.main.async { [self] in step() } }
        timer?.cancel()
        timer = source
        source.resume()
    }

    /// The next turn behind what is queued on the main queue, with no wait. Called with the lock held.
    private func goOn() {
        DispatchQueue.main.async { [self] in step() }
    }

    /// Leaves the next turn to the owner of a due timer: a real wait for each of them, and for the
    /// thread of libdispatch that arming a timer wakes, would cost more than what is run.
    /// Called with the lock held.
    private func awaitOwner() {
        awaitingOwner = true
        guard watch == nil else { return }
        let source = DispatchSource.makeTimerSource(queue: .main)
        source.schedule(deadline: .now() + .nanoseconds(Self.tick), repeating: .nanoseconds(Self.tick))
        source.setEventHandler { [self] in DispatchQueue.main.async { [self] in watched() } }
        watch = source
        source.resume()
    }

    private func watched() {
        let due = locked {
            defer { awaitingOwner = false }
            return awaitingOwner
        }
        if due { step() }
    }

    private func step() {
        // A clock that runs with the machine's waits for no thread.
        if locked({ running }) { return move() }
        // What an input queued has run by now; other threads are given their time to say what
        // they wait for before the clock moves.
        let wait = locked { () -> Bool in
            guard stirred else { return false }
            stirred = false
            arm(Self.quiet)
            return true
        }
        if wait { return }
        if waitForThreads() { return }
        // What the now idle threads queued on the main queue runs first.
        DispatchQueue.main.async { [self] in move() }
    }

    /// Nothing moves while another thread has work, however long the machine takes to run it: true
    /// when another turn has been armed for that. A thread that never stops is given up on.
    private func waitForThreads() -> Bool {
        let working = Self.othersAtWork()
        return locked {
            guard working else { return false }
            guard busyTurns < Self.patience else { return false }
            busyTurns += 1
            arm(Self.turn)
            return true
        }
    }

    private func move() {
        if locked({ !running }) && waitForThreads() { return }
        locked { busyTurns = 0 }
        let watchers = locked { sources }
        let waiting = watchers.compactMap { $0.next() }.min()
        var due: [Item] = []
        var finished: [@Sendable () -> Void] = []
        var goingOn = false
        var waitsForOwner = false
        let rested: Bool = locked {
            let running = self.running
            awaitingOwner = false
            if running {
                // What is due now was taken in an earlier turn and has run by this one.
                let earliest = [items.first?.deadline, spins < Self.patience ? waiting : nil].compactMap { $0 }.min()
                let released = { (waiter: (until: Int64, done: @Sendable () -> Void)) in
                    earliest.map { waiter.until < $0 } ?? true
                }
                finished = waiters.filter(released).map(\.done)
                waiters.removeAll(where: released)
            }
            // What a source is due for is taken by its owner first, so that at one deadline a
            // timer of a run loop fires before a block of a queue. An owner that cannot take it
            // (a callout that runs the loop again) is given up on. A running clock does not hold
            // back a block that came due before it: a fast timer is due at every turn.
            if let waiting, waiting <= uptime, !running || items.first.map({ waiting <= $0.deadline }) ?? true {
                if spins < (running ? Self.patience : Self.watches) {
                    spins += 1
                    if !running {
                        awaitOwner()
                        waitsForOwner = true
                    }
                    return false
                }
            } else {
                spins = 0
            }
            due = takeDue()
            if !due.isEmpty {
                quietDone = false
                // The next turn, queued behind them, runs when they have run.
                goingOn = due.allSatisfy(\.queuesOnMain)
                return false
            }
            if running { return true }
            let limit = target ?? (currentMode == .settled ? windowEnd : uptime)
            let next = [items.first?.deadline, waiting.flatMap { $0 > uptime ? $0 : nil }].compactMap { $0 }.min()
            if let next, next <= limit {
                if target != nil {
                    targetSteps += 1
                }
                uptime = targetSteps > Self.steps ? limit : next
                quietDone = false
                goingOn = true
                return false
            }
            if !quietDone {
                quietDone = true
                return false
            }
            if let end = target {
                uptime = max(uptime, end)
                target = nil
                quietDone = false
                return false
            }
            driving = false
            timer?.cancel()
            timer = nil
            watch?.cancel()
            watch = nil
            finished = waiters.map(\.done)
            waiters = []
            return true
        }
        if !rested {
            for item in due { item.action() }
            for source in watchers { source.wake() }
        }
        // A clock that runs by itself brings more due, so the driver goes on.
        locked {
            if self.running {
                watch?.cancel()
                watch = nil
                arm(spins > 0 && spins < Self.patience ? Self.turn / 5 : Self.tick)
            } else if goingOn {
                goOn()
            } else if !rested && !waitsForOwner {
                steppingWaits += 1
                arm(quietDone ? Self.quiet : Self.turn)
            }
        }
        for done in finished { done() }
    }

    /// Whether a thread of the process other than the main one, which runs the driver, runs or
    /// waits for a CPU or a disk (proc_pid_stat(5), the state field).
    private static func othersAtWork() -> Bool {
        guard let directory = opendir("/proc/self/task") else { fatalError("SessionClock: cannot list the threads") }
        defer { closedir(directory) }
        let main = String(getpid())
        while let entry = readdir(directory) {
            let name = withUnsafeBytes(of: entry.pointee.d_name) { String(decoding: $0.prefix { $0 != 0 }, as: UTF8.self) }
            if name == main || name.hasPrefix(".") { continue }
            // A thread may end between the listing and the reading.
            let file = open("/proc/self/task/\(name)/stat", O_RDONLY | O_CLOEXEC)
            if file < 0 { continue }
            var bytes = [UInt8](repeating: 0, count: 256)
            let count = read(file, &bytes, bytes.count)
            close(file)
            // The state follows the name, which is in parentheses and may hold any byte.
            guard count > 0, let end = bytes[..<count].lastIndex(of: UInt8(ascii: ")")), end + 2 < count else { continue }
            if bytes[end + 2] == UInt8(ascii: "R") || bytes[end + 2] == UInt8(ascii: "D") { return true }
        }
        return false
    }
}

// MARK: - What Foundation's value types read

/// The wall time in seconds since the reference date, or NaN where the machine's clock holds.
@_cdecl("_NashiSessionWallTime")
public func nashiSessionWallTime() -> Double {
    SessionClock.shared?.now().wall ?? .nan
}

/// The uptime in seconds, or NaN where the machine's clock holds.
@_cdecl("_NashiSessionUptime")
public func nashiSessionUptime() -> Double {
    guard let clock = SessionClock.shared else { return .nan }
    return Double(clock.now().uptime) * 1.0e-9
}

/// The real waits of the stepping driver, for a test of what an advance costs; -1 where the machine's clock holds.
@_cdecl("_NashiSessionSteppingWaits")
public func nashiSessionSteppingWaits() -> Int {
    SessionClock.shared?.waitsOfStepping ?? -1
}

// MARK: - Dispatch in a session

// In a session `now` is the session's for libdispatch and for Swift concurrency, so that
// `.now() + d` is `d` ahead whatever time the machine takes to pass it on. `DispatchTime.now()`
// and `DispatchWallTime.now()` of the Dispatch overlay end in `dispatch_time` and
// `dispatch_walltime`; the clocks of Swift concurrency are redirected in SessionConcurrencyClock.swift.
// What waits for the virtual clock is `dispatch_after`, `dispatch_after_f` and a timer source that
// fires once, which is how the pinned toolchain's sleeps end
// (Tests/NashiBuildTests/test_virtual_clock.py holds each form to the clock). Everything else that
// takes a deadline waits in the machine's time: `machineDeadline` converts it. These functions stand
// before libdispatch's in the search order of a program that links NashiRuntime, and hand on to
// them where no clock is virtual.

private typealias AfterBlock = @convention(c) (UInt64, UnsafeMutableRawPointer, UnsafeMutableRawPointer) -> Void
private typealias Work = @convention(c) (UnsafeMutableRawPointer?) -> Void
private typealias SetTimer = @convention(c) (UnsafeMutableRawPointer, UInt64, UInt64, UInt64) -> Void
private typealias AfterFunction = @convention(c) (UInt64, UnsafeMutableRawPointer, UnsafeMutableRawPointer?, Work) -> Void
private typealias Time = @convention(c) (UInt64, Int64) -> UInt64
private typealias WallTime = @convention(c) (UnsafePointer<timespec>?, Int64) -> UInt64
private typealias Wait = @convention(c) (UnsafeMutableRawPointer, UInt64) -> Int

/// What the calls above need of libdispatch and the blocks runtime.
private struct Libdispatch: @unchecked Sendable {
    let time: Time
    let wallTime: WallTime
    let semaphoreWait: Wait
    let groupWait: Wait
    let after: AfterBlock
    let afterFunction: AfterFunction
    let setTimer: SetTimer
    let async: @convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer) -> Void
    let asyncFunction: @convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer?, Work) -> Void
    let retain: @convention(c) (UnsafeMutableRawPointer) -> Void
    let release: @convention(c) (UnsafeMutableRawPointer) -> Void
    let copyBlock: @convention(c) (UnsafeMutableRawPointer) -> UnsafeMutableRawPointer
    let releaseBlock: @convention(c) (UnsafeMutableRawPointer) -> Void
    let globalQueue: @convention(c) (Int, UInt) -> UnsafeMutableRawPointer
    let mainQueue: UnsafeMutableRawPointer

    static let shared: Libdispatch = {
        func symbol<T>(_ name: String, in library: String, as type: T.Type) -> T {
            guard let handle = dlopen(library, RTLD_LAZY), let address = dlsym(handle, name) else {
                fatalError("SessionClock: \(library) has no \(name)")
            }
            return unsafeBitCast(address, to: type)
        }
        let dispatch = "libdispatch.so", blocks = "libBlocksRuntime.so"
        return Libdispatch(
            time: symbol("dispatch_time", in: dispatch, as: Time.self),
            wallTime: symbol("dispatch_walltime", in: dispatch, as: WallTime.self),
            semaphoreWait: symbol("dispatch_semaphore_wait", in: dispatch, as: Wait.self),
            groupWait: symbol("dispatch_group_wait", in: dispatch, as: Wait.self),
            after: symbol("dispatch_after", in: dispatch, as: AfterBlock.self),
            afterFunction: symbol("dispatch_after_f", in: dispatch, as: AfterFunction.self),
            setTimer: symbol("dispatch_source_set_timer", in: dispatch, as: SetTimer.self),
            async: symbol("dispatch_async", in: dispatch, as: (@convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer) -> Void).self),
            asyncFunction: symbol("dispatch_async_f", in: dispatch, as: (@convention(c) (UnsafeMutableRawPointer, UnsafeMutableRawPointer?, Work) -> Void).self),
            retain: symbol("dispatch_retain", in: dispatch, as: (@convention(c) (UnsafeMutableRawPointer) -> Void).self),
            release: symbol("dispatch_release", in: dispatch, as: (@convention(c) (UnsafeMutableRawPointer) -> Void).self),
            copyBlock: symbol("_Block_copy", in: blocks, as: (@convention(c) (UnsafeMutableRawPointer) -> UnsafeMutableRawPointer).self),
            releaseBlock: symbol("_Block_release", in: blocks, as: (@convention(c) (UnsafeMutableRawPointer) -> Void).self),
            globalQueue: symbol("dispatch_get_global_queue", in: dispatch, as: (@convention(c) (Int, UInt) -> UnsafeMutableRawPointer).self),
            mainQueue: symbol("_dispatch_main_q", in: dispatch, as: UnsafeMutableRawPointer.self))
    }()
}

/// The machine's `DispatchTime.now()`, in a session too, for a limit on what answers outside the
/// app, as a server.
public func nashiMachineNow() -> DispatchTime {
    DispatchTime(uptimeNanoseconds: Libdispatch.shared.time(0, 0))
}

/// Runs `action` on a global queue once the machine's clock has reached `deadline`, a time made
/// from `nashiMachineNow()`.
public func nashiAfterMachineTime(_ deadline: DispatchTime, _ action: @escaping @Sendable () -> Void) {
    let dispatch = Libdispatch.shared
    let block: @convention(block) () -> Void = action
    withExtendedLifetime(block) {
        dispatch.after(deadline.rawValue, dispatch.globalQueue(0, 0), unsafeBitCast(block, to: UnsafeMutableRawPointer.self))
    }
}

/// The clock bit of a `dispatch_time_t`, as the values of the pinned toolchain's libdispatch read:
/// a clear top bit is uptime, the top bit alone the monotonic clock, the top two bits wall time
/// negated. A session has one uptime for both of the first two.
private let monotonicTime: UInt64 = 1 << 63
private let wallTimeBits: UInt64 = 3 << 62
/// `DISPATCH_WALLTIME_NOW` (dispatch/time.h), the base that has `dispatch_time` read the wall clock.
private let wallTimeNow: UInt64 = ~1

/// The nanoseconds from the session's now to `when`; nil for `DISPATCH_TIME_FOREVER`.
private func delay(until when: UInt64, on clock: SessionClock) -> Int64? {
    if when == UInt64.max { return nil }
    if when == 0 { return 0 }
    let left: Int64
    if when & wallTimeBits == wallTimeBits {
        left = (0 &- Int64(bitPattern: when)) - clock.unixNanoseconds
    } else {
        left = Int64(bitPattern: when & ~monotonicTime) - Int64(bitPattern: clock.dispatchUptimeNanoseconds)
    }
    return max(0, left)
}

/// `when`, a time of the session's, as far from the machine's now as it is from the session's: what
/// libdispatch is given to wait for in the machine's time.
private func machineDeadline(_ when: UInt64) -> UInt64 {
    guard let clock = SessionClock.shared, when != 0, let left = delay(until: when, on: clock) else { return when }
    let dispatch = Libdispatch.shared
    if left == 0 { return 0 }
    if when & wallTimeBits == wallTimeBits { return dispatch.wallTime(nil, left) }
    return dispatch.time(when & monotonicTime, left)
}

@_cdecl("dispatch_time")
public func nashiDispatchTime(_ base: UInt64, _ delta: Int64) -> UInt64 {
    if base == wallTimeNow { return nashiDispatchWallTime(nil, delta) }
    let dispatch = Libdispatch.shared
    guard base & ~monotonicTime == 0, let clock = SessionClock.shared else { return dispatch.time(base, delta) }
    return dispatch.time(base | clock.dispatchUptimeNanoseconds, delta)
}

@_cdecl("dispatch_walltime")
public func nashiDispatchWallTime(_ base: UnsafeRawPointer?, _ delta: Int64) -> UInt64 {
    let dispatch = Libdispatch.shared
    let given = base?.assumingMemoryBound(to: timespec.self)
    guard given == nil, let clock = SessionClock.shared else { return dispatch.wallTime(given, delta) }
    let now = clock.unixNanoseconds
    var time = timespec(tv_sec: Int(now / 1_000_000_000), tv_nsec: Int(now % 1_000_000_000))
    return dispatch.wallTime(&time, delta)
}

@_cdecl("dispatch_semaphore_wait")
public func nashiDispatchSemaphoreWait(_ semaphore: UnsafeMutableRawPointer, _ timeout: UInt64) -> Int {
    Libdispatch.shared.semaphoreWait(semaphore, machineDeadline(timeout))
}

/// `DispatchGroup.wait` and, by libdispatch's `dispatch_block_wait`, `DispatchWorkItem.wait`.
@_cdecl("dispatch_group_wait")
public func nashiDispatchGroupWait(_ group: UnsafeMutableRawPointer, _ timeout: UInt64) -> Int {
    Libdispatch.shared.groupWait(group, machineDeadline(timeout))
}

/// A timer source that waits for the clock, held until it is armed or its deadline is dropped.
private final class HeldSource: @unchecked Sendable {
    let source: UnsafeMutableRawPointer

    init(_ source: UnsafeMutableRawPointer) {
        self.source = source
        Libdispatch.shared.retain(source)
    }

    deinit {
        Libdispatch.shared.release(source)
    }
}

private struct Pointers: @unchecked Sendable {
    let queue: UnsafeMutableRawPointer
    let context: UnsafeMutableRawPointer?
}

/// A timer that fires once is left unarmed until the clock reaches its deadline, and then armed
/// for now. A repeating one keeps the machine's time.
@_cdecl("dispatch_source_set_timer")
public func nashiDispatchSourceSetTimer(_ source: UnsafeMutableRawPointer, _ start: UInt64, _ interval: UInt64, _ leeway: UInt64) {
    let dispatch = Libdispatch.shared
    guard let clock = SessionClock.shared else { return dispatch.setTimer(source, start, interval, leeway) }
    // Setting a timer again takes back what it was set to.
    clock.cancelTimer(of: source)
    guard interval == UInt64.max, let nanoseconds = delay(until: start, on: clock) else {
        return dispatch.setTimer(source, machineDeadline(start), interval, leeway)
    }
    dispatch.setTimer(source, UInt64.max, UInt64.max, 0)
    let held = HeldSource(source)
    clock.scheduleTimer(of: source, after: nanoseconds) {
        Libdispatch.shared.setTimer(held.source, 0, UInt64.max, 0)
    }
}

@_cdecl("dispatch_after")
public func nashiDispatchAfter(_ when: UInt64, _ queue: UnsafeMutableRawPointer, _ block: UnsafeMutableRawPointer) {
    let dispatch = Libdispatch.shared
    guard let clock = SessionClock.shared else { return dispatch.after(when, queue, block) }
    guard let nanoseconds = delay(until: when, on: clock) else { return }
    dispatch.retain(queue)
    let held = Pointers(queue: queue, context: dispatch.copyBlock(block))
    clock.schedule(after: nanoseconds, queuesOnMain: queue == dispatch.mainQueue) {
        let dispatch = Libdispatch.shared
        dispatch.async(held.queue, held.context!)
        dispatch.releaseBlock(held.context!)
        dispatch.release(held.queue)
    }
}

@_cdecl("dispatch_after_f")
public func nashiDispatchAfterFunction(_ when: UInt64, _ queue: UnsafeMutableRawPointer, _ context: UnsafeMutableRawPointer?,
                                       _ work: @convention(c) (UnsafeMutableRawPointer?) -> Void) {
    let dispatch = Libdispatch.shared
    guard let clock = SessionClock.shared else { return dispatch.afterFunction(when, queue, context, work) }
    guard let nanoseconds = delay(until: when, on: clock) else { return }
    dispatch.retain(queue)
    let held = Pointers(queue: queue, context: context)
    clock.schedule(after: nanoseconds, queuesOnMain: queue == dispatch.mainQueue) {
        let dispatch = Libdispatch.shared
        dispatch.asyncFunction(held.queue, held.context, work)
        dispatch.release(held.queue)
    }
}
#endif
