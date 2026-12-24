// SPDX-License-Identifier: Apache-2.0

// What no probe can see of the keychain of Sources/Security, since a probe lives in one process
// (docs/spec/Security/GenericPasswords.md): an item outlives its launch, and apps with data
// directories of their own do not see each other's. The program is built against the modules
// tools/build made for the Nashi target; a checkout without them fails these tests.

import Foundation
import XCTest

private let program = """
    import Security

    let query: [String: Any] = [
        kSecClass as String: kSecClassGenericPassword,
        kSecAttrService as String: "service", kSecAttrAccount as String: "account",
    ]
    if CommandLine.arguments[1] == "add" {
        let item = query.merging([kSecValueData as String: Data("kept".utf8)]) { $1 }
        print(SecItemAdd(item as CFDictionary, nil))
    } else {
        var found: CFTypeRef?
        let search = query.merging([kSecReturnData as String: true]) { $1 }
        print(SecItemCopyMatching(search as CFDictionary, &found))
        print((found as? Data).map { String(decoding: $0, as: UTF8.self) } ?? "nothing")
    }
    """

final class KeychainStoreTests: XCTestCase {
    func testItemsOutliveTheLaunchAndStayInTheAppsDataDirectory() throws {
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let work = FileManager.default.temporaryDirectory
            .appendingPathComponent("nashi-keychain-\(UUID().uuidString)", isDirectory: true)
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: work) }
        let source = work.appendingPathComponent("main.swift"), built = work.appendingPathComponent("program")
        try program.write(to: source, atomically: true, encoding: .utf8)
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
            + [source.path] + flags.link_flags + ["-o", built.path], in: work)
        XCTAssertEqual(compiled.status, 0, compiled.everything)

        func launch(_ argument: String, app: String) throws -> String {
            let home = work.appendingPathComponent(app, isDirectory: true)
            try FileManager.default.createDirectory(at: home, withIntermediateDirectories: true)
            let ended = try execute(["/usr/bin/env", "NASHI_DATA_CONTAINER=" + home.path,
                                     built.path, argument], seconds: 60)
            XCTAssertFalse(ended.signalled, ended.everything)
            XCTAssertEqual(ended.status, 0, ended.everything)
            return ended.output
        }

        XCTAssertEqual(try launch("add", app: "one"), "0\n")
        XCTAssertEqual(try launch("find", app: "one"), "0\nkept\n")
        XCTAssertEqual(try launch("find", app: "other"), "-25300\nnothing\n")
        XCTAssertEqual(try launch("add", app: "one"), "-25299\n")
        XCTAssertTrue(FileManager.default.fileExists(
            atPath: work.appendingPathComponent("one/Library/Nashi/Keychain.plist").path))
    }
}
