// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

final class RecorderTests: XCTestCase {
    func testResultDocument() throws {
        let r = Recorder(probeID: "Combine/Operators/map_basic")
        r.record("values", [2, 4, 6])
        r.record("ratio", 1.0 / 3.0)
        r.record("nothing", nil)
        let expected = """
            {
              "probe": "Combine/Operators/map_basic",
              "records": [
                {
                  "key": "values",
                  "kind": "value",
                  "value": [2, 4, 6]
                },
                {
                  "key": "ratio",
                  "kind": "value",
                  "value": 0.333333
                },
                {
                  "key": "nothing",
                  "kind": "value",
                  "value": null
                }
              ],
              "schema": 1,
              "screenshots": []
            }

            """
        XCTAssertEqual(r.resultJSON(), expected)
        let parsed = try JSONSerialization.jsonObject(with: Data(r.resultJSON().utf8)) as? [String: Any]
        XCTAssertEqual(parsed?["probe"] as? String, "Combine/Operators/map_basic")
        XCTAssertEqual((parsed?["records"] as? [[String: Any]])?.count, 3)
    }

    func testRecordsKeepTheirOrder() {
        let r = Recorder(probeID: "p")
        for key in ["z", "a", "m", "b"] {
            r.record(key, key)
        }
        guard case .object(let document) = r.result, case .array(let records)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(records.first, .object(["key": .string("z"), "kind": .string("value"), "value": .string("z")]))
        XCTAssertEqual(records.compactMap { record -> JSONValue? in
            if case .object(let members) = record { return members["key"] }
            return nil
        }, [.string("z"), .string("a"), .string("m"), .string("b")])
    }

    func testTwoRunsGiveTheSameBytes() {
        func run() -> String {
            let r = Recorder(probeID: "p")
            r.record("d", ["b": 0.1 + 0.2, "a": 1e-9, "c": -2.5])
            r.record("s", "é\n")
            return r.resultJSON()
        }
        XCTAssertEqual(run(), run())
        XCTAssertTrue(run().contains("\"a\": 0.0,"))
        XCTAssertTrue(run().contains("\"b\": 0.3,"))
    }

    func testScreenshotsAreListedApartFromRecords() {
        let r = Recorder(probeID: "p")
        r.record("value", 1)
        r.appendScreenshot(key: "after-tap_1.final", png: Data([0x89, 0x50]))
        guard case .object(let document) = r.result, case .array(let records)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(document["screenshots"], .array([.string("after-tap_1.final")]))
        XCTAssertEqual(r.screenshots.map { $0.key }, ["after-tap_1.final"])
        XCTAssertEqual(r.screenshots.first?.png, Data([0x89, 0x50]))
    }

    func testRecordingFromSeveralThreadsLosesNothing() {
        let r = Recorder(probeID: "p")
        DispatchQueue.concurrentPerform(iterations: 200) { index in
            r.record("k\(index)", index)
        }
        guard case .object(let document) = r.result, case .array(let records)? = document["records"] else {
            return XCTFail("unexpected document")
        }
        XCTAssertEqual(records.count, 200)
    }

    // Misuse must stop the probe, not produce a document.

    func testRecordingAKeyTwiceStopsTheProbe() throws {
        try assertStops("the key \"same\" was recorded twice") {
            let r = Recorder(probeID: "p")
            r.record("same", 1)
            r.record("same", 2)
        }
    }

    func testAScreenshotKeyCollidingWithARecordStopsTheProbe() throws {
        try assertStops("the key \"same\" was recorded twice") {
            let r = Recorder(probeID: "p")
            r.record("same", 1)
            r.appendScreenshot(key: "same", png: Data())
        }
    }

    func testAnEmptyKeyStopsTheProbe() throws {
        try assertStops("a key must not be empty") {
            Recorder(probeID: "p").record("", 1)
        }
    }

    func testAValueThatIsNotJSONStopsTheProbe() throws {
        try assertStops("record(\"bad\"): the value at $[1], of type Date, cannot be made into JSON") {
            Recorder(probeID: "p").record("bad", [1, Date(timeIntervalSinceReferenceDate: 0)] as [Any])
        }
    }

    func testAScreenshotKeyThatIsNotAFileNameStopsTheProbe() throws {
        try assertStops("a screenshot key becomes a file name") {
            Recorder(probeID: "p").appendScreenshot(key: "../escape", png: Data())
        }
    }

    func testAVirtualClockGoingBackStopsTheProbe() throws {
        try assertStops("the clock cannot go back") {
            VirtualClock().advance(by: -1)
        }
    }

    func testANonFiniteAdvanceStopsTheProbe() throws {
        try assertStops("is not a representable time") {
            VirtualClock().advance(by: .nan)
        }
    }

    func testANonFiniteRunLoopTimeoutStopsTheProbe() throws {
        try assertStops("a timeout of nan seconds is not a finite time") {
            ProbeRunLoop.run(until: { false }, timeout: .nan)
        }
    }

    func testAnInfiniteRunLoopTimeoutStopsTheProbe() throws {
        try assertStops("a timeout of inf seconds is not a finite time") {
            ProbeRunLoop.run(until: { false }, timeout: .infinity)
        }
    }

    func testANonFiniteRunLoopDurationStopsTheProbe() throws {
        try assertStops("a duration of nan seconds is not a finite time") {
            ProbeRunLoop.run(for: .nan)
        }
    }

    func testANegativeNumberOfRunLoopPassesStopsTheProbe() throws {
        try assertStops("the number of passes cannot be negative (-1)") {
            ProbeRunLoop.turn(-1)
        }
    }
}

/// Runs the calling test again in a child process in which `body` executes, and checks that the
/// child is killed by a signal after printing `message`.
func assertStops(_ message: String, test: String = #function, file: StaticString = #filePath, line: UInt = #line, _ body: () -> Void) throws {
    let name = String(test.prefix { $0 != "(" })
    if ProcessInfo.processInfo.environment["PROBEKIT_TEST_TRAP_CHILD"] == name {
        body()
        return
    }
    let child = Process()
    child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
    child.arguments = ["ProbeKitTests.RecorderTests/\(name)"]
    var environment = ProcessInfo.processInfo.environment
    environment["PROBEKIT_TEST_TRAP_CHILD"] = name
    child.environment = environment
    let pipe = Pipe()
    child.standardError = pipe
    child.standardOutput = FileHandle.nullDevice
    try child.run()
    let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    child.waitUntilExit()
    XCTAssertEqual(child.terminationReason, .uncaughtSignal, "the child was not stopped; stderr: \(output)", file: file, line: line)
    XCTAssertTrue(output.contains("ProbeKit: "), "stderr was: \(output)", file: file, line: line)
    XCTAssertTrue(output.contains(message), "stderr was: \(output)", file: file, line: line)
}
