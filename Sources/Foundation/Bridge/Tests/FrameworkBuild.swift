// SPDX-License-Identifier: Apache-2.0

// What the tests of the bridge build and run with: the modules as
// Sources/ObjCRuntime/build-frameworks makes them, once for the run of this target, and the
// commands that compile a program or a source text against them with the flags that build states
// (flags.json).

import Foundation
import XCTest

let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()

struct Ended {
    var status: Int32
    var signalled: Bool
    var output: String
    var errors: String

    var everything: String { output + errors }
}

struct TestFailure: Error, CustomStringConvertible {
    var description: String
}

/// Runs a command to its end and answers how it ended; a command that outlives `seconds` is killed.
func execute(_ command: [String], in directory: URL? = nil, seconds: TimeInterval = 900) throws -> Ended {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: command[0])
    process.arguments = Array(command.dropFirst())
    process.currentDirectoryURL = directory
    process.standardInput = FileHandle.nullDevice
    let pipes = [Pipe(), Pipe()]
    process.standardOutput = pipes[0]
    process.standardError = pipes[1]
    let read = Read()
    let readers = DispatchGroup()
    for (index, pipe) in pipes.enumerated() {
        readers.enter()
        DispatchQueue.global().async {
            read.set(index, pipe.fileHandleForReading.readDataToEndOfFile())
            readers.leave()
        }
    }
    try process.run()
    let child = process.processIdentifier
    let watchdog = DispatchWorkItem { kill(child, SIGKILL) }
    DispatchQueue.global().asyncAfter(deadline: .now() + seconds, execute: watchdog)
    process.waitUntilExit()
    watchdog.cancel()
    readers.wait()
    return Ended(status: process.terminationStatus, signalled: process.terminationReason == .uncaughtSignal,
                 output: String(decoding: read.get(0), as: UTF8.self), errors: String(decoding: read.get(1), as: UTF8.self))
}

/// What the two readers of `execute` read, each on a thread of its own.
private final class Read: @unchecked Sendable {
    private let lock = NSLock()
    private var data = [Data(), Data()]

    func set(_ index: Int, _ value: Data) {
        lock.lock()
        data[index] = value
        lock.unlock()
    }

    func get(_ index: Int) -> Data {
        lock.lock()
        defer { lock.unlock() }
        return data[index]
    }
}

nonisolated(unsafe) private var workDirectory: String?

final class FrameworkBuild: @unchecked Sendable {
    struct Flags: Decodable, Sendable {
        var version: Int
        var triple: String
        var swiftc: String
        var clang: String
        var swiftc_flags: [String]
        var clang_flags: [String]
        var link_flags: [String]
    }

    let directory: URL
    let flags: Flags
    private let lock = NSLock()
    private var places = 0

    /// The one build of the run, or why there is none.
    private static let shared: Result<FrameworkBuild, TestFailure> = {
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-bridge-tests-\(getpid())")
        workDirectory = work.path
        atexit { if let path = workDirectory { try? FileManager.default.removeItem(atPath: path) } }
        do {
            try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
            let built = work.appendingPathComponent("frameworks")
            let ended = try execute([repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks").path, "--out", built.path])
            guard ended.status == 0, !ended.signalled, ended.everything.isEmpty else {
                return .failure(TestFailure(description: "build-frameworks ended with status \(ended.status) and said:\n\(ended.everything)"))
            }
            let flags = try JSONDecoder().decode(Flags.self, from: Data(contentsOf: built.appendingPathComponent("flags.json")))
            return .success(FrameworkBuild(directory: work, flags: flags))
        } catch {
            return .failure(TestFailure(description: "build-frameworks could not be run: \(error)"))
        }
    }()

    static func made() throws -> FrameworkBuild {
        try shared.get()
    }

    private init(directory: URL, flags: Flags) {
        self.directory = directory
        self.flags = flags
    }

    var built: URL { directory.appendingPathComponent("frameworks") }

    private func fresh(_ name: String) throws -> URL {
        lock.lock()
        places += 1
        let number = places
        lock.unlock()
        let place = directory.appendingPathComponent("\(number)-\(name)")
        try FileManager.default.createDirectory(at: place, withIntermediateDirectories: true)
        return place
    }

    /// Builds the program of a directory as an app target is built: `manual.m` without automatic
    /// reference counting, every other Objective-C source with it, and the Swift sources with
    /// `Helpers.h` as their bridging header and the Swift sources `others` with them. The compilers
    /// must not say a word. Answers the program.
    func program(_ name: String, in programs: URL, with others: [URL] = []) throws -> URL {
        let sources = programs.appendingPathComponent(name)
        let work = try fresh(name)
        let names = try FileManager.default.contentsOfDirectory(atPath: sources.path).sorted()
        func silent(_ command: [String]) throws {
            let ended = try execute(command, in: work)
            guard ended.status == 0, !ended.signalled, ended.everything.isEmpty else {
                throw TestFailure(description: "\(command.joined(separator: " "))\nstatus \(ended.status)\n\(ended.everything)")
            }
        }
        var objects: [String] = []
        for file in names where file.hasSuffix(".m") {
            let object = work.appendingPathComponent(file + ".o").path
            try silent([flags.clang, "-target", flags.triple] + flags.clang_flags
                + ["-Wall", "-Werror", "-fblocks", file == "manual.m" ? "-fno-objc-arc" : "-fobjc-arc", "-I", sources.path,
                   "-c", sources.appendingPathComponent(file).path, "-o", object])
            objects.append(object)
        }
        let swift = names.filter { $0.hasSuffix(".swift") }.map { sources.appendingPathComponent($0).path } + others.map(\.path)
        let target = work.appendingPathComponent(name)
        try silent([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags
            + ["-module-name", name, "-import-objc-header", sources.appendingPathComponent("Helpers.h").path] + swift + objects
            + flags.link_flags + ["-o", target.path])
        return target
    }

    /// Type-checks a Swift source text against the modules; how the compiler ended.
    /// `triple` names another deployment version of the target than the one of the build.
    func typeCheck(_ text: String, name: String, triple: String? = nil) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent("main.swift")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.swiftc, "-target", triple ?? flags.triple] + flags.swiftc_flags + ["-typecheck", source.path], in: work)
    }

    /// Checks the syntax of an Objective-C source text against the headers; how the compiler ended.
    func checkObjectiveC(_ text: String, name: String, counted: Bool) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent("source.m")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.clang, "-target", flags.triple] + flags.clang_flags
            + ["-Wall", "-Werror", counted ? "-fobjc-arc" : "-fno-objc-arc", "-fsyntax-only", source.path], in: work)
    }
}

extension XCTestCase {
    /// Runs a program that must end with status 0, write nothing to standard error, and print
    /// exactly `checks: <count>`.
    func expectChecks(_ count: Int, of program: URL, file: StaticString = #filePath, line: UInt = #line) throws {
        let ended = try execute([program.path], seconds: 120)
        XCTAssertEqual(ended.output, "checks: \(count)\n", file: file, line: line)
        XCTAssertEqual(ended.errors, "", file: file, line: line)
        XCTAssertTrue(ended.status == 0 && !ended.signalled, "status \(ended.status)", file: file, line: line)
    }

    /// Runs a program with an argument that makes it reach an unimplemented member: it must end
    /// by the trap of `nashiUnimplemented` naming exactly `api`, and never come back from the member.
    func expectUnimplemented(_ api: String, of program: URL, reaching argument: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let ended = try execute([program.path, argument], seconds: 120)
        XCTAssertTrue(ended.signalled, "\(argument): the process ended with status \(ended.status), not by a trap", file: file, line: line)
        XCTAssertEqual(ended.output, "", "\(argument): the member returned", file: file, line: line)
        XCTAssertTrue(ended.errors.contains("nashi: unimplemented API reached: \(api) (declared at "), "\(argument): \(ended.errors)", file: file, line: line)
    }
}
