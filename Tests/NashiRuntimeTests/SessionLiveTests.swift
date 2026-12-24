// SPDX-License-Identifier: Apache-2.0

// The live stream's server over socket pairs: docs/spec/NashiHost/SessionRequests.md, "Live stream".

#if canImport(Glibc)
import Foundation
import Glibc
import XCTest
import NashiRuntime

@MainActor
final class SessionLiveTests: XCTestCase {
    private var pixel: UInt8 = 0
    private var live: SessionLive!
    private var ends: [Int32] = []

    private func connect() -> Int32 {
        var pair: [Int32] = [-1, -1]
        XCTAssertEqual(socketpair(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0, &pair), 0)
        ends.append(pair[0])
        live.add(pair[1])
        return pair[0]
    }

    private func turn(_ seconds: TimeInterval) {
        _ = RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: seconds))
    }

    /// The pixel of the next picture of 1 × 1, or nil when none arrives within `seconds`.
    private func next(_ client: Int32, within seconds: TimeInterval) -> UInt8? {
        // 1 type byte, 3 × u32, 2 × f64 and the four bytes of the pixel.
        var message = [UInt8](repeating: 0, count: 33)
        var count = 0
        let deadline = Date(timeIntervalSinceNow: seconds)
        while count < message.count && Date() < deadline {
            turn(0.01)
            let read = message.withUnsafeMutableBytes {
                recv(client, $0.baseAddress! + count, $0.count - count, Int32(MSG_DONTWAIT))
            }
            if read > 0 { count += read }
        }
        guard count == message.count else {
            XCTAssertEqual(count, 0, "a picture arrived in part")
            return nil
        }
        XCTAssertEqual(message[0], 1)
        return message[29]
    }

    private func ready(_ client: Int32) {
        var byte: UInt8 = 1
        XCTAssertEqual(send(client, &byte, 1, 0), 1)
    }

    override func setUp() async throws {
        live = SessionLive(picture: { [unowned self] in
            .picture(SessionPicture(width: 1, height: 1, scale: 1, originX: 0, originY: 0,
                                    rgba: [pixel, 0, 0, 255]))
        }, deliver: { _ in })
    }

    override func tearDown() async throws {
        for end in ends { close(end) }
        ends = []
        // The server sees each end of file and closes its own side.
        turn(0.1)
        live = nil
    }

    func testAClientGetsWithoutAskingWhatAnothersArrivalShows() {
        let first = connect()
        XCTAssertEqual(next(first, within: 30), 0)
        ready(first)
        XCTAssertNil(next(first, within: 0.2))
        pixel = 1 // a change nothing announces, as a new minute
        let second = connect()
        XCTAssertEqual(next(second, within: 30), 1)
        XCTAssertEqual(next(first, within: 30), 1)
    }

    func testAClientThatHasNotAskedGetsTheChangeWhenItAsks() {
        let first = connect()
        XCTAssertEqual(next(first, within: 30), 0)
        pixel = 1
        let second = connect()
        XCTAssertEqual(next(second, within: 30), 1)
        XCTAssertNil(next(first, within: 0.2))
        ready(first)
        XCTAssertEqual(next(first, within: 30), 1)
    }

    func testNothingIsSentTwiceWhenAClientArrives() {
        let first = connect()
        XCTAssertEqual(next(first, within: 30), 0)
        ready(first)
        let second = connect()
        XCTAssertEqual(next(second, within: 30), 0)
        XCTAssertNil(next(first, within: 0.2))
    }
}
#endif
