// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest
@testable import NashiRuntime

final class UnimplementedTests: XCTestCase {
    func testMessageNamesTheAPIAndWhereItIsDeclared() {
        let text = nashiUnimplementedMessage(api: "UIView.layoutSubviews()", file: "UIKit/UIView.swift", line: 12)
        XCTAssertEqual(text, "nashi: unimplemented API reached: UIView.layoutSubviews() (declared at UIKit/UIView.swift:12)")
    }

    /// Runs this test binary again as a child that calls `nashiUnimplemented`, and checks that the
    /// child is killed by a signal after printing the report: the trap can be neither silent nor survivable.
    func testTrapCrashesTheProcessWithTheReport() throws {
        if ProcessInfo.processInfo.environment["NASHI_TEST_TRAP_CHILD"] == "1" {
            SampleType().sampleMethod()
        }
        let child = Process()
        child.executableURL = URL(fileURLWithPath: CommandLine.arguments[0])
        child.arguments = ["NashiRuntimeTests.UnimplementedTests/testTrapCrashesTheProcessWithTheReport"]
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
            output.contains("nashi: unimplemented API reached: SampleType.sampleMethod() (declared at NashiRuntimeTests/UnimplementedTests.swift:"),
            "stderr was: \(output)")
    }
}

private struct SampleType {
    func sampleMethod() -> Never {
        nashiUnimplemented("SampleType.sampleMethod()")
    }
}
