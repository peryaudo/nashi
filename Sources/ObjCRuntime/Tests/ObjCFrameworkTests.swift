// SPDX-License-Identifier: Apache-2.0

// Tests of the modules over the Objective-C runtime: ObjectiveC (Sources/ObjCRuntime) and the
// root class and memory management of Foundation (Sources/Foundation/Root, Memory). Tests
// reuse the checkout's target frameworks when available. Each test compiles programs with
// the flags in flags.json, runs them, and checks what they print. A machine without Nashi's
// toolchain fails these tests: nothing is skipped.
//
// The programs are below each part's Tests/Programs. A program prints one line for each of its
// checks that fails and, last, `checks: <n>`; the number is stated here, so a check that is no
// longer made fails the test as one that fails does.

import Foundation
import XCTest

private let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
private let runtimePrograms = repository.appendingPathComponent("Sources/ObjCRuntime/Tests/Programs")
private let rootPrograms = repository.appendingPathComponent("Sources/Foundation/Root/Tests/Programs")
private let memoryPrograms = repository.appendingPathComponent("Sources/Foundation/Memory/Tests/Programs")
private let buildTool = repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks")

/// The modules as build-frameworks made them, and what a client passes to use them.
final class Frameworks: @unchecked Sendable {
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
    let built: URL
    let flags: Flags
    private let lock = NSLock()
    private var programs = 0

    /// The one build of the run, or why there is none.
    static let shared: Result<Frameworks, TestFailure> = {
        let work = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-framework-tests-\(getpid())")
        workDirectory = work.path
        atexit { if let path = workDirectory { try? FileManager.default.removeItem(atPath: path) } }
        do {
            try FileManager.default.createDirectory(at: work, withIntermediateDirectories: true)
            let built = try TargetTestBuild.frameworks(in: repository, scratch: work)
            let flags = try JSONDecoder().decode(Flags.self, from: Data(contentsOf: built.appendingPathComponent("flags.json")))
            return .success(Frameworks(directory: work, built: built, flags: flags))
        } catch {
            return .failure(TestFailure(description: "the framework build could not be loaded: \(error)"))
        }
    }()

    init(directory: URL, built: URL, flags: Flags) {
        self.directory = directory
        self.built = built
        self.flags = flags
    }

    func fresh(_ name: String) throws -> URL {
        lock.lock()
        programs += 1
        let number = programs
        lock.unlock()
        let made = directory.appendingPathComponent("\(number)-\(name)")
        try FileManager.default.createDirectory(at: made, withIntermediateDirectories: true)
        return made
    }

    /// The command that compiles one Objective-C or C source of a program.
    func clangCommand(_ source: URL, counted: Bool, into object: URL, including: URL) -> [String] {
        [flags.clang, "-target", flags.triple] + flags.clang_flags
            + ["-Wall", "-Werror", "-fblocks", counted ? "-fobjc-arc" : "-fno-objc-arc", "-I", including.path, "-c", source.path, "-o", object.path]
    }

    /// Builds the program of a directory as an app target is built: the sources named in `manual`
    /// and every C source without automatic reference counting, every other Objective-C source
    /// with it, and the Swift sources with `Helpers.h` as their bridging header when there is one.
    /// The compilers must not say a word. Answers the program.
    func program(_ name: String, in programs: URL, manual: Set<String> = ["manual.m"]) throws -> URL {
        let sources = programs.appendingPathComponent(name)
        let work = try fresh(name)
        let names = try FileManager.default.contentsOfDirectory(atPath: sources.path).sorted()
        var objects: [String] = []
        for file in names where file.hasSuffix(".m") || file.hasSuffix(".c") {
            let object = work.appendingPathComponent(file + ".o")
            let command = clangCommand(sources.appendingPathComponent(file), counted: file.hasSuffix(".m") && !manual.contains(file), into: object, including: sources)
            let ended = try execute(command, in: work)
            guard ended.status == 0, ended.everything.isEmpty else {
                throw TestFailure(description: "\(command.joined(separator: " "))\nstatus \(ended.status)\n\(ended.everything)")
            }
            objects.append(object.path)
        }
        let swift = names.filter { $0.hasSuffix(".swift") }.map { sources.appendingPathComponent($0).path }
        let header = names.contains("Helpers.h") ? ["-import-objc-header", sources.appendingPathComponent("Helpers.h").path] : []
        let target = work.appendingPathComponent(name)
        let command = [flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + ["-module-name", name] + header + swift + objects
            + flags.link_flags + ["-o", target.path]
        let ended = try execute(command, in: work)
        guard ended.status == 0, ended.everything.isEmpty else {
            throw TestFailure(description: "\(command.joined(separator: " "))\nstatus \(ended.status)\n\(ended.everything)")
        }
        return target
    }

    /// Type-checks a Swift source text against the modules; how the compiler ended.
    func typeCheck(_ text: String, name: String) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent("main.swift")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + ["-typecheck", source.path], in: work)
    }

    /// Checks the syntax of an Objective-C source text against the headers; how the compiler ended.
    /// With a `standard` of C++ the text is Objective-C++ of that standard.
    func checkObjectiveC(_ text: String, name: String, counted: Bool, standard: String? = nil) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent(standard == nil ? "source.m" : "source.mm")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.clang, "-target", flags.triple] + flags.clang_flags + (standard.map { ["-std=" + $0] } ?? [])
                       + ["-Wall", "-Werror", counted ? "-fobjc-arc" : "-fno-objc-arc", "-fsyntax-only", source.path], in: work)
    }

    /// Checks the syntax of a C source text against the headers, or with a `standard` of C++
    /// that of a C++ text of that standard: no Objective-C in either; how the compiler ended.
    func checkPlain(_ text: String, name: String, standard: String? = nil) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent(standard == nil ? "source.c" : "source.cpp")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.clang, "-target", flags.triple] + flags.clang_flags + (standard.map { ["-std=" + $0] } ?? [])
                       + ["-Wall", "-Werror", "-fsyntax-only", source.path], in: work)
    }

    /// Compiles a C++ source text against the headers, or an Objective-C++ text when
    /// `objective`, to assembly on the standard output; how the compiler ended.
    func assembly(_ text: String, name: String, objective: Bool, standard: String) throws -> Ended {
        let work = try fresh(name)
        let source = work.appendingPathComponent(objective ? "source.mm" : "source.cpp")
        try text.write(to: source, atomically: true, encoding: .utf8)
        return try execute([flags.clang, "-target", flags.triple] + flags.clang_flags + ["-std=" + standard]
                       + (objective ? ["-fno-objc-arc"] : []) + ["-S", "-o", "-", source.path], in: work)
    }
}

nonisolated(unsafe) private var workDirectory: String?

class FrameworkTestCase: XCTestCase {
    func frameworks(file: StaticString = #filePath, line: UInt = #line) throws -> Frameworks {
        switch Frameworks.shared {
        case .success(let frameworks): return frameworks
        case .failure(let failure): throw failure
        }
    }

    /// Runs a program that must end with status 0, write nothing to standard error, and print
    /// exactly `checks: <count>`.
    func expectChecks(_ count: Int, of program: URL, arguments: [String] = [], file: StaticString = #filePath, line: UInt = #line) throws {
        let ended = try execute([program.path] + arguments)
        XCTAssertEqual(ended.output, "checks: \(count)\n", file: file, line: line)
        XCTAssertEqual(ended.errors, "", file: file, line: line)
        XCTAssertTrue(ended.status == 0 && !ended.signalled, "status \(ended.status)", file: file, line: line)
    }

    /// Runs a program with an argument that makes it reach an unimplemented member: it must end
    /// by the trap of `nashiUnimplemented` naming exactly `api`, and never come back from the member.
    func expectUnimplemented(_ api: String, of program: URL, reaching argument: String, file: StaticString = #filePath, line: UInt = #line) throws {
        let ended = try execute([program.path, argument])
        XCTAssertTrue(ended.signalled, "\(argument): the process ended with status \(ended.status), not by a trap", file: file, line: line)
        XCTAssertEqual(ended.output, "", "\(argument): the member returned", file: file, line: line)
        XCTAssertTrue(ended.errors.contains("nashi: unimplemented API reached: \(api) (declared at "), "\(argument): \(ended.errors)", file: file, line: line)
    }
}

// MARK: - The build

final class FrameworkBuildTests: FrameworkTestCase {
    func testImageCodecsDecodeFixturesAndEncodeJPEG() throws {
        let frameworks = try frameworks()
        let executable = frameworks.built.appendingPathComponent("obj/image-codecs-test")
        try expectChecks(7, of: executable)
    }

    func testAnimatedImageSourcesComposeFramesInAnyOrder() throws {
        let program = try frameworks().program("AnimatedSources", in: runtimePrograms)
        try expectChecks(32, of: program)
        for argument in ["gif-profile", "webp-profile"] {
            try expectUnimplemented("CGImageSourceCreateImageAtIndex", of: program, reaching: argument)
        }
    }

    func testImageSourcePropertiesDropWhatTheyCannotRead() throws {
        let program = try frameworks().program("SourceProperties", in: runtimePrograms)
        try expectChecks(10, of: program)
    }

    /// Header-only HEIC is recognized with libheif. Without it the trap names the missing library (ADR-0389).
    func testHEICHeadersAndMissingLibraryDiagnostic() throws {
        let found = try execute(["/usr/bin/env", "pkg-config", "--exists", "libheif"])
        XCTAssertTrue(found.status == 0 || found.status == 1, "pkg-config ended with status \(found.status): \(found.everything)")
        let program = try frameworks().program("HEICRefusal", in: runtimePrograms)
        try expectChecks(4, of: program)
        for argument in ["heic", "heix", "mif1", "incremental"] {
            if found.status == 0 {
                try expectChecks(3, of: program, arguments: [argument])
            } else {
                try expectUnimplemented("CGImageSource: HEIC needs libheif, which this build did not find", of: program, reaching: argument)
            }
        }
    }

    /// build-frameworks itself, with libheif hidden from pkg-config: ImageIO compiles and links
    /// without it, and its trap names it (ADR-0389).
    func testABuildWithoutLibheifLinksNoneAndItsTrapNamesIt() throws {
        let present = try frameworks()
        let work = try present.fresh("without-libheif")
        let out = work.appendingPathComponent("frameworks")
        let made = try execute(["/usr/bin/env", "python3", "-B", runtimePrograms.appendingPathComponent("HEICRefusal/without_libheif.py").path,
                                repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks").path, present.built.path, out.path])
        guard made.silentSuccess else {
            throw TestFailure(description: "the build without libheif ended with status \(made.status): \(made.everything)")
        }
        let flags = try JSONDecoder().decode(Frameworks.Flags.self, from: Data(contentsOf: out.appendingPathComponent("flags.json")))
        let program = try Frameworks(directory: work, built: out, flags: flags).program("HEICRefusal", in: runtimePrograms)
        let loaded = try execute(["/usr/bin/env", "ldd", program.path])
        XCTAssertTrue(loaded.status == 0 && loaded.output.contains(out.appendingPathComponent("lib/libImageIO.so").path), loaded.everything)
        XCTAssertFalse(loaded.output.contains("libheif.so"), loaded.output)
        try expectChecks(4, of: program)
        for argument in ["heic", "heix", "mif1", "incremental"] {
            try expectUnimplemented("CGImageSource: HEIC needs libheif, which this build did not find", of: program, reaching: argument)
        }
    }

    func testBuildHoldsTheModulesTheirLibrariesAndTheFlags() throws {
        let frameworks = try frameworks()
        let built = frameworks.built
        for library in ["libNashiRuntime.so", "libswiftObjectiveC.so", "libCoreGraphics.so", "libFoundation.so", "libImageIO.so", "libCoreFoundation.so"] {
            XCTAssertTrue(FileManager.default.fileExists(atPath: built.appendingPathComponent("lib/\(library)").path), library)
        }
        for module in ["NashiRuntime", "ObjectiveC", "CoreGraphics", "Foundation", "ImageIO", "CoreFoundation"] {
            XCTAssertTrue(FileManager.default.fileExists(atPath: built.appendingPathComponent("include/\(module).swiftmodule").path), module)
        }
        XCTAssertEqual(frameworks.flags.version, 1)
        XCTAssertTrue(frameworks.flags.triple.hasSuffix("-nashi-linux-gnu"), frameworks.flags.triple)
        let resources = built.appendingPathComponent("lib/swift")
        let plugins = built.appendingPathComponent("host-plugins").resolvingSymlinksInPath()
        let pluginServer = built.appendingPathComponent("swift-plugin-server").resolvingSymlinksInPath()
        XCTAssertTrue(FileManager.default.fileExists(atPath: plugins.appendingPathComponent("libFoundationMacros.so").path))
        XCTAssertTrue(FileManager.default.isExecutableFile(atPath: pluginServer.path))
        XCTAssertEqual(frameworks.flags.swiftc_flags, [
            "-I", built.appendingPathComponent("include").path,
            "-resource-dir", resources.path,
            "-module-cache-path", built.appendingPathComponent("obj/module-cache").path,
            "-external-plugin-path", "\(plugins.path)#\(pluginServer.path)",
        ])
        let arch = try XCTUnwrap(frameworks.flags.triple.split(separator: "-").first)
        for file in ["libobjc.so", "libobjc.so.A", "\(arch)/libobjc.so", "\(arch)/libobjc.so.A", "\(arch)/objcrt.o"] {
            let linked = resources.appendingPathComponent("nashi/\(file)")
            let local = built.appendingPathComponent("obj/objc4/lib/\(linked.lastPathComponent)")
            XCTAssertTrue(FileManager.default.fileExists(atPath: linked.path), file)
            XCTAssertEqual(linked.resolvingSymlinksInPath().path, local.resolvingSymlinksInPath().path, file)
        }
        XCTAssertEqual(frameworks.flags.clang_flags, ["-isystem", built.appendingPathComponent("include").path])
        let lib = built.appendingPathComponent("lib").path
        XCTAssertEqual(frameworks.flags.link_flags, ["-L", lib, "-Xlinker", "-rpath", "-Xlinker", lib])
    }

    func testFoundationHeaderIncludesEveryHeaderOfEveryPart() throws {
        let frameworks = try frameworks()
        let umbrella = try String(contentsOf: frameworks.built.appendingPathComponent("include/Foundation/Foundation.h"), encoding: .utf8)
        var expected: [String] = []
        let foundation = repository.appendingPathComponent("Sources/Foundation")
        for part in try FileManager.default.contentsOfDirectory(atPath: foundation.path).sorted() {
            let headers = foundation.appendingPathComponent(part).appendingPathComponent("include/Foundation")
            guard FileManager.default.fileExists(atPath: headers.path) else { continue }
            expected += try FileManager.default.contentsOfDirectory(atPath: headers.path).filter { $0.hasSuffix(".h") }
        }
        XCTAssertTrue(expected.contains("NSObject.h") && expected.contains("NSZone.h") && expected.contains("NSAutoreleasePool.h"), "\(expected)")
        let included = umbrella.split(separator: "\n").filter { $0.hasPrefix("#include <Foundation/") }.map { String($0.dropFirst("#include <Foundation/".count).dropLast()) }
        XCTAssertEqual(included, expected.sorted())
        for name in expected {
            XCTAssertTrue(FileManager.default.fileExists(atPath: frameworks.built.appendingPathComponent("include/Foundation/\(name)").path), name)
        }
    }

    func testRefusesADirectoryItDidNotMake() throws {
        let frameworks = try frameworks()
        let foreign = try frameworks.fresh("foreign")
        let kept = foreign.appendingPathComponent("kept.txt")
        try "kept".write(to: kept, atomically: true, encoding: .utf8)
        let ended = try execute([buildTool.path, "--out", foreign.path, "--swiftc", frameworks.flags.swiftc])
        XCTAssertEqual(ended.status, 1)
        XCTAssertTrue(ended.errors.contains("holds something this tool did not make"), ended.errors)
        XCTAssertEqual(try FileManager.default.contentsOfDirectory(atPath: foreign.path), ["kept.txt"])
        XCTAssertEqual(try String(contentsOf: kept, encoding: .utf8), "kept")
    }

    func testWithoutACompilerThereIsNoBuildAndNoDirectory() throws {
        let frameworks = try frameworks()
        let out = frameworks.directory.appendingPathComponent("never-made")
        let ended = try execute([buildTool.path, "--out", out.path, "--swiftc", frameworks.directory.appendingPathComponent("no-such/bin/swiftc").path])
        XCTAssertEqual(ended.status, 3)
        XCTAssertTrue(ended.errors.contains("is not an executable file"), ended.errors)
        XCTAssertFalse(FileManager.default.fileExists(atPath: out.path))
    }

    func testWrongCommandLineIsStatusTwo() throws {
        XCTAssertEqual(try execute([buildTool.path]).status, 2)
        XCTAssertEqual(try execute([buildTool.path, "--out", "x", "--timeout", "0"]).status, 2)
    }
}

// MARK: - ObjectiveC

final class ObjectiveCModuleTests: FrameworkTestCase {
    /// Every declaration of the module has the Swift type the documentation states for it.
    func testDeclarationsHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try frameworks()
        let ended = try execute([try frameworks.program("Signatures", in: runtimePrograms).path])
        XCTAssertEqual(ended.output, "compared: 191\n")
        XCTAssertEqual(ended.errors, "")
        XCTAssertEqual(ended.status, 0)
    }

    /// The comparison of the program Signatures takes one type alone: with another nullability, or
    /// another integer type, the same line does not compile.
    func testTheComparisonOfSignaturesIsExact() throws {
        let frameworks = try frameworks()
        let preamble = "import ObjectiveC\nfunc same<T>(_ declared: T.Type, _ documented: T.Type) {}\n"
        let right = try frameworks.typeCheck(preamble + "same(type(of: class_getName), ((AnyClass?) -> UnsafePointer<CChar>).self)\n", name: "exact-right")
        XCTAssertEqual(right.status, 0, right.everything)
        for (name, wrong) in [("nonnull-parameter", "same(type(of: class_getName), ((AnyClass) -> UnsafePointer<CChar>).self)"),
                              ("nullable-result", "same(type(of: class_getName), ((AnyClass?) -> UnsafePointer<CChar>?).self)"),
                              ("integer", "same(type(of: class_getVersion), ((AnyClass?) -> Int).self)"),
                              ("selector", "same(type(of: sel_getName), ((OpaquePointer) -> UnsafePointer<CChar>).self)"),
                              ("bool-pointer", "same(objc_hook_getClass.self, (@convention(c) (UnsafePointer<CChar>, AutoreleasingUnsafeMutablePointer<AnyClass?>) -> Bool).self)")] {
            let ended = try frameworks.typeCheck(preamble + wrong + "\n", name: "exact-" + name)
            XCTAssertEqual(ended.status, 1, "\(wrong)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error: cannot convert value of type"), "\(wrong)\n\(ended.errors)")
        }
    }

    /// The module used from Swift, from Objective-C with and without automatic reference counting,
    /// and from C.
    func testRuntimeFromSwiftObjectiveCAndC() throws {
        try expectChecks(129, of: try frameworks().program("Runtime", in: runtimePrograms))
    }

    /// OBJC_OLD_DISPATCH_PROTOTYPES is 0 for Objective-C unless the client defines it: IMP and
    /// the functions that send a message then take no arguments and are cast before a call.
    /// A client that defines it as something else calls them as they are.
    func testDispatchFunctionsAreCastUnlessTheClientAsksForTheOlderPrototypes() throws {
        let frameworks = try frameworks()
        let include = "#include <objc/message.h>\n"
        let calls = [("msgSend", "return objc_msgSend(o, s);"), ("imp", "return i(o, s);"),
                     ("msgSendSuper", "struct objc_super up = { o, object_getClass(o) }; return objc_msgSendSuper(&up, s);"),
                     ("method_invoke", "return method_invoke(o, class_getInstanceMethod(object_getClass(o), s));")]
        func source(_ prefix: String, _ value: Int, _ line: String) -> String {
            prefix + include + "_Static_assert(OBJC_OLD_DISPATCH_PROTOTYPES == \(value), \"the value\");\nid f(id o, SEL s, IMP i) {\n    \(line)\n}\n"
        }
        for counted in [false, true] {
            let mode = counted ? "counted" : "manual"
            let cast = try frameworks.checkObjectiveC(source("", 0, "(void)i; return ((id (*)(id, SEL))objc_msgSend)(o, s);"), name: "dispatch-cast-\(mode)", counted: counted)
            XCTAssertEqual(cast.status, 0, cast.everything)
            XCTAssertEqual(cast.everything, "")
            for (name, line) in calls {
                for (chosen, prefix) in [("default", ""), ("zero", "#define OBJC_OLD_DISPATCH_PROTOTYPES 0\n")] {
                    let refused = try frameworks.checkObjectiveC(source(prefix, 0, "(void)i; " + line), name: "dispatch-\(chosen)-\(name)-\(mode)", counted: counted)
                    XCTAssertEqual(refused.status, 1, "\(chosen): \(line)\n\(refused.everything)")
                    XCTAssertTrue(refused.errors.contains("error: too many arguments to function call, expected 0, have "), "\(chosen): \(line)\n\(refused.errors)")
                    XCTAssertFalse(refused.errors.contains("static assertion failed"), "\(chosen): \(line)\n\(refused.errors)")
                }
                let older = try frameworks.checkObjectiveC(source("#define OBJC_OLD_DISPATCH_PROTOTYPES 1\n", 1, "(void)i; " + line), name: "dispatch-older-\(name)-\(mode)", counted: counted)
                XCTAssertEqual(older.status, 0, "\(line)\n\(older.everything)")
                XCTAssertEqual(older.everything, "", line)
            }
        }
        let wrong = try frameworks.checkObjectiveC(source("", 1, "(void)i; (void)s; return o;"), name: "dispatch-value", counted: false)
        XCTAssertEqual(wrong.status, 1, wrong.everything)
        XCTAssertTrue(wrong.errors.contains("static assertion failed"), wrong.errors)
    }

    /// The struct-return and floating-point-return forms are declared where iOS has them, on
    /// x86_64, and called cast to the method's type as the other functions that send a message are;
    /// aarch64 declares none of them.
    func testStructAndFloatingPointReturnFormsAreDeclaredOnX86_64Alone() throws {
        let frameworks = try frameworks()
        let source = """
            #include <objc/message.h>
            typedef struct { long a, b, c, d, e; } Big;
            Big f(id o, SEL s, Method m, struct objc_super *up) {
                long double x = ((long double (*)(id, SEL))objc_msgSend_fpret)(o, s);
                Big b = ((Big (*)(struct objc_super *, SEL))objc_msgSendSuper_stret)(up, s);
                b = ((Big (*)(id, Method))method_invoke_stret)(o, m);
                (void)x; (void)b;
                return ((Big (*)(id, SEL))objc_msgSend_stret)(o, s);
            }

            """
        let checked = try frameworks.checkObjectiveC(source, name: "return-forms", counted: false)
        #if arch(x86_64)
        XCTAssertEqual(checked.status, 0, checked.everything)
        XCTAssertEqual(checked.everything, "")
        #else
        XCTAssertEqual(checked.status, 1, checked.everything)
        for name in ["objc_msgSend_fpret", "objc_msgSendSuper_stret", "method_invoke_stret", "objc_msgSend_stret"] {
            XCTAssertTrue(checked.errors.contains("'\(name)'"), "\(name)\n\(checked.errors)")
        }
        #endif
    }

    /// nil and Nil are defined unless the client has defined them: an earlier definition stands,
    /// without a word from the compiler, and one made after the header is a redefinition.
    func testNilAndNilLeaveAnEarlierDefinitionOfTheClientAlone() throws {
        let frameworks = try frameworks()
        let include = "#include <objc/objc.h>\n"
        for counted in [false, true] {
            let mode = counted ? "counted" : "manual"
            for (name, other) in [("nil", "Nil"), ("Nil", "nil")] {
                let kept = try frameworks.checkObjectiveC("#define \(name) 7\n" + include + "_Static_assert(\(name) == 7, \"the client's\");\n"
                    + "id f(void) { return \(other); }\nClass g(void) { return \(other); }\n", name: "client-\(name)-\(mode)", counted: counted)
                XCTAssertEqual(kept.status, 0, "\(name): \(kept.everything)")
                XCTAssertEqual(kept.everything, "", name)
                let after = try frameworks.checkObjectiveC(include + "#define \(name) 7\n", name: "redefined-\(name)-\(mode)", counted: counted)
                XCTAssertEqual(after.status, 1, "\(name): \(after.everything)")
                XCTAssertTrue(after.errors.contains("error: '\(name)' macro redefined"), "\(name): \(after.errors)")
            }
            let own = try frameworks.checkObjectiveC(include + "id f(void) { return nil; }\nClass g(void) { return Nil; }\n",
                                                     name: "own-nil-\(mode)", counted: counted)
            XCTAssertEqual(own.status, 0, own.everything)
            XCTAssertEqual(own.everything, "")
        }
    }

    /// Objective-C++ has nil and Nil as its null pointer constant in a standard with nullptr
    /// and in one without, and the client's earlier definition stands there too.
    func testNilAndNilInObjectiveCPlusPlus() throws {
        let frameworks = try frameworks()
        let include = "#include <objc/objc.h>\n"
        let uses = "id f() { return nil; }\nClass g() { return Nil; }\nbool h(id o, Class c) { return o == nil || c == Nil || !YES || NO; }\n"
        for standard in ["gnu++98", "gnu++11", "gnu++17"] {
            for counted in [false, true] {
                let mode = standard + (counted ? "-counted" : "-manual")
                let own = try frameworks.checkObjectiveC(include + uses, name: "cxx-nil-\(mode)", counted: counted, standard: standard)
                XCTAssertEqual(own.status, 0, "\(mode): \(own.everything)")
                XCTAssertEqual(own.everything, "", mode)
                let kept = try frameworks.checkObjectiveC("#define nil 7\n#define Nil 8\n" + include + "int a[nil == 7 && Nil == 8 ? 1 : -1];\n",
                                                          name: "cxx-client-\(mode)", counted: counted, standard: standard)
                XCTAssertEqual(kept.status, 0, "\(mode): \(kept.everything)")
                XCTAssertEqual(kept.everything, "", mode)
            }
        }
        let literal = try frameworks.checkObjectiveC(include + "static_assert(__is_same(__typeof__(nil), decltype(nullptr)) && __is_same(__typeof__(Nil), decltype(nullptr)), \"nullptr\");\n",
                                                     name: "cxx-nullptr", counted: false, standard: "gnu++11")
        XCTAssertEqual(literal.status, 0, literal.everything)
        XCTAssertEqual(literal.everything, "")
    }

    /// OBJC_EXTERN and OBJC_EXPORT begin a declaration, as `extern` does (in Objective-C an
    /// initializer behind them is refused), and in Objective-C++ the declared name has the
    /// language linkage of C.
    func testExternAndExportDeclareWithTheLinkageOfC() throws {
        let frameworks = try frameworks()
        let include = "#include <objc/objc-api.h>\n"
        for macro in ["OBJC_EXTERN", "OBJC_EXPORT"] {
            for standard in [nil, "gnu++98", "gnu++17"] {
                let mode = macro + "-" + (standard ?? "objc")
                let twice = try frameworks.checkObjectiveC(include + "\(macro) int v;\n\(macro) int v;\n\(macro) int f(void);\nint g(void) { return v + f(); }\n",
                                                           name: "extern-twice-\(mode)", counted: false, standard: standard)
                XCTAssertEqual(twice.status, 0, "\(mode): \(twice.everything)")
                XCTAssertEqual(twice.everything, "", mode)
            }
            let defined = try frameworks.checkObjectiveC(include + "\(macro) int v = 1;\n", name: "extern-defined-\(macro)", counted: false)
            XCTAssertEqual(defined.status, 1, "\(macro): \(defined.everything)")
            XCTAssertTrue(defined.errors.contains("error: 'extern' variable has an initializer"), "\(macro): \(defined.errors)")
            for standard in ["gnu++98", "gnu++17"] {
                let mode = macro + "-" + standard
                let same = try frameworks.checkObjectiveC(include + "\(macro) int f(void);\nextern \"C\" int f(void);\n\(macro) int v;\nextern \"C\" int v;\n",
                                                          name: "extern-c-\(mode)", counted: false, standard: standard)
                XCTAssertEqual(same.status, 0, "\(mode): \(same.everything)")
                XCTAssertEqual(same.everything, "", mode)
                for (kind, text) in [("function", "\(macro) int f(void);\nextern \"C++\" int f(void);\n"), ("variable", "\(macro) int v;\nextern \"C++\" int v;\n")] {
                    let other = try frameworks.checkObjectiveC(include + text, name: "extern-cxx-\(kind)-\(mode)", counted: false, standard: standard)
                    XCTAssertEqual(other.status, 1, "\(mode) \(kind): \(other.everything)")
                    XCTAssertTrue(other.errors.contains("has a different language linkage"), "\(mode) \(kind): \(other.errors)")
                }
            }
        }
        // The comparison above tells the linkages apart: without the macro the same lines are refused in C++.
        let plain = try frameworks.checkObjectiveC("extern int f(void);\nextern \"C\" int f(void);\n", name: "extern-plain", counted: false, standard: "gnu++17")
        XCTAssertEqual(plain.status, 1, plain.everything)
        XCTAssertTrue(plain.errors.contains("has a different language linkage"), plain.errors)
    }

    /// `typedef OBJC_ENUM(type, name) { ... };` and the same with OBJC_OPTIONS declare, in
    /// Objective-C and Objective-C++, a type `name` of the integer type given. An enumeration
    /// takes a value that is none of its constants, and options take their combinations, without
    /// a word of the warning that an enumeration declared without the macros gets; in C++ the
    /// combination of two options is of the option type.
    func testEnumerationAndOptionMacrosDeclareWhatTheyAreUsedFor() throws {
        let frameworks = try frameworks()
        let strict = "#include <objc/objc-api.h>\n#pragma clang diagnostic error \"-Wassign-enum\"\n"
        let declared = "typedef OBJC_ENUM(short, Shade) { ShadeDark = -1, ShadeLight = 4 };\ntypedef OBJC_OPTIONS(unsigned char, Sides) { SidesLeft = 1, SidesRight = 2 };\n"
        let sized = "char a[sizeof(Shade) == sizeof(short) && (Shade)-1 < 0 && sizeof(Sides) == 1 && (Sides)-1 > 0 ? 1 : -1];\n"
        let used = "Shade shade(void) { Shade other = 9; return other; }\nSides sides(void) { Sides both = 3; return both; }\nSides joined(void) { Sides both = SidesLeft | SidesRight; return both; }\n"
        for standard in [nil, "gnu++11", "gnu++17"] {
            let mode = standard ?? "objc"
            let own = try frameworks.checkObjectiveC(strict + declared + sized + (standard == nil ? used : "Sides joined(void) { Sides both = SidesLeft | SidesRight; return both; }\nShade shade(void) { return ShadeLight; }\n"),
                                                     name: "enum-macros-\(mode)", counted: false, standard: standard)
            XCTAssertEqual(own.status, 0, "\(mode): \(own.everything)")
            XCTAssertEqual(own.everything, "", mode)
            // The name is taken: a second type of that name is refused.
            for name in ["Shade", "Sides"] {
                let again = try frameworks.checkObjectiveC(strict + declared + "typedef struct { int x; } \(name);\n", name: "enum-macros-again-\(name)-\(mode)", counted: false, standard: standard)
                XCTAssertEqual(again.status, 1, "\(mode) \(name): \(again.everything)")
                XCTAssertTrue(again.errors.contains("error: "), "\(mode) \(name): \(again.errors)")
            }
        }
        // In Objective-C the name is the enumeration of that name; in C++ an option type is the integer type.
        let tagged = try frameworks.checkObjectiveC(strict + declared + "_Static_assert(__builtin_types_compatible_p(Shade, enum Shade) && __builtin_types_compatible_p(Sides, enum Sides), \"the enumerations\");\n",
                                                    name: "enum-macros-tagged", counted: false)
        XCTAssertEqual(tagged.status, 0, tagged.everything)
        let integer = try frameworks.checkObjectiveC(strict + declared + "static_assert(__is_same(Sides, unsigned char) && __is_enum(Shade) && __is_same(__underlying_type(Shade), short), \"the types\");\n",
                                                     name: "enum-macros-integer", counted: false, standard: "gnu++17")
        XCTAssertEqual(integer.status, 0, integer.everything)
        // In C the name is the integer type and the constants are of it. In C++ from C++11 on an
        // enumeration is the enumeration of that name, as in Objective-C++, and an option type is
        // the integer type: the same declarations and uses are taken without a word.
        for standard in [nil, "gnu++11", "gnu++17"] {
            let mode = standard ?? "c"
            let types = standard == nil
                ? "_Static_assert(__builtin_types_compatible_p(Shade, short) && __builtin_types_compatible_p(Sides, unsigned char) && __builtin_types_compatible_p(__typeof__(ShadeDark), short), \"the types\");\n"
                : "static_assert(__is_enum(Shade) && __is_same(__underlying_type(Shade), short) && __is_same(__typeof__(ShadeDark), Shade) && __is_same(Shade, enum Shade) && __is_same(Sides, unsigned char), \"the types\");\n"
            let uses = standard == nil ? used : "Sides joined(void) { Sides both = SidesLeft | SidesRight; return both; }\nSides sides(void) { Sides both = 3; return both; }\nShade shade(void) { return ShadeLight; }\n"
            let plain = try frameworks.checkPlain(strict + declared + sized + uses + types, name: "enum-macros-plain-\(mode)", standard: standard)
            XCTAssertEqual(plain.status, 0, "\(mode): \(plain.everything)")
            XCTAssertEqual(plain.everything, "", mode)
            let objective = try frameworks.checkPlain("#include <objc/objc-api.h>\n#ifdef __OBJC__\n#error Objective-C\n#endif\n", name: "enum-macros-language-\(mode)", standard: standard)
            XCTAssertEqual(objective.status, 0, "\(mode): \(objective.everything)")
            if standard != nil {
                // The name is taken in C++ as well, and an integer is not an enumeration of it.
                for (kind, line, said) in [("again", "typedef struct { int x; } Shade;\n", "error: typedef redefinition with different types"),
                                           ("integer", "Shade shade(void) { Shade other = 9; return other; }\n", "error: cannot initialize a variable of type 'Shade' with an rvalue of type 'int'")] {
                    let refused = try frameworks.checkPlain(strict + declared + line, name: "enum-macros-plain-\(kind)-\(mode)", standard: standard)
                    XCTAssertEqual(refused.status, 1, "\(mode) \(kind): \(refused.everything)")
                    XCTAssertTrue(refused.errors.contains(said), "\(mode) \(kind): \(refused.errors)")
                }
            }
        }
        // One header declares one C++ type: a function that takes an enumeration or an option
        // type has the same name for the linker in C++ and in Objective-C++, in every standard.
        let taking = "#include <objc/objc-api.h>\n" + declared + "void paint(Shade shade, Sides sides);\nvoid caller(void) { paint(ShadeDark, SidesLeft); }\n"
        for (standard, symbol) in [("gnu++98", "_Z5paintsh"), ("gnu++11", "_Z5paint5Shadeh"), ("gnu++17", "_Z5paint5Shadeh")] {
            for objective in [false, true] {
                let mode = standard + (objective ? "-objc" : "-plain")
                let emitted = try frameworks.assembly(taking, name: "enum-macros-symbol-\(mode)", objective: objective, standard: standard)
                XCTAssertEqual(emitted.status, 0, "\(mode): \(emitted.everything)")
                XCTAssertEqual(emitted.errors, "", mode)
                let called = Set(emitted.output.split(whereSeparator: { !($0.isLetter || $0.isNumber || $0 == "_") }).filter { $0.hasPrefix("_Z5paint") }.map(String.init))
                XCTAssertEqual(called, [symbol], mode)
            }
        }
        // What the macros stand for in Objective-C is what the compiler refuses outside it.
        for standard in [nil, "gnu++17"] {
            let refused = try frameworks.checkPlain("typedef enum Shade : short Shade;\nenum Shade : short { ShadeDark = -1 };\n", name: "enum-forward-\(standard ?? "c")", standard: standard)
            XCTAssertEqual(refused.status, 1, refused.everything)
            XCTAssertTrue(refused.errors.contains("is only permitted as a standalone declaration"), refused.errors)
        }
        let accepted = try frameworks.checkObjectiveC("typedef enum Shade : short Shade;\nenum Shade : short { ShadeDark = -1 };\n", name: "enum-forward-objc", counted: false)
        XCTAssertEqual(accepted.status, 0, accepted.everything)
        // The same uses of an enumeration declared without the macros are what the warning is for.
        for (name, line) in [("value", "enum Plain { PlainDark = -1, PlainLight = 4 };\nenum Plain plain(void) { enum Plain other = 9; return other; }\n"),
                             ("combination", "enum Plain { PlainLeft = 1, PlainRight = 2 };\nenum Plain plain(void) { enum Plain both = 3; return both; }\n")] {
            let refused = try frameworks.checkObjectiveC(strict + line, name: "enum-plain-\(name)", counted: false)
            XCTAssertEqual(refused.status, 1, "\(name): \(refused.everything)")
            XCTAssertTrue(refused.errors.contains("integer constant not in range of enumerated type"), "\(name): \(refused.errors)")
        }
        // Options are closed over their combinations and no further.
        let beyond = try frameworks.checkObjectiveC(strict + declared + "Sides sides(void) { Sides other = 8; return other; }\n", name: "enum-options-beyond", counted: false)
        XCTAssertEqual(beyond.status, 1, beyond.everything)
        XCTAssertTrue(beyond.errors.contains("integer constant not in range of enumerated type"), beyond.errors)
    }

    /// objc_AssociationPolicy is, in Objective-C and Objective-C++, the enumeration its page
    /// declares: `enum objc_AssociationPolicy : uintptr_t`, named without `enum` as the page of
    /// objc_setAssociatedObject names it, and one that takes a value that is none of its cases.
    func testTheAssociationPolicyIsTheEnumerationItsPageDeclares() throws {
        let frameworks = try frameworks()
        let include = "#include <objc/runtime.h>\n#pragma clang diagnostic error \"-Wassign-enum\"\n"
        let uses = "void f(id o, const void *k) { enum objc_AssociationPolicy tagged = OBJC_ASSOCIATION_COPY; objc_AssociationPolicy named = tagged; objc_setAssociatedObject(o, k, o, named); }\n"
            + "objc_AssociationPolicy g(void) { objc_AssociationPolicy other = 2; return other; }\n"
        let objc = try frameworks.checkObjectiveC(include + uses + "_Static_assert(__builtin_types_compatible_p(objc_AssociationPolicy, enum objc_AssociationPolicy)"
            + " && __builtin_types_compatible_p(__typeof__(+(objc_AssociationPolicy)0), uintptr_t), \"the page's declaration\");\n", name: "policy-objc", counted: true)
        XCTAssertEqual(objc.status, 0, objc.everything)
        XCTAssertEqual(objc.everything, "")
        for standard in ["gnu++11", "gnu++17"] {
            let cxx = try frameworks.checkObjectiveC("#include <objc/runtime.h>\nvoid f(id o, const void *k) { enum objc_AssociationPolicy tagged = OBJC_ASSOCIATION_COPY; objc_AssociationPolicy named = tagged; objc_setAssociatedObject(o, k, o, named); }\n"
                + "static_assert(__is_enum(objc_AssociationPolicy) && __is_same(__underlying_type(objc_AssociationPolicy), uintptr_t) && __is_same(objc_AssociationPolicy, enum objc_AssociationPolicy), \"the page's declaration\");\n"
                + "static_assert(OBJC_ASSOCIATION_ASSIGN == 0 && OBJC_ASSOCIATION_RETAIN_NONATOMIC == 1 && OBJC_ASSOCIATION_COPY_NONATOMIC == 3 && OBJC_ASSOCIATION_RETAIN == 01401 && OBJC_ASSOCIATION_COPY == 01403, \"the values\");\n",
                name: "policy-\(standard)", counted: true, standard: standard)
            XCTAssertEqual(cxx.status, 0, "\(standard): \(cxx.everything)")
            XCTAssertEqual(cxx.everything, "", standard)
        }
        let wrong = try frameworks.checkObjectiveC(include + "_Static_assert(__builtin_types_compatible_p(__typeof__(+(objc_AssociationPolicy)0), unsigned int), \"another type\");\n", name: "policy-wrong", counted: false)
        XCTAssertEqual(wrong.status, 1, wrong.everything)
        XCTAssertTrue(wrong.errors.contains("static assertion failed"), wrong.errors)
    }

    /// The fields of objc_super have the Swift types their pages state, and the structure the
    /// initializer its page states: the receiver is unmanaged and neither field is optional.
    func testTheFieldsOfObjcSuperHaveTheDocumentedSwiftTypes() throws {
        let frameworks = try frameworks()
        let preamble = "import ObjectiveC\nfunc same<T>(_ declared: T.Type, _ documented: T.Type) {}\n"
        let right = try frameworks.typeCheck(preamble + "same(type(of: \\objc_super.receiver), WritableKeyPath<objc_super, Unmanaged<AnyObject>>.self)\n"
            + "same(type(of: \\objc_super.super_class), WritableKeyPath<objc_super, AnyClass>.self)\n"
            + "same(type(of: objc_super.init(receiver:super_class:)), ((Unmanaged<AnyObject>, AnyClass) -> objc_super).self)\n", name: "super-fields")
        XCTAssertEqual(right.status, 0, right.everything)
        XCTAssertEqual(right.everything, "")
        for (name, wrong) in [("optional-receiver", "same(type(of: \\objc_super.receiver), WritableKeyPath<objc_super, Unmanaged<AnyObject>?>.self)"),
                              ("owned-receiver", "same(type(of: \\objc_super.receiver), WritableKeyPath<objc_super, AnyObject>.self)"),
                              ("optional-class", "same(type(of: \\objc_super.super_class), WritableKeyPath<objc_super, AnyClass?>.self)"),
                              ("order", "same(type(of: objc_super.init(super_class:receiver:)), ((AnyClass, Unmanaged<AnyObject>) -> objc_super).self)")] {
            let ended = try frameworks.typeCheck(preamble + wrong + "\n", name: "super-" + name)
            XCTAssertEqual(ended.status, 1, "\(wrong)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error: "), "\(wrong)\n\(ended.errors)")
        }
    }

    /// A client of ObjectiveC alone has the forward handler and the unimplemented members of the
    /// root class, in Objective-C and through the two printing conformances of Swift: they are
    /// the module's own, not Foundation's.
    func testWithoutFoundationTheRootClassForwardsAndItsUnimplementedMembersTrap() throws {
        let program = try frameworks().program("Alone", in: runtimePrograms)
        let image = try Data(contentsOf: program)
        XCTAssertNotNil(image.range(of: Data("libswiftObjectiveC.so".utf8)))
        XCTAssertNil(image.range(of: Data("libFoundation.so".utf8)), "the program must not load Foundation")
        try expectChecks(3, of: program)
        for (argument, api) in [("description", "NSObject.description"), ("class-description", "NSObject.description()"),
                                ("debugDescription", "NSObject.debugDescription"), ("class-debugDescription", "NSObject.debugDescription()"),
                                ("methodSignature", "NSObject.methodSignatureForSelector:"), ("instanceMethodSignature", "NSObject.instanceMethodSignatureForSelector:"),
                                ("swift-print", "NSObject.description"), ("swift-interpolation", "NSObject.description"),
                                ("swift-describing", "NSObject.description"), ("swift-reflecting", "NSObject.debugDescription"),
                                ("swift-description", "NSObject.description"), ("swift-debugDescription", "NSObject.debugDescription"),
                                ("swift-existential", "NSObject.description")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"])
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    /// The root class has the two printing conformances the documentation lists for it.
    func testTheRootClassIsCustomStringConvertibleAndCustomDebugStringConvertible() throws {
        let frameworks = try frameworks()
        let conforms = try frameworks.typeCheck("import ObjectiveC\nfinal class Sub: NSObject {}\nlet a: any CustomStringConvertible = NSObject()\n"
            + "let b: any CustomDebugStringConvertible = Sub()\nfunc both<T: CustomStringConvertible & CustomDebugStringConvertible>(_: T.Type) {}\n"
            + "both(NSObject.self)\nboth(Sub.self)\n_ = (a, b)\n", name: "printing-conformances")
        XCTAssertEqual(conforms.status, 0, conforms.everything)
        XCTAssertEqual(conforms.everything, "")
    }

    /// What the documentation gives no Swift declaration is not callable from Swift.
    func testWhatHasNoSwiftDeclarationIsUnavailableInSwift() throws {
        let frameworks = try frameworks()
        let available = try frameworks.typeCheck("import ObjectiveC\n_ = NSObject()\n_ = objc_lookUpClass(\"NSObject\")\n", name: "available")
        XCTAssertEqual(available.status, 0, available.everything)
        var unavailable = [("msgSend", "_ = objc_msgSend"), ("msgSendSuper", "_ = objc_msgSendSuper"), ("method_invoke", "_ = method_invoke"),
                           ("future-class", "_ = objc_getFutureClass(\"X\")"), ("object_copy", "_ = object_copy(NSObject(), 0)"),
                           ("object_dispose", "_ = object_dispose(NSObject())"), ("constructInstance", "_ = objc_constructInstance(NSObject.self, nil)"),
                           ("alloc", "_ = NSObject.alloc()"), ("new", "_ = NSObject.new()"), ("retain", "_ = NSObject().retain()"),
                           ("release", "NSObject().release()"), ("autorelease", "_ = NSObject().autorelease()"), ("retainCount", "_ = NSObject().retainCount()"),
                           ("class", "_ = NSObject().class()"), ("enumerateClasses", "objc_enumerateClasses(nil, nil, nil, nil) { _, _ in }")]
        #if arch(x86_64)
        // The struct-return and floating-point-return forms, which x86_64 alone has.
        unavailable += [("msgSend_stret", "_ = objc_msgSend_stret"), ("msgSendSuper_stret", "_ = objc_msgSendSuper_stret"),
                        ("msgSend_fpret", "_ = objc_msgSend_fpret"), ("method_invoke_stret", "_ = method_invoke_stret")]
        #endif
        for (name, line) in unavailable {
            let ended = try frameworks.typeCheck("import ObjectiveC\n" + line + "\n", name: "unavailable-" + name)
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("unavailable") || ended.errors.contains("has no member"), "\(line)\n\(ended.errors)")
        }
    }

    /// What the runtime does only without automatic reference counting is refused with it.
    func testManualReferenceCountingIsRefusedUnderAutomaticCounting() throws {
        let frameworks = try frameworks()
        let preamble = "#import <objc/NSObject.h>\n#import <objc/runtime.h>\nvoid f(NSObject *o) {\n"
        let manual = try frameworks.checkObjectiveC(preamble + "[[o retain] release]; (void)[o retainCount]; (void)[[o retain] autorelease]; object_dispose(object_copy(o, 0));\n}\n", name: "manual-accepted", counted: false)
        XCTAssertEqual(manual.status, 0, manual.everything)
        for (name, line) in [("retain", "[o retain];"), ("release", "[o release];"), ("autorelease", "[o autorelease];"), ("retainCount", "(void)[o retainCount];"),
                             ("object_copy", "(void)object_copy(o, 0);"), ("object_dispose", "object_dispose(o);")] {
            let ended = try frameworks.checkObjectiveC(preamble + line + "\n}\n", name: "counted-" + name, counted: true)
            XCTAssertEqual(ended.status, 1, "\(line)\n\(ended.everything)")
            XCTAssertTrue(ended.errors.contains("error:"), "\(line)\n\(ended.errors)")
        }
    }
}

// MARK: - Foundation: the root class

final class FoundationRootTests: FrameworkTestCase {
    func testBlockClassesBeforeAndAfterCopy() throws {
        try expectChecks(32, of: try frameworks().program("BlockLiterals", in: rootPrograms))
    }

    /// Foundation supplies descriptions of both classes and instances. ObjectiveCModuleTests
    /// checks that all four methods trap without Foundation.
    func testCopyingForwardingAndPrinting() throws {
        try expectChecks(51, of: try frameworks().program("Root", in: rootPrograms))
    }

    func testKeyValueCodingMutationFallbacksDecimalSumsAndScalarConversions() throws {
        try expectChecks(19, of: try frameworks().program("KeyValueCoding", in: rootPrograms))
    }

    func testKeyValueCodingStringEndsWithUnrecognizedConversionSelector() throws {
        let program = try frameworks().program("KeyValueCoding", in: rootPrograms)
        for (argument, selector) in [("uintString", "unsignedLongLongValue"), ("rangeString", "rangeValue")] {
            let ended = try execute([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "")
            XCTAssertTrue(ended.errors.contains(" \(selector)]: unrecognized selector"), ended.errors)
            XCTAssertFalse(ended.errors.contains("nashi: unimplemented API reached:"), ended.errors)
        }
    }

    func testKeyValueCodingExceptionPathsNameTheirMembers() throws {
        let program = try frameworks().program("KeyValueCoding", in: rootPrograms)
        for (argument, api) in [("read", "NSObject.value(forUndefinedKey:)"),
                                ("proxyCount", "NSObject.value(forUndefinedKey:)"),
                                ("proxyAdd", "NSObject.value(forUndefinedKey:)"),
                                ("proxyInsert", "NSObject.value(forUndefinedKey:)"),
                                ("setProxyCount", "NSObject.value(forUndefinedKey:)"),
                                ("orderedProxyCount", "NSObject.value(forUndefinedKey:)"),
                                ("setProxyAdd", "NSObject.value(forUndefinedKey:)"),
                                ("orderedProxyAdd", "NSObject.value(forUndefinedKey:)"),
                                ("setProxyAddThenCount", "NSObject.value(forUndefinedKey:)"),
                                ("orderedProxyAddThenCount", "NSObject.value(forUndefinedKey:)"),
                                ("write", "NSObject.setValue(_:forUndefinedKey:)"),
                                ("nil", "NSObject.setNilValueForKey(_:)"),
                                ("union", "NSObject.value(forKeyPath:)"),
                                ("orderedSets", "NSObject.value(forKeyPath:)"),
                                ("setObjects", "NSObject.value(forKeyPath:)"),
                                ("orderedObjects", "NSObject.value(forKeyPath:)"),
                                ("sumNaN", "NSObject.value(forKeyPath:)"),
                                ("sumPositiveInfinity", "NSObject.value(forKeyPath:)"),
                                ("sumNegativeInfinity", "NSObject.value(forKeyPath:)"),
                                ("sumOverflow", "NSObject.value(forKeyPath:)"),
                                ("averageOverflow", "NSObject.value(forKeyPath:)"),
                                ("averageUnderflow", "NSObject.value(forKeyPath:)"),
                                ("missingPath", "NSObject.value(forKeyPath:)"),
                                ("unknown", "NSObject.value(forKeyPath:)")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
    }

    func testMembersThatNeedMoreOfFoundationAreUnimplemented() throws {
        let program = try frameworks().program("Root", in: rootPrograms)
        for (argument, api) in [("methodSignature", "NSObject.methodSignatureForSelector:"), ("instanceMethodSignature", "NSObject.instanceMethodSignatureForSelector:"),
                                ("forwardInvocation", "NSObject.forwardInvocation:")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
    }

    /// A message nobody answers ends the process as an unrecognized selector, named with its class,
    /// and not as an unimplemented member.
    func testAnUnrecognizedSelectorEndsTheProcessByItsName() throws {
        let program = try frameworks().program("Root", in: rootPrograms)
        for (argument, named) in [("unrecognized", "-[NSObject sum:::::::::]: unrecognized selector"), ("unrecognized-class", "+[NSObject sum:::::::::]: unrecognized selector"),
                                  ("no-target", "-[FRProxy sum:::::::::]: unrecognized selector"),
                                  // The root class of Swift has a doesNotRecognizeSelector: of its own, with its own words.
                                  ("unrecognized-swift", "Unrecognized selector -[Root.Native sum:::::::::]")] {
            let ended = try execute([program.path, argument])
            XCTAssertTrue(ended.signalled, "\(argument): status \(ended.status)")
            XCTAssertEqual(ended.output, "", argument)
            XCTAssertTrue(ended.errors.contains(named), "\(argument): \(ended.errors)")
            XCTAssertFalse(ended.errors.contains("unimplemented"), "\(argument): \(ended.errors)")
        }
    }

    /// The argument that reaches nothing comes back: the checks above see a member that returns.
    func testAProgramThatReachesNothingReturns() throws {
        let ended = try execute([try frameworks().program("Root", in: rootPrograms).path, "nothing"])
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }
}

// MARK: - Foundation: memory management

final class FoundationMemoryTests: FrameworkTestCase {
    func testAutoreleasePoolObjects() throws {
        try expectChecks(21, of: try frameworks().program("Pools", in: memoryPrograms))
    }

    func testWhatAPoolCannotDoIsUnimplemented() throws {
        let program = try frameworks().program("Pools", in: memoryPrograms)
        for (argument, api) in [("retain", "NSAutoreleasePool.retain"), ("autorelease", "NSAutoreleasePool.autorelease"),
                                ("drain-outer", "NSAutoreleasePool.drain"), ("add-outer", "NSAutoreleasePool.addObject:")] {
            try expectUnimplemented(api, of: program, reaching: argument)
        }
        let ended = try execute([program.path, "nothing"])
        XCTAssertEqual(ended.output, "returned from nothing\n")
        XCTAssertEqual(ended.status, 0)
    }

    func testThePoolClassIsForManualReferenceCountingInObjectiveCAlone() throws {
        let frameworks = try frameworks()
        let source = "#import <Foundation/Foundation.h>\nvoid f(void) {\n    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];\n    [pool drain];\n}\n"
        let manual = try frameworks.checkObjectiveC(source, name: "pool-manual", counted: false)
        XCTAssertEqual(manual.status, 0, manual.everything)
        let counted = try frameworks.checkObjectiveC(source, name: "pool-counted", counted: true)
        XCTAssertEqual(counted.status, 1, counted.everything)
        XCTAssertTrue(counted.errors.contains("'NSAutoreleasePool' is unavailable"), counted.errors)
        let swift = try frameworks.typeCheck("import Foundation\n_ = NSAutoreleasePool()\n", name: "pool-swift")
        XCTAssertEqual(swift.status, 1, swift.everything)
        XCTAssertTrue(swift.errors.contains("'NSAutoreleasePool' is unavailable"), swift.errors)
    }
}

// MARK: - The acceptance tests of M2

final class RootClassAcceptanceTests: FrameworkTestCase {
    /// Acceptance tests 1 and 2 of toolchain/acceptance pass with the modules: an `@objc` method
    /// called through `#selector` and `perform`, and Swift and Objective-C calling each other.
    func testAcceptanceTestsOneAndTwoPass() throws {
        let frameworks = try frameworks()
        var command = [repository.appendingPathComponent("toolchain/acceptance/run").path,
                       "--toolchain", frameworks.built.appendingPathComponent("toolchain").path, "--target", frameworks.flags.triple]
        command += frameworks.flags.swiftc_flags.map { "--swiftc-flag=" + $0 }
        command += frameworks.flags.clang_flags.map { "--clang-flag=" + $0 }
        command += frameworks.flags.link_flags.map { "--link-flag=" + $0 }
        let ended = try executeAcceptance(command)
        let lines = ended.output.split(separator: "\n").map(String.init)
        XCTAssertEqual(lines.count, 5, ended.everything)
        XCTAssertEqual(lines.first { $0.hasPrefix("1 ") }, "1 selector-perform: pass", ended.errors)
        XCTAssertEqual(lines.first { $0.hasPrefix("2 ") }, "2 objc-interop: pass", ended.errors)
    }
}
