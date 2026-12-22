// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

final class VirtualClockTests: XCTestCase {
    func testStartsAtZeroAndOnlyMovesWhenAdvanced() {
        let clock = VirtualClock()
        XCTAssertEqual(clock.now, 0)
        XCTAssertEqual(clock.date, Date(timeIntervalSinceReferenceDate: 0))
        clock.advance(by: 1.5)
        XCTAssertEqual(clock.now, 1.5)
        XCTAssertEqual(clock.date, Date(timeIntervalSinceReferenceDate: 1.5))
        clock.advance(by: 0)
        XCTAssertEqual(clock.now, 1.5)
        XCTAssertEqual(Recorder(probeID: "M/A/p").clock.now, 0)
    }

    func testActionsRunInOrderOfDueTimeThenScheduling() {
        let clock = VirtualClock()
        let log = Log()
        clock.schedule(after: 2) { log.add("c@\(clock.now)") }
        clock.schedule(after: 1) { log.add("a@\(clock.now)") }
        clock.schedule(after: 1) { log.add("b@\(clock.now)") }
        clock.schedule(after: 3) { log.add("late") }
        XCTAssertEqual(clock.pendingCount, 4)
        clock.advance(by: 0.5)
        XCTAssertEqual(log.all, [])
        clock.advance(by: 2)
        XCTAssertEqual(log.all, ["a@1.0", "b@1.0", "c@2.0"])
        XCTAssertEqual(clock.now, 2.5)
        XCTAssertEqual(clock.pendingCount, 1)
        clock.advance(by: 0.5)
        XCTAssertEqual(log.all.last, "late")
        XCTAssertEqual(clock.pendingCount, 0)
    }

    func testTenthsOfASecondAddUpExactly() {
        let clock = VirtualClock()
        let log = Log()
        clock.schedule(after: 1) { log.add("fired") }
        for _ in 0..<9 {
            clock.advance(by: 0.1)
        }
        XCTAssertEqual(log.all, [])
        clock.advance(by: 0.1)
        XCTAssertEqual(log.all, ["fired"])
        XCTAssertEqual(clock.now, 1)
    }

    func testZeroAndNegativeDelaysRunAtTheNextAdvance() {
        let clock = VirtualClock()
        let log = Log()
        clock.advance(by: 5)
        clock.schedule(after: 0) { log.add("zero@\(clock.now)") }
        clock.schedule(after: -3) { log.add("negative@\(clock.now)") }
        XCTAssertEqual(log.all, [])
        clock.advance(by: 0)
        XCTAssertEqual(log.all, ["zero@5.0", "negative@5.0"])
    }

    func testAnActionCanScheduleWithinTheSameAdvance() {
        let clock = VirtualClock()
        let log = Log()
        clock.schedule(after: 1) {
            log.add("first@\(clock.now)")
            clock.schedule(after: 1) { log.add("second@\(clock.now)") }
            clock.schedule(after: 10) { log.add("beyond") }
        }
        clock.schedule(after: 2.5) { log.add("third@\(clock.now)") }
        clock.advance(by: 3)
        XCTAssertEqual(log.all, ["first@1.0", "second@2.0", "third@2.5"])
        XCTAssertEqual(clock.now, 3)
        XCTAssertEqual(clock.pendingCount, 1)
    }

    func testRepeatingActions() {
        let clock = VirtualClock()
        let log = Log()
        let token = clock.schedule(every: 0.25) { log.add("tick@\(clock.now)") }
        clock.schedule(after: 0.5) { log.add("once@\(clock.now)") }
        clock.advance(by: 0.2)
        XCTAssertEqual(log.all, [])
        clock.advance(by: 0.8)
        XCTAssertEqual(log.all, ["tick@0.25", "tick@0.5", "once@0.5", "tick@0.75", "tick@1.0"])
        XCTAssertEqual(clock.pendingCount, 1)
        clock.cancel(token)
        clock.advance(by: 10)
        XCTAssertEqual(log.all.count, 5)
        XCTAssertEqual(clock.pendingCount, 0)
    }

    func testCancel() {
        let clock = VirtualClock()
        let log = Log()
        let a = clock.schedule(after: 1) { log.add("a") }
        let tokens = Log()
        clock.schedule(after: 1) {
            log.add("b")
            clock.cancel(VirtualClock.Token(id: UInt64(tokens.all[0])!))
        }
        let later = clock.schedule(after: 1) { log.add("cancelled by b") }
        tokens.add(String(later.id))
        clock.cancel(a)
        clock.cancel(a)
        clock.advance(by: 1)
        XCTAssertEqual(log.all, ["b"])
        XCTAssertEqual(clock.pendingCount, 0)
    }

    func testARepeatingActionCanCancelItself() {
        let clock = VirtualClock()
        let log = Log()
        let tokens = Log()
        let token = clock.schedule(every: 1) {
            log.add("tick@\(clock.now)")
            if log.all.count == 2 {
                clock.cancel(VirtualClock.Token(id: UInt64(tokens.all[0])!))
            }
        }
        tokens.add(String(token.id))
        clock.advance(by: 10)
        XCTAssertEqual(log.all, ["tick@1.0", "tick@2.0"])
        XCTAssertEqual(clock.now, 10)
    }

    // Times that are not numbers, are infinite, or leave the clock's range fail the call they are
    // given to; none of them moves the clock or is scheduled.

    func testTimesThatAreNotRepresentableAreRejected() {
        let clock = VirtualClock()
        let bad: [Double] = [.nan, .infinity, -.infinity, 1e300, -1e300, 9.3e9, -9.3e9, .greatestFiniteMagnitude]
        for seconds in bad {
            assertFails("is not a representable time") { try clock.checkedAdvance(by: seconds) }
            assertFails("a delay of") { _ = try clock.checkedSchedule(after: seconds) {} }
            assertFails("an interval of") { _ = try clock.checkedSchedule(every: seconds) {} }
        }
        XCTAssertEqual(clock.now, 0)
        XCTAssertEqual(clock.pendingCount, 0)
    }

    func testSecondsBecomeWholeNanoseconds() throws {
        XCTAssertEqual(try VirtualClock.nanoseconds(0, what: "t"), 0)
        XCTAssertEqual(try VirtualClock.nanoseconds(-0.0, what: "t"), 0)
        XCTAssertEqual(try VirtualClock.nanoseconds(0.1, what: "t"), 100_000_000)
        XCTAssertEqual(try VirtualClock.nanoseconds(-2.5, what: "t"), -2_500_000_000)
        XCTAssertEqual(try VirtualClock.nanoseconds(1e-9, what: "t"), 1)
        XCTAssertEqual(try VirtualClock.nanoseconds(4e-10, what: "t"), 0)
        XCTAssertEqual(try VirtualClock.nanoseconds(5e-324, what: "t"), 0)
        XCTAssertEqual(try VirtualClock.nanoseconds(9e9, what: "t"), 9_000_000_000_000_000_000)
    }

    func testTheClockCannotGoBack() {
        let clock = VirtualClock()
        clock.advance(by: 2)
        assertFails("the clock cannot go back (advance by -1.0 seconds)") { try clock.checkedAdvance(by: -1) }
        XCTAssertEqual(clock.now, 2)
    }

    func testAnAdvancePastTheRangeOfTheClockIsRejected() throws {
        let clock = VirtualClock()
        try clock.checkedAdvance(by: 9e9)
        assertFails("advancing by 9000000000.0 seconds leaves the range of the clock") { try clock.checkedAdvance(by: 9e9) }
        assertFails("leaves the range of the clock") { _ = try clock.checkedSchedule(after: 9e9) {} }
        assertFails("leaves the range of the clock") { _ = try clock.checkedSchedule(every: 9e9) {} }
        XCTAssertEqual(clock.now, 9e9)
        XCTAssertEqual(clock.pendingCount, 0)
    }

    func testARepeatingActionWhoseNextRunLeavesTheRangeIsReported() throws {
        let clock = VirtualClock()
        let log = Log()
        _ = try clock.checkedSchedule(every: 5e9) { log.add("ran") }
        assertFails("the next run of a repeating action leaves the range of the clock") { try clock.checkedAdvance(by: 5e9) }
        XCTAssertEqual(log.all, [])
    }

    func testARepeatingIntervalMustBeAtLeastOneNanosecond() {
        let clock = VirtualClock()
        for interval in [0, -0.0, -1, 4e-10, 5e-324] {
            assertFails("a repeating interval must be at least one nanosecond") { _ = try clock.checkedSchedule(every: interval) {} }
        }
        XCTAssertEqual(clock.pendingCount, 0)
    }

    /// A one-nanosecond interval over a second would run a thousand million actions.
    func testAnAdvanceThatRunsTooManyActionsIsRejected() throws {
        let clock = VirtualClock()
        let log = Log()
        _ = try clock.checkedSchedule(every: 1e-5) { log.add("") }
        assertFails("advancing by 1.5 seconds runs more than 100000 actions") { try clock.checkedAdvance(by: 1.5) }
        XCTAssertEqual(log.all.count, VirtualClock.actionLimit)

        let exact = VirtualClock()
        let ticks = Log()
        _ = try exact.checkedSchedule(every: 1e-5) { ticks.add("") }
        try exact.checkedAdvance(by: 1)
        XCTAssertEqual(ticks.all.count, VirtualClock.actionLimit)
    }

    func testTheNumberOfScheduledActionsIsLimited() throws {
        let clock = VirtualClock()
        for _ in 0..<VirtualClock.pendingLimit {
            _ = try clock.checkedSchedule(after: 1) {}
        }
        assertFails("more than 1000 actions are scheduled at one time") { _ = try clock.checkedSchedule(after: 1) {} }
        assertFails("more than 1000 actions are scheduled at one time") { _ = try clock.checkedSchedule(every: 1) {} }
        XCTAssertEqual(clock.pendingCount, VirtualClock.pendingLimit)
        try clock.checkedAdvance(by: 1)
        XCTAssertEqual(clock.pendingCount, 0)
        _ = try clock.checkedSchedule(after: 1) {}
    }

    func testANestedAdvanceNeverMovesTheClockBack() {
        let clock = VirtualClock()
        let log = Log()
        clock.schedule(after: 1) {
            clock.advance(by: 5)
            log.add("inner done@\(clock.now)")
        }
        clock.schedule(after: 4) { log.add("four@\(clock.now)") }
        clock.advance(by: 2)
        XCTAssertEqual(log.all, ["four@4.0", "inner done@6.0"])
        XCTAssertEqual(clock.now, 6)
        // And again from a later time, with an action that lies beyond both advances.
        clock.schedule(after: 1) {
            clock.advance(by: 3)
            log.add("second inner done@\(clock.now)")
        }
        clock.schedule(after: 2) { log.add("two@\(clock.now)") }
        clock.schedule(after: 9) { log.add("beyond") }
        clock.advance(by: 1)
        XCTAssertEqual(log.all.suffix(2), ["two@8.0", "second inner done@10.0"])
        XCTAssertEqual(clock.now, 10)
        XCTAssertEqual(clock.pendingCount, 1)
    }

    /// An action that advances the clock from inside every advance would never return.
    func testAdvancesInsideOneAnotherAreLimited() {
        let clock = VirtualClock()
        let ticks = Log()
        let failures = Log()
        clock.schedule(every: 1) {
            ticks.add("tick@\(clock.now)")
            do {
                try clock.checkedAdvance(by: 1)
            } catch {
                failures.add("\(error)")
            }
        }
        clock.advance(by: 1)
        XCTAssertEqual(ticks.all.count, VirtualClock.nestingLimit)
        XCTAssertEqual(ticks.all.last, "tick@16.0")
        XCTAssertEqual(failures.all, ["VirtualClock: more than 16 advances inside one another"])
        XCTAssertEqual(clock.now, 16)
        // The limit is on advances inside one another, not on how many a probe makes.
        let plain = VirtualClock()
        for _ in 0..<(VirtualClock.nestingLimit * 4) {
            plain.advance(by: 1)
        }
        XCTAssertEqual(plain.now, 64)
    }

    /// The actions run by an advance made from inside an action count toward the outer advance.
    func testNestedAdvancesShareTheLimitOnActions() throws {
        let clock = VirtualClock()
        let ticks = Log()
        let failures = Log()
        _ = try clock.checkedSchedule(after: 0) {
            do {
                try clock.checkedAdvance(by: 1)
            } catch {
                failures.add("\(error)")
            }
        }
        _ = try clock.checkedSchedule(every: 1e-5) { ticks.add("") }
        assertFails("advancing by 2.0 seconds runs more than 100000 actions") { try clock.checkedAdvance(by: 2) }
        XCTAssertEqual(failures.all, ["VirtualClock: advancing by 1.0 seconds runs more than 100000 actions"])
        XCTAssertEqual(ticks.all.count, VirtualClock.actionLimit - 1)
        // The count starts again with the next outermost advance.
        try clock.checkedAdvance(by: 1e-5)
        XCTAssertEqual(ticks.all.count, VirtualClock.actionLimit)
    }
}

final class ProbeRunLoopTests: XCTestCase {
    // The time a run gets back for waiting on a CPU (harness/run-priority.md).
    private func seconds(limit: TimeInterval, starved: TimeInterval) -> TimeInterval {
        let began = Date()
        XCTAssertFalse(ProbeRunLoop.drive(until: { false }, limit: limit, starved: { _ in starved }))
        return Date().timeIntervalSince(began)
    }

    func testARunLastsLongerByTheTimeAThreadWaitedForACPU() {
        XCTAssertGreaterThanOrEqual(seconds(limit: 0.2, starved: 0.3), 0.5)
    }

    func testTheCreditEndsAtItsMultipleOfTheTimeAskedFor() {
        let took = seconds(limit: 0.1, starved: 100)
        XCTAssertGreaterThanOrEqual(took, 0.3)
        XCTAssertLessThan(took, 10)
    }

    func testAZeroTimeoutStillChecksOnceAndEnds() {
        var checks = 0
        XCTAssertFalse(ProbeRunLoop.drive(until: { checks += 1; return false }, limit: 0, starved: { _ in 100 }))
        XCTAssertEqual(checks, 1)
    }

    #if os(Linux)
    func testThreadsThatShareCPUsAreSeenToWaitForOne() {
        let before = ProbeRunLoop.runQueueWaits()
        XCTAssertFalse(before.isEmpty)
        let count = 2 * ProcessInfo.processInfo.activeProcessorCount
        let ended = DispatchSemaphore(value: 0)
        let stop = Date(timeIntervalSinceNow: 0.3)
        for _ in 0..<count {
            Thread.detachNewThread {
                while Date() < stop {}
                ended.signal()
            }
        }
        // Read while the threads still exist: a thread that has ended is no longer listed.
        Thread.sleep(forTimeInterval: 0.25)
        let waited = ProbeRunLoop.longestWait(since: before)
        for _ in 0..<count { XCTAssertEqual(ended.wait(timeout: .now() + 60), .success) }
        XCTAssertGreaterThan(waited, 0.01)
    }
    #endif

    func testCountsAndTimesOutsideTheirRangeAreRejected() {
        XCTAssertEqual(try ProbeRunLoop.checked(passes: 0), 0)
        XCTAssertEqual(try ProbeRunLoop.checked(passes: ProbeRunLoop.passLimit), 10_000)
        for passes in [-1, Int.min, ProbeRunLoop.passLimit + 1, Int.max] {
            assertFails("the number of passes must be 0...10000, not \(passes)") { _ = try ProbeRunLoop.checked(passes: passes) }
        }
        XCTAssertEqual(try ProbeRunLoop.checked(seconds: 0, what: "a timeout"), 0)
        XCTAssertEqual(try ProbeRunLoop.checked(seconds: 1, what: "a timeout"), 1)
        let bad: [Double] = [.nan, .infinity, -.infinity, -0.001, 1.001, 1e300, -1e300]
        for seconds in bad {
            assertFails("a timeout must be 0...1.0 seconds, not \(seconds)") { _ = try ProbeRunLoop.checked(seconds: seconds, what: "a timeout") }
        }
    }

    func testRunUntilLetsATimerFire() {
        let log = Log()
        let timer = Timer(timeInterval: 0.02, repeats: false) { _ in log.add("fired") }
        RunLoop.current.add(timer, forMode: .default)
        XCTAssertTrue(ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 1))
        XCTAssertEqual(log.all, ["fired"])
    }

    func testRunUntilGivesUpAtTheTimeout() {
        let log = Log()
        let timer = Timer(fire: Date(timeIntervalSinceNow: 30), interval: 0, repeats: false) { _ in log.add("fired") }
        RunLoop.current.add(timer, forMode: .default)
        defer { timer.invalidate() }
        XCTAssertFalse(ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 0.05))
        XCTAssertEqual(log.all, [])
    }

    func testRunUntilChecksTheConditionBeforeRunning() {
        let log = Log()
        RunLoop.current.perform { log.add("performed") }
        XCTAssertTrue(ProbeRunLoop.run(until: { true }, timeout: 0))
        XCTAssertEqual(log.all, [])
        XCTAssertFalse(ProbeRunLoop.run(until: { false }, timeout: 0))
        ProbeRunLoop.turn(3)
        XCTAssertEqual(log.all, ["performed"])
    }

    func testTurnRunsWhatIsReadyWithoutWaiting() {
        let log = Log()
        let timer = Timer(fire: Date(timeIntervalSinceNow: 30), interval: 0, repeats: false) { _ in log.add("timer") }
        RunLoop.current.add(timer, forMode: .default)
        defer { timer.invalidate() }
        RunLoop.current.perform { log.add("block") }
        ProbeRunLoop.turn(0)
        XCTAssertEqual(log.all, [])
        ProbeRunLoop.turn(3)
        XCTAssertEqual(log.all, ["block"])
    }

    func testRunForLetsRepeatingTimersFireAndReturns() {
        let log = Log()
        let timer = Timer(timeInterval: 0.01, repeats: true) { _ in log.add("tick") }
        RunLoop.current.add(timer, forMode: .default)
        ProbeRunLoop.run(for: 0.2)
        timer.invalidate()
        XCTAssertGreaterThanOrEqual(log.all.count, 2)
    }

    func testRunUntilReturnsWhenNothingIsAttached() {
        let done = Log()
        let thread = Thread {
            let result = ProbeRunLoop.run(until: { false }, timeout: 0.05)
            done.add(result ? "true" : "false")
        }
        thread.start()
        XCTAssertTrue(ProbeRunLoop.run(until: { !done.all.isEmpty }, timeout: 1))
        XCTAssertEqual(done.all, ["false"])
    }

    @MainActor
    func testAHostStartsAProbeFromTheMainRunLoopInABuildWithTheRunLoopSet() {
        XCTAssertTrue(ProbeStart.isFromMainRunLoop)
        let log = Log()
        RunLoop.main.perform { log.add("performed before") }
        XCTAssertTrue(ProbeStart.run(passLimit: 1_000) {
            log.add("body, on the main thread: \(Thread.isMainThread)")
        })
        // The body ran inside a pass of the run loop, after what was put on the loop before it.
        XCTAssertEqual(log.all, ["performed before", "body, on the main thread: true"])
    }

    @MainActor
    func testWhatAProbePutsOnTheMainQueueRunsWhileItDrivesTheRunLoop() {
        let log = Log()
        XCTAssertTrue(ProbeStart.run(passLimit: 1_000) {
            DispatchQueue.main.async { log.add("queue") }
            RunLoop.current.perform { log.add("perform") }
            _ = ProbeRunLoop.run(until: { log.all.count == 2 }, timeout: 1)
        })
        XCTAssertEqual(log.all.sorted(), ["perform", "queue"])
    }
}
