// SPDX-License-Identifier: Apache-2.0

// The key sizes CryptoKit refuses (docs/spec/CryptoKit/Hashes.md, "Ended the process"): the probes
// of them end the process, so a program built against the target's module stands for them.

import Foundation
import XCTest

final class CryptoKitKeySizeTests: XCTestCase {
    func testKeySizeIsAPositiveMultipleOfEight() throws {
        let output = repository.appendingPathComponent(".build/nashi-target")
        let flags = try JSONDecoder().decode(FrameworkBuild.Flags.self, from: Data(contentsOf: output.appendingPathComponent("flags.json")))
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-key-size-\(getpid())")
        try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: work) }
        let source = work.appendingPathComponent("main.swift"), program = work.appendingPathComponent("program")
        try """
            import CryptoKit
            print(SymmetricKeySize(bitCount: Int(CommandLine.arguments[1])!).bitCount)

            """.write(to: source, atomically: true, encoding: .utf8)
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + [source.path]
                                   + flags.link_flags + ["-o", program.path], in: work)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)

        let accepted = try execute([program.path, "8"])
        XCTAssertFalse(accepted.signalled, accepted.everything)
        XCTAssertEqual(accepted.output, "8\n")
        for refused in ["0", "-8", "12"] {
            let ended = try execute([program.path, refused])
            XCTAssertTrue(ended.signalled, "\(refused): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains("bitCount must be a positive multiple of 8"), "\(refused): \(ended.everything)")
        }
    }
}
