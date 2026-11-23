// SPDX-License-Identifier: Apache-2.0

import Foundation

/// A clock that moves only when the probe advances it.
///
/// Probes must not depend on the current time; work that would wait for time to pass is scheduled
/// here and runs, in a defined order, when the probe advances the clock. Time is kept in whole
/// nanoseconds, so ten advances of 0.1 seconds reach exactly 1 second.
public final class VirtualClock: @unchecked Sendable {
    /// Identifies a scheduled action so that it can be cancelled.
    public struct Token: Hashable, Sendable {
        let id: UInt64
    }

    private struct Entry {
        var id: UInt64
        var due: Int64
        /// Nanoseconds between runs for a repeating action, nil for a one-shot.
        var interval: Int64?
        var action: () -> Void
    }

    private let lock = NSLock()
    private var nanoseconds: Int64 = 0
    private var nextID: UInt64 = 0
    private var entries: [Entry] = []

    public init() {}

    /// Seconds since the clock was created.
    public var now: Double {
        lock.lock()
        defer { lock.unlock() }
        return Double(nanoseconds) / 1_000_000_000
    }

    /// `now` as a date: the clock starts at the reference date, 2001-01-01 00:00:00 UTC.
    public var date: Date {
        Date(timeIntervalSinceReferenceDate: now)
    }

    /// The number of scheduled actions that have not run to completion or been cancelled.
    public var pendingCount: Int {
        lock.lock()
        defer { lock.unlock() }
        return entries.count
    }

    /// Schedules `action` to run once when the clock has advanced by `delay` seconds from now.
    /// A delay of zero or less runs at the next advance, including `advance(by: 0)`.
    @discardableResult
    public func schedule(after delay: Double, _ action: @escaping () -> Void) -> Token {
        add(delay: VirtualClock.nanoseconds(delay, what: "delay"), interval: nil, action: action)
    }

    /// Schedules `action` to run every `interval` seconds, first after one interval.
    @discardableResult
    public func schedule(every interval: Double, _ action: @escaping () -> Void) -> Token {
        let step = VirtualClock.nanoseconds(interval, what: "interval")
        if step <= 0 {
            probeKitFailure("VirtualClock: a repeating interval must be at least one nanosecond, not \(interval) seconds")
        }
        return add(delay: step, interval: step, action: action)
    }

    /// Removes a scheduled action. Cancelling one that already ran or was cancelled does nothing.
    public func cancel(_ token: Token) {
        lock.lock()
        defer { lock.unlock() }
        entries.removeAll { $0.id == token.id }
    }

    /// Advances the clock by `seconds`, running every action that falls due on the way: in order
    /// of due time, and in order of scheduling among actions due at the same time. While an action
    /// runs, `now` is its due time. Actions scheduled by an action run in the same advance if they
    /// fall due within it.
    public func advance(by seconds: Double) {
        let step = VirtualClock.nanoseconds(seconds, what: "advance")
        if step < 0 {
            probeKitFailure("VirtualClock: the clock cannot go back (advance by \(seconds) seconds)")
        }
        lock.lock()
        let (target, overflow) = nanoseconds.addingReportingOverflow(step)
        if overflow {
            lock.unlock()
            probeKitFailure("VirtualClock: advancing by \(seconds) seconds leaves the range of the clock")
        }
        while true {
            var next: Int?
            for (index, entry) in entries.enumerated() where entry.due <= target {
                if let best = next, (entries[best].due, entries[best].id) <= (entry.due, entry.id) { continue }
                next = index
            }
            guard let index = next else { break }
            let entry = entries[index]
            nanoseconds = max(nanoseconds, entry.due)
            if let interval = entry.interval {
                let (due, overflow) = entry.due.addingReportingOverflow(interval)
                if overflow {
                    entries.remove(at: index)
                } else {
                    entries[index].due = due
                }
            } else {
                entries.remove(at: index)
            }
            lock.unlock()
            entry.action()
            lock.lock()
        }
        nanoseconds = max(nanoseconds, target)
        lock.unlock()
    }

    private func add(delay: Int64, interval: Int64?, action: @escaping () -> Void) -> Token {
        lock.lock()
        defer { lock.unlock() }
        let (due, overflow) = nanoseconds.addingReportingOverflow(max(delay, 0))
        nextID += 1
        entries.append(Entry(id: nextID, due: overflow ? Int64.max : due, interval: interval, action: action))
        return Token(id: nextID)
    }

    private static func nanoseconds(_ seconds: Double, what: String) -> Int64 {
        let scaled = (seconds * 1_000_000_000).rounded()
        guard let exact = Int64(exactly: scaled) else {
            probeKitFailure("VirtualClock: \(what) of \(seconds) seconds is not a representable time")
        }
        return exact
    }
}
