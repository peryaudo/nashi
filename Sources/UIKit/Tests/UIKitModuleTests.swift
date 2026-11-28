// SPDX-License-Identifier: Apache-2.0

// Tests of the module UIKit as Sources/UIKit/build-module builds it for the Nashi target, beside
// the modules Sources/ObjCRuntime/build-frameworks makes with the compilers toolchain/build kept.
// Both are built once for the run; every test compiles against them with the flags the builds
// state (flags.json). A machine without Nashi's toolchain fails these tests: nothing is skipped.
//
// What is held: `canImport(UIKit)` is true and `import UIKit` resolves exactly when the module is
// on the search path, acceptance test 4 of toolchain/acceptance passes with it and fails without
// it, the module declares no public symbol, and the tool refuses what it cannot build from.

import Foundation
import XCTest

private let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
private let frameworksTool = repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks").path
private let moduleTool = repository.appendingPathComponent("Sources/UIKit/build-module").path
private let acceptanceRunner = repository.appendingPathComponent("toolchain/acceptance/run").path

struct Ended {
    var status: Int32
    var signalled: Bool
    var output: String
    var errors: String

    var everything: String { output + errors }
    /// Ended with status 0 and without a word.
    var silentSuccess: Bool { status == 0 && !signalled && everything.isEmpty }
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

struct Flags: Codable, Equatable, Sendable {
    var version: Int
    var triple: String
    var swiftc: String
    var clang: String
    var swiftc_flags: [String]
    var clang_flags: [String]
    var link_flags: [String]

    static func read(_ directory: URL) throws -> Flags {
        try JSONDecoder().decode(Flags.self, from: Data(contentsOf: directory.appendingPathComponent("flags.json")))
    }
}

/// The symbol graph the compiler writes for a module, as far as the tests read it.
struct SymbolGraph: Decodable {
    struct Module: Decodable {
        var name: String
    }

    struct Symbol: Decodable {
        struct Names: Decodable {
            var title: String
        }

        var names: Names
    }

    var module: Module
    var symbols: [Symbol]

    /// The file names in the `symbols` directory of a build, sorted, and the graph of the module itself.
    static func read(_ built: URL) throws -> (files: [String], graph: SymbolGraph) {
        let directory = built.appendingPathComponent("symbols")
        let files = try FileManager.default.contentsOfDirectory(atPath: directory.path).sorted()
        let graph = try JSONDecoder().decode(SymbolGraph.self, from: Data(contentsOf: directory.appendingPathComponent("UIKit.symbols.json")))
        return (files, graph)
    }
}

nonisolated(unsafe) private var workDirectory: String?

final class ModuleBuild: @unchecked Sendable {
    let directory: URL
    /// The flags of the modules below UIKit alone, and of all the modules with UIKit.
    let below: Flags
    let flags: Flags
    private let lock = NSLock()
    private var places = 0

    /// The one build of the run, or why there is none.
    private static let shared: Result<ModuleBuild, TestFailure> = {
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-uikit-tests-\(getpid())")
        workDirectory = work.path
        atexit { if let path = workDirectory { try? FileManager.default.removeItem(atPath: path) } }
        do {
            try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
            let frameworks = work.appendingPathComponent("frameworks"), module = work.appendingPathComponent("uikit")
            for command in [[frameworksTool, "--out", frameworks.path], [moduleTool, "--frameworks", frameworks.path, "--out", module.path]] {
                let ended = try execute(command)
                guard ended.silentSuccess else {
                    return .failure(TestFailure(description: "\(command.joined(separator: " ")) ended with status \(ended.status) and said:\n\(ended.everything)"))
                }
            }
            return .success(ModuleBuild(directory: work, below: try Flags.read(frameworks), flags: try Flags.read(module)))
        } catch {
            return .failure(TestFailure(description: "the modules could not be built: \(error)"))
        }
    }()

    static func made() throws -> ModuleBuild {
        try shared.get()
    }

    private init(directory: URL, below: Flags, flags: Flags) {
        self.directory = directory
        self.below = below
        self.flags = flags
    }

    var frameworks: URL { directory.appendingPathComponent("frameworks") }
    var module: URL { directory.appendingPathComponent("uikit") }

    func fresh(_ name: String) throws -> URL {
        lock.lock()
        places += 1
        let number = places
        lock.unlock()
        let place = directory.appendingPathComponent("\(number)-\(name)")
        try FileManager.default.createDirectory(at: place, withIntermediateDirectories: true)
        return place
    }

    /// Compiles and links a Swift source text with `flags`; how the compiler ended, and the program.
    func compile(_ text: String, name: String, with flags: Flags) throws -> (ended: Ended, program: URL) {
        let work = try fresh(name)
        let source = work.appendingPathComponent("main.swift"), program = work.appendingPathComponent("program")
        try text.write(to: source, atomically: true, encoding: .utf8)
        let ended = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + [source.path] + flags.link_flags + ["-o", program.path], in: work)
        return (ended, program)
    }

    /// Runs the acceptance tests of M2 with `flags`; the runner's lines and how it ended.
    func acceptance(with flags: Flags) throws -> (lines: [String], ended: Ended) {
        var command = [acceptanceRunner, "--toolchain", frameworks.appendingPathComponent("toolchain").path, "--target", flags.triple]
        command += flags.swiftc_flags.map { "--swiftc-flag=" + $0 }
        command += flags.clang_flags.map { "--clang-flag=" + $0 }
        command += flags.link_flags.map { "--link-flag=" + $0 }
        let ended = try execute(command, seconds: 1800)
        return (ended.output.split(separator: "\n").map(String.init), ended)
    }

    /// Runs the tool on a directory of sources written here from `sources` (name to text).
    func build(_ sources: [String: String], name: String, frameworks given: URL? = nil) throws -> (ended: Ended, out: URL) {
        let work = try fresh(name)
        let directory = work.appendingPathComponent("sources"), out = work.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        for (file, text) in sources {
            try text.write(to: directory.appendingPathComponent(file), atomically: true, encoding: .utf8)
        }
        let ended = try execute([moduleTool, "--frameworks", (given ?? frameworks).path, "--out", out.path, "--sources", directory.path])
        return (ended, out)
    }
}

private let conditional = """
    #if canImport(UIKit)
    import UIKit
    print("canImport(UIKit) is true")
    #else
    print("canImport(UIKit) is false")
    #endif

    """

final class UIKitImportTests: XCTestCase {
    /// §6.1: with the module on the search path the condition is true, the import in its branch
    /// resolves, and the program links with the module's library and runs.
    func testCanImportIsTrueWithTheModule() throws {
        let build = try ModuleBuild.made()
        let with = try build.compile(conditional, name: "with", with: build.flags)
        XCTAssertTrue(with.ended.silentSuccess, with.ended.everything)
        let ran = try execute([with.program.path], seconds: 120)
        XCTAssertEqual(ran.output, "canImport(UIKit) is true\n")
        XCTAssertEqual(ran.errors, "")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
    }

    /// The module is what makes it true: the same source against the modules below UIKit alone
    /// takes the other branch, so nothing else on the target answers for UIKit.
    func testCanImportIsFalseWithoutTheModule() throws {
        let build = try ModuleBuild.made()
        let without = try build.compile(conditional, name: "without", with: build.below)
        XCTAssertTrue(without.ended.silentSuccess, without.ended.everything)
        let ran = try execute([without.program.path], seconds: 120)
        XCTAssertEqual(ran.output, "canImport(UIKit) is false\n")
        XCTAssertTrue(ran.status == 0 && !ran.signalled, "status \(ran.status)")
    }

    /// A bare `import UIKit` resolves with the module and is an error without it.
    func testImportResolvesOnlyWithTheModule() throws {
        let build = try ModuleBuild.made()
        let with = try build.compile("import UIKit\n", name: "import-with", with: build.flags)
        XCTAssertTrue(with.ended.silentSuccess, with.ended.everything)
        let without = try build.compile("import UIKit\n", name: "import-without", with: build.below)
        XCTAssertEqual(without.ended.status, 1, without.ended.everything)
        XCTAssertTrue(without.ended.errors.contains("error: no such module 'UIKit'"), without.ended.errors)
    }

    /// The flags the tool states are those of the modules below it with its own search paths added.
    func testFlagsExtendThoseOfTheModulesBelow() throws {
        let build = try ModuleBuild.made()
        var expected = build.below
        let include = build.module.appendingPathComponent("include").path, lib = build.module.appendingPathComponent("lib").path
        expected.swiftc_flags += ["-I", include]
        expected.link_flags += ["-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib]
        XCTAssertEqual(build.flags, expected)
        for made in ["include/UIKit.swiftmodule", "lib/libUIKit.so", "symbols/UIKit.symbols.json"] {
            var isDirectory: ObjCBool = true
            XCTAssertTrue(FileManager.default.fileExists(atPath: build.module.appendingPathComponent(made).path, isDirectory: &isDirectory), made)
            XCTAssertFalse(isDirectory.boolValue, made)
        }
    }
}

final class UIKitAcceptanceTests: XCTestCase {
    /// PROMPT.md §9.1 M2, acceptance test 4, in full: the program whose sources stop the build
    /// unless `os(iOS)` and `canImport(UIKit)` are both true builds, runs, and prints both branches.
    func testAcceptanceTestFourPasses() throws {
        let build = try ModuleBuild.made()
        let (lines, ended) = try build.acceptance(with: build.flags)
        XCTAssertEqual(lines.count, 5, ended.everything)
        XCTAssertEqual(lines.filter { $0.hasPrefix("4 ") }, ["4 ios-conditions: pass"], ended.errors)
    }

    /// Without the module the same run fails test 4 at the `#error` of the UIKit condition, and
    /// not at the `os(iOS)` one: the pass above is owed to the module.
    func testAcceptanceTestFourFailsWithoutTheModule() throws {
        let build = try ModuleBuild.made()
        let (lines, ended) = try build.acceptance(with: build.below)
        XCTAssertEqual(lines.count, 5, ended.everything)
        let four = lines.filter { $0.hasPrefix("4 ") }
        XCTAssertEqual(four.count, 1, ended.everything)
        XCTAssertTrue(four.first?.hasPrefix("4 ios-conditions: fail: ") == true, ended.everything)
        XCTAssertTrue(four.first?.hasSuffix("error: canImport(UIKit) is false for this target") == true, ended.everything)
        XCTAssertFalse(ended.everything.contains("os(iOS) is false"), ended.everything)
        XCTAssertEqual(ended.status, 1)
    }
}

final class UIKitPublicSymbolTests: XCTestCase {
    /// The module has no public symbol yet: the compiler's symbol graph of it is empty, and there
    /// is no second graph, which is where members added to another module's types are written.
    func testTheModuleDeclaresNoPublicSymbol() throws {
        let (files, graph) = try SymbolGraph.read(try ModuleBuild.made().module)
        XCTAssertEqual(files, ["UIKit.symbols.json"])
        XCTAssertEqual(graph.module.name, "UIKit")
        XCTAssertEqual(graph.symbols.map(\.names.title), [])
    }

    /// The graph does show a public declaration when there is one, and an extension of a type of
    /// another module as a second file, so the test above fails once the module declares either.
    func testTheSymbolGraphShowsPublicDeclarations() throws {
        let build = try ModuleBuild.made()
        let declared = try build.build(["One.swift": "public func nashiDeclared() {}\nfunc notPublic() {}\n"], name: "declared")
        XCTAssertTrue(declared.ended.silentSuccess, declared.ended.everything)
        let one = try SymbolGraph.read(declared.out)
        XCTAssertEqual(one.files, ["UIKit.symbols.json"])
        XCTAssertEqual(one.graph.symbols.map(\.names.title), ["nashiDeclared()"])

        let extended = try build.build(["Two.swift": "extension Int { public func nashiExtended() {} }\n"], name: "extended")
        XCTAssertTrue(extended.ended.silentSuccess, extended.ended.everything)
        let two = try SymbolGraph.read(extended.out)
        XCTAssertEqual(two.files, ["UIKit.symbols.json", "UIKit@Swift.symbols.json"])
        XCTAssertEqual(two.graph.symbols.map(\.names.title), [])
    }
}

final class UIKitBuildToolTests: XCTestCase {
    private func expectFailure(_ ended: Ended, saying said: String, file: StaticString = #filePath, line: UInt = #line) {
        XCTAssertEqual(ended.status, 1, ended.everything, file: file, line: line)
        XCTAssertFalse(ended.signalled, file: file, line: line)
        XCTAssertEqual(ended.output, "", file: file, line: line)
        XCTAssertTrue(ended.errors.hasPrefix("build-module: "), ended.errors, file: file, line: line)
        XCTAssertTrue(ended.errors.contains(said), ended.errors, file: file, line: line)
    }

    /// A source the compiler rejects fails the build with the compiler's diagnostic, and so does
    /// one it only warns about: the module builds without a word or not at all.
    func testACompilerDiagnosticFailsTheBuild() throws {
        let build = try ModuleBuild.made()
        let wrong = try build.build(["Wrong.swift": "let number: Int = \"text\"\n"], name: "wrong")
        expectFailure(wrong.ended, saying: "error: cannot convert value of type 'String'")
        XCTAssertFalse(FileManager.default.fileExists(atPath: wrong.out.appendingPathComponent("flags.json").path))
        let warned = try build.build(["Warned.swift": "func f() { let unused = 1 }\n"], name: "warned")
        expectFailure(warned.ended, saying: "the compiler said something")
        XCTAssertFalse(FileManager.default.fileExists(atPath: warned.out.appendingPathComponent("flags.json").path))
    }

    /// Every source of the directory is built, and only a regular file named *.swift is one: no
    /// source at all, a link, a directory of that name, and a suffix in another case are refused.
    func testSourcesAreTheRegularSwiftFilesOfTheDirectory() throws {
        let build = try ModuleBuild.made()
        let both = try build.build(["A.swift": "public func nashiFirst() {}\n", "B.swift": "public func nashiSecond() {}\n", "notes.txt": "not a source\n"], name: "both")
        XCTAssertTrue(both.ended.silentSuccess, both.ended.everything)
        XCTAssertEqual(try SymbolGraph.read(both.out).graph.symbols.map(\.names.title).sorted(), ["nashiFirst()", "nashiSecond()"])

        expectFailure(try build.build(["notes.txt": "not a source\n"], name: "none").ended, saying: "no source of UIKit (*.swift) is in ")
        expectFailure(try build.build(["A.SWIFT": "\n", "B.swift": "\n"], name: "case").ended, saying: "A.SWIFT is not a regular file named *.swift")

        for kind in ["link", "directory"] {
            let work = try build.fresh("sources-\(kind)")
            let sources = work.appendingPathComponent("sources")
            try FileManager.default.createDirectory(at: sources, withIntermediateDirectories: true)
            try "\n".write(to: sources.appendingPathComponent("Real.swift"), atomically: true, encoding: .utf8)
            let odd = sources.appendingPathComponent("Odd.swift")
            if kind == "link" {
                try FileManager.default.createSymbolicLink(at: odd, withDestinationURL: sources.appendingPathComponent("Real.swift"))
            } else {
                try FileManager.default.createDirectory(at: odd, withIntermediateDirectories: true)
            }
            let ended = try execute([moduleTool, "--frameworks", build.frameworks.path, "--out", work.appendingPathComponent("out").path, "--sources", sources.path])
            expectFailure(ended, saying: "Odd.swift is not a regular file named *.swift")
        }
        let missing = try build.fresh("sources-missing")
        let ended = try execute([moduleTool, "--frameworks", build.frameworks.path, "--out", missing.appendingPathComponent("out").path,
                                 "--sources", missing.appendingPathComponent("absent").path])
        expectFailure(ended, saying: "absent: No such file or directory")
    }

    /// The flags of the modules below are read strictly: a directory without them, text that is
    /// not JSON, another version, a missing, unknown, or duplicated key, a value of another kind,
    /// a text no command can take as an argument (U+0000, a lone surrogate), and a compiler that
    /// is not there each fail the build by name, before anything is made.
    func testTheFlagsOfTheModulesBelowAreHeldToTheirFormat() throws {
        let build = try ModuleBuild.made()
        let good = try JSONSerialization.jsonObject(with: Data(contentsOf: build.frameworks.appendingPathComponent("flags.json"))) as! [String: Any]
        func text(_ change: (inout [String: Any]) -> Void) throws -> String {
            var object = good
            change(&object)
            return String(decoding: try JSONSerialization.data(withJSONObject: object), as: UTF8.self)
        }
        let unpaired = "NASHI-UNPAIRED"
        func surrogate(_ change: (inout [String: Any]) -> Void) throws -> String {
            let written = try text(change)
            XCTAssertEqual(written.components(separatedBy: unpaired).count, 2, written)
            return written.replacingOccurrences(of: unpaired, with: "\\ud800")
        }
        let cases: [(String, String?, String)] = [
            ("absent", nil, "flags.json: No such file or directory"),
            ("not-json", "{", "flags.json is not JSON"),
            ("empty", "", "flags.json is not JSON"),
            ("list", "[]", "flags.json does not hold an object"),
            ("version", try text { $0["version"] = 2 }, "has the version 2; this tool reads version 1"),
            ("version-text", try text { $0["version"] = "1" }, "has the version \"1\"; this tool reads version 1"),
            ("version-true", "{\"version\": true}", "has the version true; this tool reads version 1"),
            ("missing", try text { $0["link_flags"] = nil }, "has the keys clang, clang_flags, swiftc, swiftc_flags, triple, version;"),
            ("unknown", try text { $0["more"] = 1 }, "has the keys clang, clang_flags, link_flags, more, swiftc,"),
            ("duplicate", "{\"version\": 1, \"version\": 1}", "the key \"version\" is given twice"),
            ("triple", try text { $0["triple"] = 7 }, "triple is not a text"),
            ("flag", try text { $0["swiftc_flags"] = ["-I", 7] }, "swiftc_flags is not a list of texts"),
            ("flags", try text { $0["link_flags"] = "-L" }, "link_flags is not a list of texts"),
            ("triple-nul", try text { $0["triple"] = "a\u{0}b" }, "triple holds a text that cannot be an argument of a command"),
            ("triple-surrogate", try surrogate { $0["triple"] = unpaired }, "triple holds a text that cannot be an argument of a command"),
            ("flag-nul", try text { $0["link_flags"] = ["-L", "a\u{0}b"] }, "link_flags holds a text that cannot be an argument of a command"),
            ("flag-surrogate", try surrogate { $0["swiftc_flags"] = ["-I", unpaired] }, "swiftc_flags holds a text that cannot be an argument of a command"),
            ("clang-flag-surrogate", try surrogate { $0["clang_flags"] = [unpaired] }, "clang_flags holds a text that cannot be an argument of a command"),
            ("compiler-nul", try text { $0["swiftc"] = "/bin/a\u{0}b" }, "swiftc holds a text that cannot be an argument of a command"),
            ("compiler", try text { $0["swiftc"] = "/nonexistent/swiftc" }, "swiftc is /nonexistent/swiftc, which is not an executable file"),
            ("relative", try text { $0["clang"] = "clang" }, "clang is clang, which is not an executable file"),
        ]
        for (name, flags, said) in cases {
            let given = try build.fresh("flags-\(name)")
            if let flags {
                try flags.write(to: given.appendingPathComponent("flags.json"), atomically: true, encoding: .utf8)
            }
            let ended = try build.build(["One.swift": "\n"], name: "flags-\(name)-build", frameworks: given)
            expectFailure(ended.ended, saying: said)
            XCTAssertFalse(FileManager.default.fileExists(atPath: ended.out.path), name)
        }
        let linked = try build.fresh("flags-link")
        try FileManager.default.createSymbolicLink(at: linked.appendingPathComponent("flags.json"), withDestinationURL: build.frameworks.appendingPathComponent("flags.json"))
        expectFailure(try build.build(["One.swift": "\n"], name: "flags-link-build", frameworks: linked).ended, saying: "flags.json is not a regular file")
    }

    /// The output directory is the tool's own: one that holds something else is refused and left
    /// as it was, one that is the directory of the modules below is refused, and a second run
    /// over the first replaces what the first made.
    func testTheOutputDirectoryIsReplacedOnlyWhenTheToolMadeIt() throws {
        let build = try ModuleBuild.made()
        let work = try build.fresh("out")
        let sources = work.appendingPathComponent("sources"), out = work.appendingPathComponent("out")
        try FileManager.default.createDirectory(at: sources, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(at: out, withIntermediateDirectories: true)
        let source = sources.appendingPathComponent("One.swift"), kept = out.appendingPathComponent("kept.txt")
        try "public func nashiBefore() {}\n".write(to: source, atomically: true, encoding: .utf8)
        try "someone's\n".write(to: kept, atomically: true, encoding: .utf8)
        let command = [moduleTool, "--frameworks", build.frameworks.path, "--out", out.path, "--sources", sources.path]

        expectFailure(try execute(command), saying: "holds something this tool did not make")
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: out.path), ["kept.txt"])
        try FileManager.default.removeItem(at: kept)

        let first = try execute(command)
        XCTAssertTrue(first.silentSuccess, first.everything)
        XCTAssertEqual(try SymbolGraph.read(out).graph.symbols.map(\.names.title), ["nashiBefore()"])

        try "extension Int { public func nashiAfter() {} }\n".write(to: source, atomically: true, encoding: .utf8)
        let second = try execute(command)
        XCTAssertTrue(second.silentSuccess, second.everything)
        XCTAssertEqual(try SymbolGraph.read(out).graph.symbols.map(\.names.title), [])

        try "public func nashiLast() {}\n".write(to: source, atomically: true, encoding: .utf8)
        let third = try execute(command)
        XCTAssertTrue(third.silentSuccess, third.everything)
        let last = try SymbolGraph.read(out)
        XCTAssertEqual(last.files, ["UIKit.symbols.json"], "the second graph of the run before was left behind")
        XCTAssertEqual(last.graph.symbols.map(\.names.title), ["nashiLast()"])

        let file = work.appendingPathComponent("file")
        try "a file\n".write(to: file, atomically: true, encoding: .utf8)
        expectFailure(try execute([moduleTool, "--frameworks", build.frameworks.path, "--out", file.path, "--sources", sources.path]), saying: "file is not a directory")
        let same = try execute([moduleTool, "--frameworks", build.frameworks.path, "--out", build.frameworks.path, "--sources", sources.path])
        expectFailure(same, saying: "--out and --frameworks are the same directory")
        XCTAssertEqual(try Flags.read(build.frameworks), build.below)
    }

    /// A wrong command line is status 2 and builds nothing; --timeout is a whole number of seconds
    /// from 1 to 86400, and both ends of that range are taken.
    func testAWrongCommandLineIsStatusTwo() throws {
        let build = try ModuleBuild.made()
        let work = try build.fresh("usage")
        let out = work.appendingPathComponent("out").path
        let absent = work.appendingPathComponent("absent").path
        for timeout in ["-1", "0", "86401", "10000000000", "1000000000000000000000000000000", "1.5", "inf", ""] {
            let ended = try execute([moduleTool, "--frameworks", absent, "--out", out, "--timeout", timeout])
            XCTAssertEqual(ended.status, 2, "--timeout \(timeout)\n" + ended.everything)
            XCTAssertFalse(ended.signalled, "--timeout \(timeout)")
            XCTAssertTrue(ended.errors.contains("build-module: error: argument --timeout: ") || ended.errors.contains("build-module: error: --timeout must be from 1 to 86400"), ended.errors)
            XCTAssertFalse(ended.errors.contains("Traceback"), ended.errors)
            XCTAssertFalse(FileManager.default.fileExists(atPath: out), "--timeout \(timeout)")
        }
        // Inside the range the command line is right, and the run goes on to fail at its input.
        for timeout in ["1", "86400"] {
            let ended = try execute([moduleTool, "--frameworks", absent, "--out", out, "--timeout", timeout])
            expectFailure(ended, saying: "flags.json: No such file or directory")
            XCTAssertFalse(FileManager.default.fileExists(atPath: out), "--timeout \(timeout)")
        }
        for arguments in [["--out", out], ["--frameworks", build.frameworks.path], ["--frameworks", build.frameworks.path, "--out", out, "--timeout", "0"],
                          ["--frameworks", build.frameworks.path, "--out", out, "--timeout", "nan"], ["--frameworks", build.frameworks.path, "--out", out, "more"]] {
            let ended = try execute([moduleTool] + arguments)
            XCTAssertEqual(ended.status, 2, arguments.joined(separator: " ") + "\n" + ended.everything)
            XCTAssertFalse(FileManager.default.fileExists(atPath: out), arguments.joined(separator: " "))
        }
    }
}
