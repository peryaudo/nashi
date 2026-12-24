// SPDX-License-Identifier: Apache-2.0
// What the locks, threads, operations and queues of this directory share: a mutex with one
// condition variable around it, the conversion of a limit given as a date into the time the C
// library waits for, and the helpers of ThreadingSupport.m (docs/spec/Foundation/Threading.md).

import FoundationEssentials
import Glibc
internal import NashiRuntime

/// A mutex of the C library and one condition variable that waits on it.
internal final class ThreadingMonitor: @unchecked Sendable {
    let mutex: UnsafeMutablePointer<pthread_mutex_t>
    let condition: UnsafeMutablePointer<pthread_cond_t>

    /// A recursive monitor may be locked again by the thread that holds it.
    init(recursive: Bool = false) {
        mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        condition = UnsafeMutablePointer<pthread_cond_t>.allocate(capacity: 1)
        var attributes = pthread_mutexattr_t()
        pthread_mutexattr_init(&attributes)
        if recursive {
            pthread_mutexattr_settype(&attributes, CInt(PTHREAD_MUTEX_RECURSIVE))
        }
        pthread_mutex_init(mutex, &attributes)
        pthread_mutexattr_destroy(&attributes)
        pthread_cond_init(condition, nil)
    }

    deinit {
        pthread_cond_destroy(condition)
        pthread_mutex_destroy(mutex)
        condition.deallocate()
        mutex.deallocate()
    }

    func lock() {
        pthread_mutex_lock(mutex)
    }

    func unlock() {
        pthread_mutex_unlock(mutex)
    }

    func held<T>(_ body: () throws -> T) rethrows -> T {
        lock()
        defer { unlock() }
        return try body()
    }

    /// Waits with the mutex held until the condition is signaled or, given a limit, until the
    /// clock reaches it. False when the limit was reached.
    @discardableResult
    func wait(until limit: ThreadingDeadline? = nil) -> Bool {
        guard let limit else {
            pthread_cond_wait(condition, mutex)
            return true
        }
        var time = limit.time
        return pthread_cond_timedwait(condition, mutex, &time) != ETIMEDOUT
    }

    /// Waits with the mutex held until the condition is signaled or a hundredth of a second has
    /// passed: for a state that changes without signaling it, such as `isFinished` of an
    /// operation that keeps its own state, which is read again after each wait.
    func waitBriefly() {
        var time = timespec()
        clock_gettime(CLOCK_REALTIME, &time)
        time.tv_nsec += 10_000_000
        if time.tv_nsec >= 1_000_000_000 {
            time.tv_sec += 1
            time.tv_nsec -= 1_000_000_000
        }
        pthread_cond_timedwait(condition, mutex, &time)
    }

    func signal() {
        pthread_cond_signal(condition)
    }

    func broadcast() {
        pthread_cond_broadcast(condition)
    }
}

/// A moment on the clock `Date()` reads, which is the clock the C library's timed waits use.
internal struct ThreadingDeadline {
    private static let secondsBeforeReferenceDate: Double = 978_307_200
    /// The latest moment a wait is given: about the distant future; a later one waits as long.
    private static let latest: Double = 64_092_211_200

    let time: timespec

    /// A moment the clock has always passed: a wait for it tries once.
    static let passed = ThreadingDeadline(time: timespec(tv_sec: 0, tv_nsec: 0))

    private init(time: timespec) {
        self.time = time
    }

    init(_ date: Date) {
        var seconds = date.timeIntervalSinceReferenceDate + ThreadingDeadline.secondsBeforeReferenceDate
        // The C library waits on the machine's clock: as long from its now as the date is from
        // the session's.
        if let clock = SessionClock.shared {
            var now = timespec()
            clock_gettime(CLOCK_REALTIME, &now)
            seconds = Double(now.tv_sec) + 1.0e-9 * Double(now.tv_nsec) + (date.timeIntervalSinceReferenceDate - clock.now().wall)
        }
        if !(seconds < ThreadingDeadline.latest) {
            seconds = ThreadingDeadline.latest
        }
        if !(seconds > 0) {
            seconds = 0
        }
        let whole = seconds.rounded(.down)
        time = timespec(tv_sec: Int(whole), tv_nsec: min(Int((seconds - whole) * 1.0e9), 999_999_999))
    }

    /// Whether the clock has reached the moment.
    var hasPassed: Bool {
        var now = timespec()
        clock_gettime(CLOCK_REALTIME, &now)
        return now.tv_sec > time.tv_sec || (now.tv_sec == time.tv_sec && now.tv_nsec >= time.tv_nsec)
    }
}

/// Whether two values of `pthread_t` are one thread.
internal func isSameThread(_ one: pthread_t, _ other: pthread_t) -> Bool {
    pthread_equal(one, other) != 0
}

/// The frames of the caller's stack, innermost first, as `backtrace(3)` gives them
/// (ThreadingSupport.m), from the frame that called it outward.
@_silgen_name("_NashiThreadingCallStack")
internal func threadingCallStack(_ buffer: UnsafeMutablePointer<UnsafeMutableRawPointer?>, _ size: Int32) -> Int32

@_silgen_name("_NashiThreadingSymbols")
internal func threadingSymbols(_ buffer: UnsafePointer<UnsafeMutableRawPointer?>, _ count: Int32) -> UnsafeMutablePointer<UnsafeMutablePointer<CChar>?>?

/// The text of `description` and `debugDescription` that ThreadingSupport.m answers with for a
/// lock, a thread or a queue.
@_cdecl("_NashiThreadingDescription")
internal func threadingDescription(_ object: AnyObject) -> NSString {
    let text: String
    if let thread = object as? Thread {
        text = thread.describe()
    } else if let queue = object as? OperationQueue {
        text = queue.describe()
    } else {
        text = describeLock(object) ?? String(describing: type(of: object))
    }
    return text._bridgeToObjectiveC()
}
