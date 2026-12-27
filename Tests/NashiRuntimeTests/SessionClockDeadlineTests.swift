// SPDX-License-Identifier: Apache-2.0

import XCTest
@testable import NashiRuntime

final class SessionClockDeadlineTests: XCTestCase {
    func testTimerBecomingDueDuringDeadlineSelectionPreventsAdvance() {
        let clock = SessionClock(drivenByLoops: true)
        let start = clock.now().uptime
        let timer = start + 1_000
        clock.addSource(next: { [unowned clock] in
            _ = clock.now()
            return timer
        }, wake: {})

        XCTAssertTrue(clock.move(toward: start + 1_000_000_000))
        XCTAssertEqual(clock.now().uptime, timer + 1_000)
    }

    func testDueBlockPreventsMovingPastNextDeadline() {
        let clock = SessionClock(drivenByLoops: true)
        let start = clock.now().uptime
        let next = start + 100_000_000
        let limit = start + 1_000_000_000
        clock.schedule(after: next - start) {}
        XCTAssertFalse(clock.runDue())
        clock.schedule(after: 0) {}

        XCTAssertTrue(clock.move(toward: limit))
        XCTAssertLessThan(clock.now().uptime, next)
        XCTAssertTrue(clock.runDue())
        XCTAssertFalse(clock.runDue())

        XCTAssertTrue(clock.move(toward: limit))
        XCTAssertEqual(clock.now().uptime, next + 1_000)
        XCTAssertTrue(clock.runDue())
    }
}
