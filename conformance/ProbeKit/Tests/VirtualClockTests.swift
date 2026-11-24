// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

/// A log shared with the closures of a test.
private final class Log: @unchecked Sendable {
    private let lock = NSLock()
    private var items: [String] = []
    func add(_ item: String) {
        lock.lock()
        items.append(item)
        lock.unlock()
    }
    var all: [String] {
        lock.lock()
        defer { lock.unlock() }
        return items
    }
}

final class VirtualClockTests: XCTestCase {
    func testStartsAtZeroAndOnlyMovesWhenAdvanced() {
        let clock = VirtualClock()
        XCTAssertEqual(clock.now, 0)
        XCTAssertEqual(clock.date, Date(timeIntervalSinceReferenceDate: 0))
        clock.advance(by: 1.5)
        XCTAssertEqual(clock.now, 1.5)
        XCTAssertEqual(clock.date, Date(timeIntervalSinceReferenceDate: 1.5))
        XCTAssertEqual(Recorder(probeID: "p").clock.now, 0)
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
    }
}

final class ProbeRunLoopTests: XCTestCase {
    func testRunUntilLetsATimerFire() {
        let log = Log()
        let timer = Timer(timeInterval: 0.02, repeats: false) { _ in log.add("fired") }
        RunLoop.current.add(timer, forMode: .default)
        XCTAssertTrue(ProbeRunLoop.run(until: { !log.all.isEmpty }, timeout: 5))
        XCTAssertEqual(log.all, ["fired"])
    }

    func testRunUntilGivesUpAtTheTimeout() {
        let log = Log()
        let timer = Timer(timeInterval: 30, repeats: false) { _ in log.add("fired") }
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
        ProbeRunLoop.turn(3)
        XCTAssertEqual(log.all, ["performed"])
    }

    func testTurnRunsWhatIsReadyWithoutWaiting() {
        let log = Log()
        let timer = Timer(timeInterval: 30, repeats: false) { _ in log.add("timer") }
        RunLoop.current.add(timer, forMode: .default)
        defer { timer.invalidate() }
        RunLoop.current.perform { log.add("block") }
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
        XCTAssertTrue(ProbeRunLoop.run(until: { !done.all.isEmpty }, timeout: 5))
        XCTAssertEqual(done.all, ["false"])
    }
}
