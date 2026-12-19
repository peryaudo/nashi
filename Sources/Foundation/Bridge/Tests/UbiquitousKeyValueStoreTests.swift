// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

final class UbiquitousKeyValueStoreTests: XCTestCase {
    func testBundleEntitlementControlsInMemoryStore() throws {
        let frameworks = try FrameworkBuild.made()
        let workspace = try frameworks.fresh("ubiquitous-store")
        let bundle = workspace.appendingPathComponent("Fixture.app")
        try FileManager.default.createDirectory(at: bundle, withIntermediateDirectories: true)
        let executable = bundle.appendingPathComponent("Fixture")
        let source = repository.appendingPathComponent("Sources/Foundation/UbiquitousKeyValueStore/Tests/Programs/main.swift")
        let flags = frameworks.flags
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
                                   + [source.path] + flags.link_flags + ["-o", executable.path])
        guard compiled.status == 0 && !compiled.signalled else { throw TestFailure(description: compiled.everything) }
        let entitlements = bundle.appendingPathComponent("Fixture.entitlements")
        func run(_ mode: String) throws {
            let ended = try executeProgram([executable.path, mode], seconds: 30)
            XCTAssertEqual(ended.status, 0, ended.everything)
            XCTAssertFalse(ended.signalled)
            XCTAssertEqual(ended.errors, "")
            XCTAssertEqual(ended.output, mode + "\n")
        }
        try run("unentitled")
        for value in ["", true] as [Any] {
            let bytes = try PropertyListSerialization.data(fromPropertyList: ["com.apple.developer.ubiquity-kvstore-identifier": value], format: .xml, options: 0)
            try bytes.write(to: entitlements)
            try run("unentitled")
        }
        try Data("invalid property list".utf8).write(to: entitlements)
        try run("unentitled")
        for format in [PropertyListSerialization.PropertyListFormat.xml, .binary] {
            let bytes = try PropertyListSerialization.data(fromPropertyList: ["com.apple.developer.ubiquity-kvstore-identifier": "team.example"], format: format, options: 0)
            try bytes.write(to: entitlements)
            try run("entitled")
        }
        for mode in ["long-key", "invalid-value"] {
            let ended = try executeProgram([executable.path, mode])
            XCTAssertTrue(ended.signalled, "\(mode): \(ended.everything)")
            XCTAssertEqual(ended.output, "")
        }
        try FileManager.default.removeItem(at: entitlements)
        try run("unentitled")
    }
}
