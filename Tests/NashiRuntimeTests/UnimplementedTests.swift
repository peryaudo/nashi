// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import NashiRuntime

final class UnimplementedTests: XCTestCase {
    func testMessageNamesTheAPIAndTheCallSite() {
        let text = NashiUnimplementedTrap.message(api: "UIView.layoutSubviews()", file: "App/Main.swift", line: 12)
        XCTAssertEqual(text, "nashi: unimplemented API reached: UIView.layoutSubviews() (called from App/Main.swift:12)")
    }

    /// Runs this test binary again as a child that calls `nashiUnimplemented()`, and checks that the
    /// child dies with a signal after printing the report.
    func testTrapCrashesTheProcessWithTheReport() throws {
        if ProcessInfo.processInfo.environment["NASHI_TEST_TRAP_CHILD"] == "1" {
            sampleUnimplementedAPI()
        }
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = Array(CommandLine.arguments.dropFirst())
        if !child.arguments!.contains(where: { $0.contains("testTrapCrashesTheProcessWithTheReport") }) {
            child.arguments = ["NashiRuntimeTests.UnimplementedTests/testTrapCrashesTheProcessWithTheReport"]
        }
        var environment = ProcessInfo.processInfo.environment
        environment["NASHI_TEST_TRAP_CHILD"] = "1"
        child.environment = environment
        let pipe = Pipe()
        child.standardError = pipe
        child.standardOutput = FileHandle.nullDevice
        try child.run()
        let output = String(decoding: pipe.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        child.waitUntilExit()
        XCTAssertEqual(child.terminationReason, .uncaughtSignal)
        XCTAssertTrue(
            output.contains("nashi: unimplemented API reached: sampleUnimplementedAPI() (called from NashiRuntimeTests/UnimplementedTests.swift:"),
            "stderr was: \(output)")
    }
}

private func sampleUnimplementedAPI() -> Never {
    nashiUnimplemented()
}
