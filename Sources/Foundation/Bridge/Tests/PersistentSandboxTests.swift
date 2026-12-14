// SPDX-License-Identifier: Apache-2.0

import Foundation
import XCTest

final class PersistentSandboxTests: XCTestCase {
    func testInstalledAppsKeepSeparateDataAcrossLaunches() throws {
        let frameworks = try FrameworkBuild.made()
        let workspace = try frameworks.fresh("persistent-sandbox")
        let source = repository.appendingPathComponent(
            "Sources/Foundation/ValueTypes/Tests/Programs/PersistentSandbox/main.swift")
        let executable = workspace.appendingPathComponent("app")
        let flags = frameworks.flags
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
                                   + [source.path] + flags.link_flags + ["-o", executable.path])
        guard compiled.status == 0 else {
            throw TestFailure(description: compiled.everything)
        }

        func nashi(_ arguments: String...) throws -> String {
            let launcher = repository.appendingPathComponent("nashi")
            let result = try execute(["/usr/bin/env", "-u", "NASHI_OUTPUT",
                                      "NASHI_DATA_CONTAINER=/unused", launcher.path] + arguments,
                                     in: workspace)
            guard result.status == 0, !result.signalled, result.errors.isEmpty else {
                throw TestFailure(description: result.everything)
            }
            return String(result.output.dropLast())
        }

        func launch(_ app: String, _ operation: String, home: String) throws -> String {
            let session = try nashi("run", app, "--wait", "--arg", operation)
            let log = workspace.appendingPathComponent(".nashi/sessions/\(session)/output.log")
            XCTAssertEqual(try String(contentsOf: log, encoding: .utf8), home + "\n")
            XCTAssertEqual(try nashi("fs", "path"), home)
            return session
        }

        let first = try nashi("install", "org.nashi.first", executable.path)
        let second = try nashi("install", "org.nashi.second", executable.path)
        XCTAssertTrue(first.hasPrefix("/"))
        XCTAssertTrue(second.hasPrefix("/"))
        XCTAssertNotEqual(first, second)
        XCTAssertEqual(try nashi("fs", "path", "--app", "org.nashi.first"), first)
        let firstSession = try launch("org.nashi.first", "write", home: first)
        _ = try launch("org.nashi.second", "empty", home: second)
        XCTAssertEqual(try nashi("install", "org.nashi.first", executable.path), first)
        XCTAssertNotEqual(try launch("org.nashi.first", "read", home: first), firstSession)
        XCTAssertEqual(try nashi("fs", "path", "--session", firstSession), first)

        for home in [first, second] {
            let attributes = try FileManager.default.attributesOfItem(atPath: home)
            XCTAssertEqual(attributes[.posixPermissions] as? Int, 0o700)
        }
    }
}
