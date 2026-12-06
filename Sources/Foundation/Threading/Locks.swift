// SPDX-License-Identifier: Apache-2.0
// The locking protocol and the three lock classes, declared from
// https://developer.apple.com/documentation/foundation/nslocking,
// https://developer.apple.com/documentation/foundation/nslock,
// https://developer.apple.com/documentation/foundation/nsrecursivelock,
// https://developer.apple.com/documentation/foundation/nscondition and the pages of their members
// (docs/spec/Foundation/Threading.md). The selectors are those of the Objective-C side of the
// same pages; the members whose signature names `Date` have none, since the type converts to no
// Objective-C class yet.
//
// Each lock keeps its holder and how often the holder took it (LockState). An unlock by a thread
// that does not hold the lock is reported and changes nothing (D2, L9, L10).

import ObjectiveC
import FoundationEssentials
import Glibc
internal import NashiRuntime

@objc
public protocol NSLocking {
    @objc(lock)
    func lock()

    @objc(unlock)
    func unlock()
}

extension NSLocking {
    public func withLock<R>(_ body: () throws -> R) rethrows -> R {
        lock()
        defer { unlock() }
        return try body()
    }
}

/// Who holds a lock and how many times. Recursive state lets the holder take it again; a lock
/// that is not recursive blocks its own holder for good, as D2 says of `NSLock`.
internal final class LockState: @unchecked Sendable {
    private let monitor = ThreadingMonitor()
    private var holder: pthread_t?
    private var times = 0
    let recursive: Bool

    init(recursive: Bool) {
        self.recursive = recursive
    }

    /// Takes the lock, waiting for it until `limit` when one is given. False when the limit was
    /// reached first; a limit that has passed takes only a lock that is free now.
    func acquire(until limit: ThreadingDeadline? = nil) -> Bool {
        let me = pthread_self()
        monitor.lock()
        defer { monitor.unlock() }
        while let holder, !(recursive && isSameThread(holder, me)) {
            if let limit, limit.hasPassed {
                return false
            }
            monitor.wait(until: limit)
        }
        holder = me
        times += 1
        return true
    }

    /// Gives up one taking of the lock. False when the caller does not hold it.
    func release() -> Bool {
        monitor.lock()
        defer { monitor.unlock() }
        guard let holder, isSameThread(holder, pthread_self()) else {
            return false
        }
        times -= 1
        if times == 0 {
            self.holder = nil
            monitor.broadcast()
        }
        return true
    }

    /// Gives up the lock entirely for a wait of a condition and says how often it was held.
    func releaseAll() -> Int? {
        monitor.lock()
        defer { monitor.unlock() }
        guard let holder, isSameThread(holder, pthread_self()) else {
            return nil
        }
        let held = times
        self.holder = nil
        times = 0
        monitor.broadcast()
        return held
    }

    /// Takes the lock again after a wait, as often as it was held before.
    func reacquire(_ times: Int) {
        let me = pthread_self()
        monitor.lock()
        defer { monitor.unlock() }
        while holder != nil {
            monitor.wait()
        }
        holder = me
        self.times = times
    }

    /// How many times the holder took the lock; 0 for a free lock.
    var count: Int {
        monitor.held { times }
    }
}

/// The message of D2 on standard error, for an unlock by a thread that does not hold the lock.
internal func reportUnlockNotHeld(_ lock: AnyObject, _ type: String) {
    let text = "*** -[\(type) unlock]: \(String(describing: lock)) was unlocked by a thread that does not hold it\n"
    _ = text.withCString { fputs($0, stderr) }
}

@objc(NSLock)
open class NSLock: NSObject, NSLocking, @unchecked Sendable {
    internal let state = LockState(recursive: false)
    private let nameLock = ThreadingMonitor()
    private var storedName: String?

    @objc(lock)
    open func lock() {
        _ = state.acquire()
    }

    @objc(unlock)
    open func unlock() {
        if !state.release() {
            reportUnlockNotHeld(self, "NSLock")
        }
    }

    @objc(tryLock)
    open func `try`() -> Bool {
        state.acquire(until: ThreadingDeadline(Date.distantPast))
    }

    open func lock(before limit: Date) -> Bool {
        state.acquire(until: ThreadingDeadline(limit))
    }

    @objc(name)
    open var name: String? {
        get { nameLock.held { storedName } }
        @objc(setName:) set { nameLock.held { storedName = newValue } }
    }
}

@objc(NSRecursiveLock)
open class NSRecursiveLock: NSObject, NSLocking, @unchecked Sendable {
    internal let state = LockState(recursive: true)
    private let nameLock = ThreadingMonitor()
    private var storedName: String?

    @objc(lock)
    open func lock() {
        _ = state.acquire()
    }

    @objc(unlock)
    open func unlock() {
        if !state.release() {
            reportUnlockNotHeld(self, "NSRecursiveLock")
        }
    }

    @objc(tryLock)
    open func `try`() -> Bool {
        state.acquire(until: ThreadingDeadline(Date.distantPast))
    }

    open func lock(before limit: Date) -> Bool {
        state.acquire(until: ThreadingDeadline(limit))
    }

    @objc(name)
    open var name: String? {
        get { nameLock.held { storedName } }
        @objc(setName:) set { nameLock.held { storedName = newValue } }
    }
}

@objc(NSCondition)
open class NSCondition: NSObject, NSLocking, @unchecked Sendable {
    internal let state = LockState(recursive: false)
    /// The condition variable itself; its mutex guards only the hand-over between the lock and
    /// the wait, so that a signal sent after a waiter gave up the lock reaches it.
    private let waiting = ThreadingMonitor()
    private let nameLock = ThreadingMonitor()
    private var storedName: String?

    @objc(lock)
    open func lock() {
        _ = state.acquire()
    }

    @objc(unlock)
    open func unlock() {
        if !state.release() {
            reportUnlockNotHeld(self, "NSCondition")
        }
    }

    @objc(wait)
    open func wait() {
        _ = wait(limit: nil)
    }

    open func wait(until limit: Date) -> Bool {
        wait(limit: ThreadingDeadline(limit))
    }

    /// D9, D10: gives up the lock while it waits and holds it again when it returns. A caller
    /// that does not hold the lock does not wait (D9 requires that it does).
    private func wait(limit: ThreadingDeadline?) -> Bool {
        waiting.lock()
        guard let held = state.releaseAll() else {
            waiting.unlock()
            reportUnlockNotHeld(self, "NSCondition")
            return false
        }
        let signaled = waiting.wait(until: limit)
        waiting.unlock()
        state.reacquire(held)
        return signaled
    }

    @objc(signal)
    open func signal() {
        waiting.held { waiting.signal() }
    }

    @objc(broadcast)
    open func broadcast() {
        waiting.held { waiting.broadcast() }
    }

    @objc(name)
    open var name: String? {
        get { nameLock.held { storedName } }
        @objc(setName:) set { nameLock.held { storedName = newValue } }
    }
}

/// The text of `description` and `debugDescription` of the three lock classes, which
/// ThreadingSupport.m answers with (A1): the class and address, the recursion count of a
/// recursive lock, and the name in single quotes or `nil`.
internal func describeLock(_ object: AnyObject) -> String? {
    let address = String(UInt(bitPattern: Unmanaged.passUnretained(object).toOpaque()), radix: 16)
    func quoted(_ name: String?) -> String { name.map { "'\($0)'" } ?? "nil" }
    switch object {
    case let lock as NSRecursiveLock:
        return "<NSRecursiveLock: 0x\(address)>{recursion count = \(lock.state.count), name = \(quoted(lock.name))}"
    case let lock as NSLock:
        return "<NSLock: 0x\(address)>{name = \(quoted(lock.name))}"
    case let condition as NSCondition:
        return "<NSCondition: 0x\(address)>{name = \(quoted(condition.name))}"
    default:
        return nil
    }
}
