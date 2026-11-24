// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import ProbeKit

/// The registration table. `RegistryFixture/` holds three probes and the table that
/// `tools/gen-registry` writes for them (its self-test keeps that file equal to its output), all
/// compiled into this target, so the compiler has already accepted the generated table against
/// ProbeKit's types when these tests run.
final class RegistryTests: XCTestCase {
    /// The docstring of `tools/gen-registry`, the one statement of the table's format, with every
    /// run of white space as one space.
    private func statement() throws -> String {
        var root = URL(fileURLWithPath: #filePath)
        for _ in 0..<4 { root.deleteLastPathComponent() }
        let tool = try String(contentsOf: root.appendingPathComponent("tools/gen-registry"), encoding: .utf8)
        let parts = tool.components(separatedBy: "\"\"\"")
        guard parts.count >= 3 else {
            throw ProbeKitError("tools/gen-registry has no docstring to read the statement from")
        }
        return parts[1].split(whereSeparator: { $0 == " " || $0 == "\n" }).joined(separator: " ")
    }

    func testTheGeneratedTableListsTheFixtureProbesSortedByID() {
        let table = registeredProbes()
        XCTAssertEqual(table.map(\.id), [
            "ProbeKitFixture/Table/held_back", "ProbeKitFixture/Table/main_actor", "ProbeKitFixture/Table/plain",
        ])
        XCTAssertEqual(table.map(\.isHoldout), [true, false, false])
    }

    /// Each row runs the function its ID names: the records are those of that probe's source.
    func testEachRowRunsItsOwnProbeOnTheMainActor() throws {
        var documents: [String: String] = [:]
        for probe in registeredProbes() {
            let recorder = Recorder(probeID: probe.id)
            MainActor.assumeIsolated { probe.run(recorder) }
            documents[probe.id] = try recorder.document().serialized()
        }
        XCTAssertEqual(documents, [
            "ProbeKitFixture/Table/held_back":
                #"{"probe":"ProbeKitFixture/Table/held_back","records":[{"key":"fired","kind":"value","value":true}],"schema":1,"screenshots":[]}"#,
            "ProbeKitFixture/Table/main_actor":
                #"{"probe":"ProbeKitFixture/Table/main_actor","records":[{"key":"state","kind":"value","value":"main actor"}],"schema":1,"screenshots":[]}"#,
            "ProbeKitFixture/Table/plain":
                #"{"probe":"ProbeKitFixture/Table/plain","records":[{"key":"values","kind":"value","value":[2,4,6]}],"schema":1,"screenshots":[]}"#,
        ])
    }

    /// The declarations the statement gives, held to it by the compiler: these lines compile only
    /// while `ProbeFunction` is exactly `@MainActor (Recorder) -> Void` and a row has the stated
    /// members and initializer.
    func testTheTypesAreTheOnesTheStatementGives() throws {
        let text = try statement()
        for declaration in [
            "public typealias ProbeFunction = @MainActor (Recorder) -> Void",
            "public struct RegisteredProbe: Sendable",
            "public let id: String", "public let isHoldout: Bool", "public let run: ProbeFunction",
            "public init(id: String, isHoldout: Bool, run: @escaping ProbeFunction)",
        ] {
            XCTAssertTrue(text.contains("`\(declaration)`"), declaration)
        }
        let unisolated: @Sendable (Recorder) -> Void = { $0.record("unisolated", 1) }
        let isolated: @MainActor (Recorder) -> Void = { $0.record("isolated", 2) }
        let functions: [ProbeFunction] = [unisolated, isolated]
        let stated: [@MainActor (Recorder) -> Void] = functions
        let rows: [RegisteredProbe] = stated.map { RegisteredProbe(id: "M/A/n", isHoldout: true, run: $0) }
        let sendable: [any Sendable] = rows
        XCTAssertEqual(sendable.count, 2)
        let id: String = rows[0].id
        let isHoldout: Bool = rows[0].isHoldout
        XCTAssertEqual(id, "M/A/n")
        XCTAssertTrue(isHoldout)
        let recorder = Recorder(probeID: id)
        for row in rows {
            let run: ProbeFunction = row.run
            MainActor.assumeIsolated { run(recorder) }
        }
        XCTAssertEqual(try recorder.document().serialized(), #"{"probe":"M/A/n","records":[{"key":"unisolated","kind":"value","value":1},{"key":"isolated","kind":"value","value":2}],"schema":1,"screenshots":[]}"#)
    }

    /// The statement says an `async` or `throws` function does not convert to `ProbeFunction`.
    /// Each call below has one overload it can take; were `ProbeFunction` to admit the function,
    /// the call would be ambiguous or the overloads the same declaration, and this file would
    /// not compile.
    func testAnAsyncOrThrowingFunctionIsNotAProbeFunction() throws {
        let text = try statement()
        XCTAssertTrue(text.contains("An `async` or `throws` function does not convert to `ProbeFunction`, so the compiler refuses the table that names one."))
        XCTAssertEqual(functionKind(probeKitFixtureAsynchronous), "async")
        XCTAssertEqual(functionKind(probeKitFixtureThrowing), "throws")
        XCTAssertEqual(functionKind(probeKitFixtureAsynchronousThrowing), "async throws")
        XCTAssertEqual(functionKind(probe_ProbeKitFixture_Table_plain), "probe")
        XCTAssertEqual(functionKind(probe_ProbeKitFixture_Table_main_actor), "probe")
    }

    func testTheTableFormatIsTheOneTheStatementGives() throws {
        let format = RegisteredProbe.tableFormat
        let text = try statement()
        XCTAssertTrue(text.contains("The table (format \(format)) "), "the statement names another format than \(format)")
        XCTAssertEqual(text.components(separatedBy: "The table (format ").count, 2)
        XCTAssertTrue(text.contains("`// Table format: \(format)`"))
        XCTAssertTrue(text.contains("`RegisteredProbe.requireTableFormat(\(format))`"))
        XCTAssertNoThrow(try RegisteredProbe.check(tableFormat: format))
        for other in [format - 1, format + 1, 0, -format, Int.min, Int.max] {
            assertFails("the registration table has format \(other), and this ProbeKit takes format \(format)") {
                try RegisteredProbe.check(tableFormat: other)
            }
        }
    }

    func testATableOfAnotherFormatStopsTheRun() throws {
        try assertStops("the registration table has format 1, and this ProbeKit takes format 2", in: self) {
            RegisteredProbe.requireTableFormat(1)
        }
    }

    func testARowWithAMalformedIDStopsTheRun() throws {
        try assertStops("the probe ID \"Combine/map_basic\" is not <Module>/<Area>/<name>", in: self) {
            _ = RegisteredProbe(id: "Combine/map_basic", isHoldout: false) { _ in }
        }
    }
}

private func probeKitFixtureAsynchronous(_ r: Recorder) async {}
private func probeKitFixtureThrowing(_ r: Recorder) throws {}
private func probeKitFixtureAsynchronousThrowing(_ r: Recorder) async throws {}

private func functionKind(_ function: ProbeFunction) -> String { "probe" }
private func functionKind(_ function: @MainActor (Recorder) async -> Void) -> String { "async" }
private func functionKind(_ function: @MainActor (Recorder) throws -> Void) -> String { "throws" }
private func functionKind(_ function: @MainActor (Recorder) async throws -> Void) -> String { "async throws" }
