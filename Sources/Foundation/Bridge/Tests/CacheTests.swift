// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

final class CacheTests: XCTestCase {
    func testLimitsDelegateAndKeys() throws {
        let frameworks = try FrameworkBuild.made()
        let executable = try frameworks.fresh("cache").appendingPathComponent("Cache")
        let source = repository.appendingPathComponent("Sources/Foundation/Cache/Tests/Programs/main.swift")
        let flags = frameworks.flags
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
                                   + [source.path] + flags.link_flags + ["-o", executable.path])
        guard compiled.status == 0 && !compiled.signalled else { throw TestFailure(description: compiled.everything) }
        let ended = try executeProgram([executable.path])
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertFalse(ended.signalled)
        XCTAssertEqual(ended.errors, "")
        XCTAssertEqual(ended.output, "0 failures\n")
        for use in ["read", "set", "remove", "remove-all", "count-limit", "cost-limit"] {
            let ended = try executeProgram([executable.path, use])
            XCTAssertTrue(ended.signalled, "\(use): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains("NSCache: its delegate used the objects of the cache"), "\(use): \(ended.everything)")
        }
    }
}
