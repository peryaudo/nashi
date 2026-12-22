// SPDX-License-Identifier: Apache-2.0

// Clipper2 in the target's CoreGraphics (ADR-0289): its C interface is importable with the
// target's compiler, it is part of the library, and nothing of it or of the C++ runtime is a
// public symbol there. Its operations are tested by the package (Tests/ClipperTests).

import Foundation
import XCTest

private let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()

final class ClipperTargetTests: FrameworkTestCase {
    /// The names of the symbols `nm` lists for libCoreGraphics, with the option given.
    private func symbols(_ options: [String]) throws -> [String] {
        let library = try frameworks().built.appendingPathComponent("lib/libCoreGraphics.so")
        let ended = try execute(["/usr/bin/env", "nm"] + options + [library.path])
        XCTAssertTrue(ended.status == 0 && !ended.signalled, ended.errors)
        return ended.output.split(separator: "\n").compactMap { $0.split(separator: " ").last.map(String.init) }
    }

    func testTheEngineAndItsInterfaceArePartOfCoreGraphics() throws {
        let all = try symbols([])
        XCTAssertTrue(all.contains("nashi_clip"))
        XCTAssertTrue(all.contains("nashi_clip_free"))
        XCTAssertTrue(all.contains { $0.hasPrefix("_ZN11Clipper2Lib11ClipperBase15ExecuteInternal") })
    }

    func testNothingOfTheEngineOrOfTheCxxRuntimeIsExported() throws {
        let exported = try symbols(["-D", "--defined-only"])
        XCTAssertGreaterThan(exported.count, 100, "the list of exports was not read")
        // C++ names are mangled from _Z; the runtime's own C entry points begin with __cxa_ or __gx.
        XCTAssertEqual(exported.filter { name in
            ["_Z", "__cxa_", "__gx", "nashi_clip"].contains { name.hasPrefix($0) }
        }, [])
    }

    func testTheInterfaceIsImportedByTheTargetsSwiftCompiler() throws {
        let interface = repository.appendingPathComponent("Sources/CoreGraphics/Clipper").path
        let work = try frameworks().fresh("clipper-import")
        let source = work.appendingPathComponent("main.swift")
        try """
        import CNashiClipper
        var closed = NashiClipPaths(), open = NashiClipPaths()
        let status: NashiClipStatus = nashi_clip(NashiClipUnion, NashiClipNonZero, false, NashiClipPaths(), NashiClipPaths(),
                                                 NashiClipPaths(), { _, _, _, _, _, at in at.tag }, nil, &closed, &open)
        """.write(to: source, atomically: true, encoding: .utf8)
        let flags = try frameworks().flags
        let ended = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
                                + ["-I", interface, "-typecheck", source.path], in: work)
        XCTAssertTrue(ended.silentSuccess, "status \(ended.status): \(ended.everything)")
    }
}
