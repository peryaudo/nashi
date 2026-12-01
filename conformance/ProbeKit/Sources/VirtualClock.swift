// SPDX-License-Identifier: Apache-2.0

import Foundation

/// A clock that moves only when the probe advances it.
///
/// Probes must not depend on the current time; work that would wait for time to pass is scheduled
/// here and runs, in a defined order, when the probe advances the clock. Time is kept in whole
/// nanoseconds, so ten advances of 0.1 seconds reach exactly 1 second.
///
/// The clock drives only the actions scheduled on it. Timers, dispatch queues, and dates of the
/// frameworks under test do not follow it; those are driven with `ProbeRunLoop`.
///
/// A time that is not a number, is infinite, or does not fit the clock's range of about 292 years
/// stops the probe, as does an advance that would run more than `actionLimit` actions, a
/// schedule that would leave more than `pendingLimit` actions waiting, and more than
/// `nestingLimit` advances inside one another.
public final class VirtualClock: @unchecked Sendable {
    /// Identifies a scheduled action so that it can be cancelled.
    public struct Token: Hashable, Sendable {
        let id: UInt64
    }

    /// The most actions one advance may run, counting those run by advances made from inside its
    /// actions. A probe has one second (PROMPT.md §7.1); an advance that reaches this limit, such
    /// as a one-nanosecond interval over a second, is an error of the probe and not something to
    /// wait for.
    public static let actionLimit = 100_000

    /// The most actions that may be scheduled at one time. Choosing the next action looks at every
    /// scheduled one, so this bounds the work of an advance.
    public static let pendingLimit = 1_000

    /// The most advances that may be running inside one another: an action may advance the clock,
    /// and an action that does so without end would otherwise overflow the stack.
    public static let nestingLimit = 16

    private struct Entry {
        var id: UInt64
        var due: Int64
        /// Nanoseconds between runs for a repeating action, nil for a one-shot.
        var interval: Int64?
        var action: () -> Void
    }

    private let lock = ProbeLock()
    private var nanoseconds: Int64 = 0
    private var nextID: UInt64 = 0
    private var entries: [Entry] = []
    private var advanceDepth = 0
    private var ranInAdvance = 0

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
    /// A delay of zero, or a negative one within the clock's range, runs at the next advance,
    /// including `advance(by: 0)`.
    @discardableResult
    public func schedule(after delay: Double, _ action: @escaping () -> Void) -> Token {
        stopOnError { try checkedSchedule(after: delay, action) }
    }

    /// Schedules `action` to run every `interval` seconds, first after one interval. An interval
    /// below one nanosecond stops the probe.
    @discardableResult
    public func schedule(every interval: Double, _ action: @escaping () -> Void) -> Token {
        stopOnError { try checkedSchedule(every: interval, action) }
    }

    /// Removes a scheduled action. Cancelling one that already ran or was cancelled does nothing.
    public func cancel(_ token: Token) {
        lock.lock()
        defer { lock.unlock() }
        entries.removeAll { $0.id == token.id }
    }

    /// Advances the clock by `seconds`, running every action that falls due on the way: in order
    /// of due time, and in order of scheduling among actions due at the same time. When an action
    /// starts, `now` is its due time. Actions scheduled by an action run in the same advance if
    /// they fall due within it. An action may itself advance the clock, up to `nestingLimit`
    /// advances inside one another; the clock then stays where the inner advance left it when
    /// that is later than where the outer one ends. Going back stops the probe.
    public func advance(by seconds: Double) {
        stopOnError { try checkedAdvance(by: seconds) }
    }

    func checkedSchedule(after delay: Double, _ action: @escaping () -> Void) throws -> Token {
        let step = try VirtualClock.nanoseconds(delay, what: "a delay")
        return try add(delay: max(step, 0), interval: nil, action: action)
    }

    func checkedSchedule(every interval: Double, _ action: @escaping () -> Void) throws -> Token {
        let step = try VirtualClock.nanoseconds(interval, what: "an interval")
        if step <= 0 {
            throw ProbeKitError("VirtualClock: a repeating interval must be at least one nanosecond, not \(interval) seconds")
        }
        return try add(delay: step, interval: step, action: action)
    }

    func checkedAdvance(by seconds: Double) throws {
        let step = try VirtualClock.nanoseconds(seconds, what: "an advance")
        if step < 0 {
            throw ProbeKitError("VirtualClock: the clock cannot go back (advance by \(seconds) seconds)")
        }
        lock.lock()
        defer { lock.unlock() }
        let (target, overflow) = nanoseconds.addingReportingOverflow(step)
        if overflow {
            throw ProbeKitError("VirtualClock: advancing by \(seconds) seconds leaves the range of the clock")
        }
        if advanceDepth == VirtualClock.nestingLimit {
            throw ProbeKitError("VirtualClock: more than \(VirtualClock.nestingLimit) advances inside one another")
        }
        if advanceDepth == 0 {
            ranInAdvance = 0
        }
        advanceDepth += 1
        defer { advanceDepth -= 1 }
        while let index = nextDue(notAfter: target) {
            if ranInAdvance == VirtualClock.actionLimit {
                throw ProbeKitError("VirtualClock: advancing by \(seconds) seconds runs more than \(VirtualClock.actionLimit) actions")
            }
            ranInAdvance += 1
            let entry = entries[index]
            nanoseconds = max(nanoseconds, entry.due)
            if let interval = entry.interval {
                let (due, overflow) = entry.due.addingReportingOverflow(interval)
                if overflow {
                    throw ProbeKitError("VirtualClock: the next run of a repeating action leaves the range of the clock")
                }
                entries[index].due = due
            } else {
                entries.remove(at: index)
            }
            lock.unlock()
            entry.action()
            lock.lock()
        }
        nanoseconds = max(nanoseconds, target)
    }

    /// The index of the entry to run next among those due at or before `target`: the earliest
    /// due time, and the earliest scheduled among equals. Called with the lock held.
    private func nextDue(notAfter target: Int64) -> Int? {
        var best: Int?
        for (index, entry) in entries.enumerated() where entry.due <= target {
            if let chosen = best, (entries[chosen].due, entries[chosen].id) <= (entry.due, entry.id) { continue }
            best = index
        }
        return best
    }

    private func add(delay: Int64, interval: Int64?, action: @escaping () -> Void) throws -> Token {
        lock.lock()
        defer { lock.unlock() }
        if entries.count >= VirtualClock.pendingLimit {
            throw ProbeKitError("VirtualClock: more than \(VirtualClock.pendingLimit) actions are scheduled at one time")
        }
        let (due, overflow) = nanoseconds.addingReportingOverflow(delay)
        if overflow {
            throw ProbeKitError("VirtualClock: a time \(Double(delay) / 1_000_000_000) seconds from now leaves the range of the clock")
        }
        nextID += 1
        entries.append(Entry(id: nextID, due: due, interval: interval, action: action))
        return Token(id: nextID)
    }

    /// `seconds` in whole nanoseconds, rounded to the nearest. Not a number, infinite, and beyond
    /// the range of the clock are errors.
    static func nanoseconds(_ seconds: Double, what: String) throws -> Int64 {
        guard seconds.isFinite, let exact = Int64(exactly: (seconds * 1_000_000_000).rounded()) else {
            throw ProbeKitError("VirtualClock: \(what) of \(seconds) seconds is not a representable time")
        }
        return exact
    }
}

extension Recorder {
    /// The virtual clock of this probe run.
    public var clock: VirtualClock {
        part { VirtualClock() }
    }
}
