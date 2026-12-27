// SPDX-License-Identifier: Apache-2.0
// The one place where the run loop reads the time and waits for it (tools/lint-integrity, check 11).
// The reading is the clock `Date()` reads, taken the way `Date()` takes it, so that a date a
// caller builds from `Date()` and a limit the loop waits for are on one scale. In a session of
// `nashi run` both are the session's virtual clock (docs/spec/NashiHost/VirtualClock.md).

import FoundationEssentials
import Glibc
internal import NashiRuntime

@_silgen_name("_NashiRunLoopOnMainThread")
internal func runLoopOnMainThread() -> Int32

@_silgen_name("_NashiRunLoopMakeWakeFD")
internal func runLoopMakeWakeFD() -> Int32

@_silgen_name("_NashiRunLoopSignalWakeFD")
internal func runLoopSignalWakeFD(_ fd: Int32)

@_silgen_name("_NashiRunLoopDispatchFD")
private func runLoopDispatchFD() -> Int32

@_silgen_name("_NashiRunLoopAcknowledgeFD")
private func runLoopAcknowledgeFD(_ fd: Int32)

// Glibc's Swift module does not import this GNU extension.
@_silgen_name("ppoll")
private func ppoll(_ fds: UnsafeMutablePointer<pollfd>, _ count: nfds_t,
                   _ timeout: UnsafePointer<timespec>?, _ mask: UnsafePointer<sigset_t>?) -> CInt

@_silgen_name("_NashiRunLoopDrainDispatch")
internal func runLoopDrainDispatch()

/// Whether something waits on the main queue for the loop to run it.
internal func runLoopDispatchIsReady() -> Bool {
    var fds = [pollfd(fd: runLoopDispatchFD(), events: Int16(POLLIN), revents: 0)]
    var none = timespec()
    return ppoll(&fds, 1, &none, nil) > 0
}

/// One reading of the clock.
internal struct RunLoopInstant {
    /// Whole nanoseconds since the reference date: the scale timers are ordered and waited for on.
    var nanoseconds: Int64
    /// The same reading as the `timeIntervalSinceReferenceDate` of `Date()`.
    var seconds: TimeInterval
}

internal enum RunLoopClock {
    /// The latest fire date a timer keeps and the longest time ahead a timer is waited for,
    /// in seconds: TIMER_DATE_LIMIT and TIMER_INTERVAL_LIMIT of CFRunLoop.c
    /// (swiftlang/swift-corelibs-foundation, Sources/CoreFoundation).
    static let dateLimit: TimeInterval = 4_039_289_856
    static let intervalLimit: TimeInterval = 504_911_232
    static let intervalLimitNanoseconds: Int64 = 504_911_232_000_000_000

    private static let secondsBeforeReferenceDate: Int64 = 978_307_200

    static func now() -> RunLoopInstant {
        if let clock = SessionClock.shared {
            let reading = clock.now()
            return RunLoopInstant(nanoseconds: reading.uptime, seconds: reading.wall)
        }
        var time = timespec()
        clock_gettime(CLOCK_REALTIME, &time)
        var seconds = TimeInterval(time.tv_sec) - TimeInterval(secondsBeforeReferenceDate)
        seconds += 1.0e-9 * TimeInterval(time.tv_nsec)
        return RunLoopInstant(nanoseconds: (Int64(time.tv_sec) - secondsBeforeReferenceDate) * 1_000_000_000 + Int64(time.tv_nsec),
                              seconds: seconds)
    }

    /// `seconds` after `now` on the nanosecond scale, rounded up. A time that is no number or
    /// lies further ahead than `intervalLimit` is that limit; a time that has passed is `now`.
    static func nanoseconds(_ seconds: TimeInterval, after now: RunLoopInstant) -> Int64 {
        if seconds <= 0 {
            return now.nanoseconds
        }
        guard seconds < intervalLimit else {
            return now.nanoseconds + intervalLimitNanoseconds
        }
        return now.nanoseconds + Int64((seconds * 1.0e9).rounded(.up))
    }

    /// Waits for the main queue, a run-loop wake, or the deadline. The caller
    /// publishes the wake fd under the lock before letting other threads signal it.
    static func waitForDispatch(wakeFD: Int32, until deadline: Int64, from now: RunLoopInstant) -> Bool {
        let (seconds, rest) = max(0, deadline - now.nanoseconds).quotientAndRemainder(dividingBy: 1_000_000_000)
        var timeout = timespec(tv_sec: Int(seconds), tv_nsec: Int(rest))
        var fds = [
            pollfd(fd: wakeFD, events: Int16(POLLIN), revents: 0),
            pollfd(fd: runLoopDispatchFD(), events: Int16(POLLIN), revents: 0),
        ]
        RunLoopLock.unlock()
        defer { RunLoopLock.lock() }
        // A virtual deadline that has not come is waited for until the clock wakes the loop.
        let endless = SessionClock.shared != nil && deadline > now.nanoseconds
        let ready = fds.withUnsafeMutableBufferPointer { fds in
            withUnsafePointer(to: &timeout) { timeout in
                ppoll(fds.baseAddress!, nfds_t(fds.count), endless ? nil : timeout, nil)
            }
        }
        if ready < 0 {
            if errno == EINTR { return false }
            abort()
        }
        // Acknowledge readiness before the callout so a new submission can wake the next pass.
        for fd in fds {
            if fd.revents & Int16(POLLERR | POLLHUP | POLLNVAL) != 0 { abort() }
            if fd.revents & Int16(POLLIN) != 0 { runLoopAcknowledgeFD(fd.fd) }
        }
        return fds[1].revents & Int16(POLLIN) != 0
    }

    /// Waits on `condition`, with the lock of the run loops held, until it is signalled or a
    /// hundredth of a second of the machine's time has passed.
    static func waitBriefly(on condition: UnsafeMutablePointer<pthread_cond_t>) {
        var time = timespec()
        clock_gettime(CLOCK_REALTIME, &time)
        time.tv_nsec += 10_000_000
        if time.tv_nsec >= 1_000_000_000 {
            time.tv_sec += 1
            time.tv_nsec -= 1_000_000_000
        }
        pthread_cond_timedwait(condition, RunLoopLock.mutex, &time)
    }

    /// Waits on `condition`, with the lock of the run loops held, until it is signalled or the
    /// clock reads `deadline`, whichever is first; it may also return early for no reason.
    static func wait(on condition: UnsafeMutablePointer<pthread_cond_t>, until deadline: Int64) {
        if let clock = SessionClock.shared {
            if deadline > clock.now().uptime { pthread_cond_wait(condition, RunLoopLock.mutex) }
            return
        }
        let (seconds, rest) = deadline.quotientAndRemainder(dividingBy: 1_000_000_000)
        var time = timespec(tv_sec: Int(seconds + secondsBeforeReferenceDate), tv_nsec: Int(rest))
        if time.tv_nsec < 0 {
            time.tv_sec -= 1
            time.tv_nsec += 1_000_000_000
        }
        pthread_cond_timedwait(condition, RunLoopLock.mutex, &time)
    }
}

/// The one lock of every run loop and timer of the process. It may be taken again by the
/// thread that holds it; no callout is made with it held.
internal enum RunLoopLock {
    static let mutex: UnsafeMutablePointer<pthread_mutex_t> = {
        let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        var attributes = pthread_mutexattr_t()
        pthread_mutexattr_init(&attributes)
        pthread_mutexattr_settype(&attributes, CInt(PTHREAD_MUTEX_RECURSIVE))
        pthread_mutex_init(mutex, &attributes)
        pthread_mutexattr_destroy(&attributes)
        return mutex
    }()

    static func lock() {
        pthread_mutex_lock(mutex)
    }

    static func unlock() {
        pthread_mutex_unlock(mutex)
    }
}
