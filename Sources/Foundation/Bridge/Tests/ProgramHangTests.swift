// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class ProgramHangTests: XCTestCase {
    func testProgramThatNeverEndsReportsAHang() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: directory) }
        let program = directory.appendingPathComponent("never-ends")
        try "#!/bin/sh\nexec /bin/sleep infinity\n".write(to: program, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: program.path)

        XCTAssertThrowsError(try executeProgram([program.path], seconds: 1)) { error in
            XCTAssertEqual(String(describing: error), "command reached its 1-second hang limit: \(program.path)")
        }
        XCTAssertEqual(hungBuildSeconds, 3600)
        XCTAssertEqual(hungProgramSeconds, 180)
    }
}
