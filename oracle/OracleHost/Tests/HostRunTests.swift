// SPDX-License-Identifier: Apache-2.0

// The host is held to oracle/OracleHost/README.md ("Plan", "Journal", "Output"), which is also
// what oracle/OracleHost/run.py is tested against; neither side is tested against the other.

import Foundation
import XCTest
@testable import OracleHostCore
@testable import ProbeKit

private let digestA = String(repeating: "a", count: 64)
private let digestB = String(repeating: "b", count: 64)

private func planJSON(_ members: [String: Any]) -> Data {
    var plan: [String: Any] = [
        "plan": 1,
        "run": "r1-l1",
        "timeout_seconds": 5,
        "locale": Locale.current.identifier,
        "timezone": TimeZone.current.identifier,
        "probes": [["id": "Host/Run/first", "source_sha256": digestA]],
    ]
    for (key, value) in members {
        plan[key] = value
    }
    return try! JSONSerialization.data(withJSONObject: plan)
}

private func temporaryDirectory() throws -> URL {
    let url = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-host-\(UUID().uuidString)")
    try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    return url
}

private func journalLines(_ directory: URL) throws -> [String] {
    let text = try String(contentsOf: directory.appendingPathComponent("out/journal.txt"), encoding: .utf8)
    XCTAssertTrue(text.hasSuffix("\n"), "the journal does not end with a newline")
    return text.split(separator: "\n").map(String.init)
}

private let table: [RegisteredProbe] = [
    RegisteredProbe(id: "Host/Run/crash", isHoldout: false, run: { r in r.record("", 1) }),
    RegisteredProbe(id: "Host/Run/first", isHoldout: false, run: { r in r.record("one", 1) }),
    RegisteredProbe(id: "Host/Run/hang", isHoldout: false, run: { _ in Thread.sleep(forTimeInterval: 30) }),
    RegisteredProbe(id: "Host/Run/second", isHoldout: true, run: { r in r.record("two", [2.5, 3.0]) }),
    RegisteredProbe(id: "Host/Run/shot", isHoldout: false, run: { r in
        r.record("seen", true)
        try! r.appendScreenshot(key: "whole", png: Data(Recorder.pngSignature + [1, 2, 3]))
    }),
    RegisteredProbe(id: "Host/Run/silent", isHoldout: false, run: { _ in }),
]

final class HostPlanTests: XCTestCase {
    func testReadsThePlanOfTheContract() throws {
        let plan = try HostPlan(data: planJSON(["probes": [
            ["id": "Host/Run/first", "source_sha256": digestA],
            ["id": "Host/Run/second", "source_sha256": digestB],
        ]]))
        XCTAssertEqual(plan.run, "r1-l1")
        XCTAssertEqual(plan.timeout, 5)
        XCTAssertEqual(plan.probes, [
            HostPlan.Entry(id: "Host/Run/first", sourceSHA256: digestA),
            HostPlan.Entry(id: "Host/Run/second", sourceSHA256: digestB),
        ])
    }

    func testRefusesWhatIsNotAPlan() {
        let cases: [(String, Data)] = [
            ("not a JSON object", Data("[]".utf8)),
            ("not a JSON object", Data("{".utf8)),
            ("not of format 1", planJSON(["plan": 2])),
            ("not of format 1", planJSON(["plan": "1"])),
            ("run token", planJSON(["run": ""])),
            ("run token", planJSON(["run": "a b"])),
            ("run token", planJSON(["run": "../x"])),
            ("timeout_seconds", planJSON(["timeout_seconds": 0])),
            ("timeout_seconds", planJSON(["timeout_seconds": -1])),
            ("timeout_seconds", planJSON(["timeout_seconds": 601])),
            ("timeout_seconds", planJSON(["timeout_seconds": "5"])),
            ("not a JSON object", Data(#"{"plan":1,"run":"r","timeout_seconds":1e999,"locale":"a","timezone":"b","probes":[]}"#.utf8)),
            ("no locale or no time zone", planJSON(["locale": ""])),
            ("no locale or no time zone", planJSON(["timezone": 3])),
            ("lists no probes", planJSON(["probes": [Any]()])),
            ("lists no probes", planJSON(["probes": "Host/Run/first"])),
            ("lacks its id", planJSON(["probes": [["id": "Host/Run/first"]]])),
            ("not <Module>/<Area>/<name>", planJSON(["probes": [["id": "Host/first", "source_sha256": digestA]]])),
            ("not <Module>/<Area>/<name>", planJSON(["probes": [["id": "Host/../first", "source_sha256": digestA]]])),
            ("64 lowercase hexadecimal", planJSON(["probes": [["id": "Host/Run/first", "source_sha256": "abc"]]])),
            ("64 lowercase hexadecimal", planJSON(["probes": [["id": "Host/Run/first", "source_sha256": String(repeating: "A", count: 64)]]])),
            ("twice", planJSON(["probes": [
                ["id": "Host/Run/first", "source_sha256": digestA], ["id": "Host/Run/first", "source_sha256": digestA],
            ]])),
        ]
        for (expected, data) in cases {
            do {
                _ = try HostPlan(data: data)
                XCTFail("accepted a plan that should fail with: \(expected)")
            } catch {
                XCTAssertTrue("\(error)".contains(expected), "expected \"\(expected)\", got: \(error)")
            }
        }
    }

    // .claude/agents/nashi-implementer.md R58: the kind of every value of the plan is decided
    // from the JSON text, so a boolean, a number, and a string are never taken for one another, on
    // the Mac or on Linux.

    /// The text of a plan in which `member` has the JSON value `value`; with `inProbe`, the member
    /// is one of the plan's one probe.
    private func planText(_ member: String, _ value: String, inProbe: Bool = false) -> Data {
        var plan = [
            "plan": "1", "run": "\"r1-l1\"", "timeout_seconds": "5", "locale": "\"en_US_POSIX\"", "timezone": "\"UTC\"",
        ]
        var probe = ["id": "\"Host/Run/first\"", "source_sha256": "\"\(digestA)\""]
        if inProbe {
            probe[member] = value
        } else {
            plan[member] = value
        }
        if plan["probes"] == nil {
            plan["probes"] = "[{" + probe.sorted { $0.key < $1.key }.map { "\"\($0.key)\": \($0.value)" }.joined(separator: ", ") + "}]"
        }
        return Data(("{" + plan.sorted { $0.key < $1.key }.map { "\"\($0.key)\": \($0.value)" }.joined(separator: ", ") + "}").utf8)
    }

    private func assertRefused(_ data: Data, _ expected: String, line: UInt = #line) {
        do {
            _ = try HostPlan(data: data)
            XCTFail("accepted \(String(decoding: data, as: UTF8.self))", line: line)
        } catch {
            XCTAssertTrue("\(error)".contains(expected), "expected \"\(expected)\" for \(String(decoding: data, as: UTF8.self)), got: \(error)", line: line)
        }
    }

    func testTheHelperWritesAPlanTheHostAccepts() throws {
        let plan = try HostPlan(data: planText("run", "\"r2\""))
        XCTAssertEqual(plan.run, "r2")
        XCTAssertEqual(plan.timeout, 5)
        XCTAssertEqual(plan.probes, [HostPlan.Entry(id: "Host/Run/first", sourceSHA256: digestA)])
    }

    func testANumberIsANumberHoweverItIsWritten() throws {
        XCTAssertEqual(try HostPlan(data: planText("timeout_seconds", "5")).timeout, 5)
        XCTAssertEqual(try HostPlan(data: planText("timeout_seconds", "5.0")).timeout, 5)
        XCTAssertEqual(try HostPlan(data: planText("timeout_seconds", "2.5")).timeout, 2.5)
        XCTAssertEqual(try HostPlan(data: planText("timeout_seconds", "25e-1")).timeout, 2.5)
        XCTAssertEqual(try HostPlan(data: planText("plan", "1.0")).run, "r1-l1")
        assertRefused(planText("plan", "1.5"), "not of format 1")
        assertRefused(planText("plan", "0"), "not of format 1")
        assertRefused(planText("plan", "-1"), "not of format 1")
    }

    func testABooleanIsNeverANumber() {
        for value in ["true", "false"] {
            assertRefused(planText("plan", value), "not of format 1")
            assertRefused(planText("timeout_seconds", value), "timeout_seconds")
            assertRefused(planText("plan", "[\(value)]"), "not of format 1")
            assertRefused(planText("timeout_seconds", "[\(value)]"), "timeout_seconds")
            assertRefused(planText("timeout_seconds", "{\"seconds\": \(value)}"), "timeout_seconds")
        }
    }

    func testAStringIsNeverANumberAndNothingIsInPlaceOfOne() {
        for value in ["\"1\"", "\"true\"", "null", "[1]", "{\"value\": 1}"] {
            assertRefused(planText("plan", value), "not of format 1")
            assertRefused(planText("timeout_seconds", value), "timeout_seconds")
        }
    }

    func testABooleanOrANumberIsNeverAString() {
        for value in ["true", "false", "1", "0", "1.5", "null", "[\"r1\"]", "[true]", "{\"run\": \"r1\"}"] {
            assertRefused(planText("run", value), "run token")
            assertRefused(planText("locale", value), "no locale or no time zone")
            assertRefused(planText("timezone", value), "no locale or no time zone")
            assertRefused(planText("id", value, inProbe: true), "lacks its id")
            assertRefused(planText("source_sha256", value, inProbe: true), "lacks its id")
        }
    }

    func testTheListOfProbesHoldsNothingButObjects() {
        for value in ["true", "1", "null", "\"Host/Run/first\"", "{}"] {
            assertRefused(planText("probes", value), "lists no probes")
        }
        for value in ["true", "1", "1.5", "null", "\"Host/Run/first\"", "[]"] {
            assertRefused(planText("probes", "[\(value)]"), "lacks its id")
        }
    }

    func testAnIdIsOneThatTheRegistrationTableCanHold() throws {
        for id in ["Host/Run/_first9", "H0_st/R_9/9"] {
            XCTAssertEqual(try HostPlan(data: planText("id", "\"\(id)\"", inProbe: true)).probes.map(\.id), [id])
        }
        for id in ["9Host/Run/first", "_Host/Run/first", "Host/9Run/first", "Host/_Run/first", "Host//first", "Host/Run/", "Host/Run/fir st",
                   "Host/Run/first/more", "Hôst/Run/first", "Host/Run/first.swift"] {
            assertRefused(planText("id", "\"\(id)\"", inProbe: true), "not <Module>/<Area>/<name>")
        }
    }
}

final class HostRunTests: XCTestCase {
    @MainActor
    private func runToEnd(_ directory: URL, plan: Data, table rows: [RegisteredProbe] = table) throws -> Int {
        try plan.write(to: directory.appendingPathComponent("plan.json"))
        let run = try HostRun(directory: directory, table: rows, publicClassNames: [])
        var steps = 0
        while run.runNext() {
            steps += 1
            XCTAssertLessThan(steps, 100)
        }
        XCTAssertFalse(run.runNext(), "a finished run ran again")
        return steps
    }

    @MainActor
    func testRunsThePlannedProbesInOrderAndWritesTheirDocuments() throws {
        let directory = try temporaryDirectory()
        // What an earlier launch left must not be taken for this one's output.
        let stale = directory.appendingPathComponent("out/results/Host/Run")
        try FileManager.default.createDirectory(at: stale, withIntermediateDirectories: true)
        try Data("stale".utf8).write(to: stale.appendingPathComponent("crash.json"))

        let steps = try runToEnd(directory, plan: planJSON(["probes": [
            ["id": "Host/Run/second", "source_sha256": digestB],
            ["id": "Host/Run/first", "source_sha256": digestA],
        ]]))
        XCTAssertEqual(steps, 2)

        let lines = try journalLines(directory)
        XCTAssertEqual(lines.count, 7)
        XCTAssertEqual(lines[0], "begin r1-l1")
        XCTAssertTrue(lines[1].hasPrefix("env {"))
        XCTAssertEqual(Array(lines[2...]), ["start Host/Run/second", "done Host/Run/second", "start Host/Run/first", "done Host/Run/first", "end"])

        let environment = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(lines[1].dropFirst(4).utf8)) as? [String: Any])
        XCTAssertEqual(Set(environment.keys), ["locale", "locale_expected", "timezone", "timezone_expected"])
        XCTAssertEqual(environment["locale"] as? String, Locale.current.identifier)
        XCTAssertEqual(environment["locale"] as? String, environment["locale_expected"] as? String)
        XCTAssertEqual(environment["timezone"] as? String, environment["timezone_expected"] as? String)

        // The document is the one ProbeKit writes for the same records and the planned digest.
        let expected = Recorder(probeID: "Host/Run/second")
        expected.record("two", [2.5, 3.0])
        let second = try String(contentsOf: directory.appendingPathComponent("out/results/Host/Run/second.json"), encoding: .utf8)
        XCTAssertEqual(second, expected.resultJSON(sourceSHA256: digestB))
        let first = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: directory.appendingPathComponent("out/results/Host/Run/first.json"))) as? [String: Any])
        XCTAssertEqual(first["probe"] as? String, "Host/Run/first")
        XCTAssertEqual(first["source_sha256"] as? String, digestA)
        XCTAssertEqual((first["records"] as? [Any])?.count, 1)

        XCTAssertFalse(FileManager.default.fileExists(atPath: stale.appendingPathComponent("crash.json").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("out/shots").path))
    }

    @MainActor
    func testWritesScreenshotsBelowShots() throws {
        let directory = try temporaryDirectory()
        _ = try runToEnd(directory, plan: planJSON(["probes": [["id": "Host/Run/shot", "source_sha256": digestA]]]))
        let png = try Data(contentsOf: directory.appendingPathComponent("out/shots/Host/Run/shot/whole.png"))
        XCTAssertEqual(png, Data(Recorder.pngSignature + [1, 2, 3]))
        let document = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: directory.appendingPathComponent("out/results/Host/Run/shot.json"))) as? [String: Any])
        XCTAssertEqual(document["screenshots"] as? [String], ["whole"])
    }

    @MainActor
    func testAPlannedProbeThatTheTableLacksIsJournaledAsMissing() throws {
        let directory = try temporaryDirectory()
        _ = try runToEnd(directory, plan: planJSON(["probes": [
            ["id": "Host/Run/absent", "source_sha256": digestA],
            ["id": "Host/Run/first", "source_sha256": digestA],
        ]]))
        XCTAssertEqual(Array(try journalLines(directory)[2...]), ["missing Host/Run/absent", "start Host/Run/first", "done Host/Run/first", "end"])
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("out/results/Host/Run/absent.json").path))
    }

    @MainActor
    func testAnotherLocaleStopsBeforeAnyProbe() throws {
        let directory = try temporaryDirectory()
        let other = Locale.current.identifier == "fr_CA" ? "ja_JP" : "fr_CA"
        let steps = try runToEnd(directory, plan: planJSON(["locale": other]))
        XCTAssertEqual(steps, 0)
        let lines = try journalLines(directory)
        XCTAssertEqual(lines.count, 3)
        XCTAssertTrue(lines[1].contains("\"locale_expected\":\"\(other)\""), lines[1])
        XCTAssertEqual(lines[2], "stop environment")
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("out/results").path))
    }

    @MainActor
    func testAnUnknownTimeZoneStopsBeforeAnyProbe() throws {
        let directory = try temporaryDirectory()
        let before = TimeZone.current
        let steps = try runToEnd(directory, plan: planJSON(["timezone": "Nowhere/Nothing"]))
        XCTAssertEqual(steps, 0)
        let lines = try journalLines(directory)
        XCTAssertTrue(lines[1].contains("\"timezone_expected\":null"), lines[1])
        XCTAssertEqual(lines.last, "stop environment")
        XCTAssertEqual(TimeZone.current, before)
    }

    func testRefusesAnUnusablePlanAndATableWithARowTwice() throws {
        let directory = try temporaryDirectory()
        XCTAssertThrowsError(try HostRun(directory: directory, table: table, publicClassNames: [])) { error in
            XCTAssertTrue("\(error)".contains("cannot be read"), "\(error)")
        }
        try planJSON(["plan": 9]).write(to: directory.appendingPathComponent("plan.json"))
        XCTAssertThrowsError(try HostRun(directory: directory, table: table, publicClassNames: [])) { error in
            XCTAssertTrue("\(error)".contains("not of format 1"), "\(error)")
        }
        try planJSON([:]).write(to: directory.appendingPathComponent("plan.json"))
        XCTAssertThrowsError(try HostRun(directory: directory, table: table + [table[1]], publicClassNames: [])) { error in
            XCTAssertTrue("\(error)".contains("lists Host/Run/first twice"), "\(error)")
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: directory.appendingPathComponent("out").path), "a refused run wrote output")
    }

    /// Runs the calling test again in a child process, where it runs `plan` in the directory the
    /// parent made, and returns how the child ended.
    private func runInChild(_ plan: Data, test: String = #function) throws -> (directory: URL, reason: Process.TerminationReason, status: Int32, errors: String)? {
        let name = String(test.prefix { $0 != "(" })
        let variable = "ORACLE_HOST_TEST_CHILD"
        if let path = ProcessInfo.processInfo.environment[variable] {
            let directory = URL(fileURLWithPath: path)
            MainActor.assumeIsolated {
                let run = try! HostRun(directory: directory, table: table, publicClassNames: [])
                while run.runNext() {}
            }
            return nil
        }
        let directory = try temporaryDirectory()
        try plan.write(to: directory.appendingPathComponent("plan.json"))
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = ["\(String(reflecting: type(of: self)))/\(name)"]
        var environment = ProcessInfo.processInfo.environment
        environment[variable] = directory.path
        environment["SWIFT_BACKTRACE"] = "enable=no"
        child.environment = environment
        let pipe = Pipe()
        child.standardError = pipe
        child.standardOutput = FileHandle.nullDevice
        try child.run()
        let errors = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        child.waitUntilExit()
        return (directory, child.terminationReason, child.terminationStatus, errors)
    }

    func testAProbeThatCrashesLeavesItsStartAsTheLastLine() throws {
        guard let child = try runInChild(planJSON(["probes": [
            ["id": "Host/Run/first", "source_sha256": digestA],
            ["id": "Host/Run/crash", "source_sha256": digestA],
            ["id": "Host/Run/second", "source_sha256": digestB],
        ]])) else { return }
        XCTAssertEqual(child.reason, .uncaughtSignal, child.errors)
        XCTAssertEqual(Array(try journalLines(child.directory)[2...]), ["start Host/Run/first", "done Host/Run/first", "start Host/Run/crash"])
        XCTAssertTrue(child.errors.contains("OracleHost: start Host/Run/crash\n"), child.errors)
        XCTAssertTrue(child.errors.contains("ProbeKit: "), child.errors)
        XCTAssertTrue(FileManager.default.fileExists(atPath: child.directory.appendingPathComponent("out/results/Host/Run/first.json").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: child.directory.appendingPathComponent("out/results/Host/Run/crash.json").path))
    }

    func testAProbeThatRecordsNothingGetsNoDocument() throws {
        guard let child = try runInChild(planJSON(["probes": [["id": "Host/Run/silent", "source_sha256": digestA]]])) else { return }
        XCTAssertEqual(child.reason, .uncaughtSignal, child.errors)
        XCTAssertEqual(try journalLines(child.directory).last, "start Host/Run/silent")
        XCTAssertTrue(child.errors.contains("recorded nothing"), child.errors)
        XCTAssertFalse(FileManager.default.fileExists(atPath: child.directory.appendingPathComponent("out/results").path))
    }

    func testAProbeThatRunsPastItsTimeEndsTheHostWithATimeoutLine() throws {
        let started = Date()
        guard let child = try runInChild(planJSON(["timeout_seconds": 0.2, "probes": [
            ["id": "Host/Run/first", "source_sha256": digestA],
            ["id": "Host/Run/hang", "source_sha256": digestA],
            ["id": "Host/Run/second", "source_sha256": digestB],
        ]])) else { return }
        XCTAssertEqual(child.reason, .exit, child.errors)
        XCTAssertEqual(child.status, HostRun.timeoutExitStatus)
        XCTAssertEqual(Array(try journalLines(child.directory)[2...]), ["start Host/Run/first", "done Host/Run/first", "start Host/Run/hang", "timeout Host/Run/hang"])
        XCTAssertLessThan(Date().timeIntervalSince(started), 20, "the host waited for the probe")
        XCTAssertFalse(FileManager.default.fileExists(atPath: child.directory.appendingPathComponent("out/results/Host/Run/hang.json").path))
    }
}
