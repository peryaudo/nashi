// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

final class NashiBuildTests: XCTestCase {
    func testSwiftPMBuildCommand() throws {
        let repository = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let test = Process()
        test.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        test.arguments = ["python3", "-B", "Tests/NashiBuildTests/run_tests.py"]
        test.currentDirectoryURL = repository
        try test.run()
        test.waitUntilExit()
        XCTAssertEqual(test.terminationReason, .exit)
        XCTAssertEqual(test.terminationStatus, 0)
    }
}
