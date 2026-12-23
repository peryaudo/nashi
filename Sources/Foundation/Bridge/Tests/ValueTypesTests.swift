// SPDX-License-Identifier: Apache-2.0

// Tests of the value types of Foundation on the Nashi target (Sources/Foundation/ValueTypes,
// ADR-0041): Apple's swift-foundation, built from ThirdParty/ by
// Sources/ObjCRuntime/build-frameworks and exported again by the module Foundation, beside the
// classes of the Objective-C layer. They lie in this target because it is the one of Foundation
// that the package holds; they share its one build of the modules (FrameworkBuild.swift).
//
// The tests of that build itself give build-frameworks a small stand-in for the two source trees
// of the value types, with --third-party, for the parts of Foundation, with --foundation, and for
// the sources of CoreGraphics, ImageIO and CoreFoundation, with --modules, so that each of its
// runs takes seconds and no source above the value types asks the stand-in for a declaration;
// everything else of those runs is the real build, with Nashi's compilers and the ICU of the
// toolchain. The sources of Foundation and of those modules are built against the real modules:
// by the one build of the target, and, for Foundation, by a run that takes those modules as it
// made them (--value-types).

import Foundation
import XCTest

private let valueTypePrograms = repository.appendingPathComponent("Sources/Foundation/ValueTypes/Tests/Programs")
private let buildFrameworks = repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks").path

final class ValueTypesTests: XCTestCase {
    /// One file imports Foundation and uses the value types and the classes of the Objective-C
    /// layer together; an Objective-C source of the same program uses the headers.
    func testOneFileUsesValueTypesAndTheObjectiveCLayer() throws {
        try expectChecks(48, of: try FrameworkBuild.made().program("ValueTypes", in: valueTypePrograms))
    }

    /// `import Foundation` alone declares the value types, they are the types of
    /// swift-foundation's modules, and the C library comes with them.
    func testFoundationExportsTheValueTypesAndTheCLibrary() throws {
        let frameworks = try FrameworkBuild.made()
        let names = ["Data", "Date", "URL", "URLComponents", "URLQueryItem", "TimeZone", "Locale", "Calendar", "DateComponents", "DateInterval",
                     "JSONEncoder", "JSONDecoder", "PropertyListEncoder", "PropertyListDecoder", "UUID", "Decimal", "IndexPath",
                     "AttributedString", "ProcessInfo", "FileManager", "CocoaError", "ComparisonResult"]
        let exported = try frameworks.typeCheck("import Foundation\n" + names.map { "_ = \($0).self\n" }.joined()
            + "_ = (getpid(), NSString.self, NSArray.self, NSObject.self, Date.FormatStyle.self, IntegerFormatStyle<Int>.self)\n", name: "value-types-exported")
        XCTAssertEqual(exported.status, 0, exported.everything)
        XCTAssertEqual(exported.everything, "")
        let same = try frameworks.typeCheck("""
            import Foundation
            import FoundationEssentials
            import FoundationInternationalization
            func same<T>(_: T.Type, _: T.Type) {}
            same(Foundation.Data.self, FoundationEssentials.Data.self)
            same(Foundation.URL.self, FoundationEssentials.URL.self)
            same(Foundation.IntegerFormatStyle<Int>.self, FoundationInternationalization.IntegerFormatStyle<Int>.self)

            """, name: "value-types-same")
        XCTAssertEqual(same.status, 0, same.everything)
        // A source that does not import the module does not get them.
        for name in ["Data", "URL", "JSONEncoder"] {
            let without = try frameworks.typeCheck("import ObjectiveC\n_ = \(name).self\n", name: "value-types-without-\(name)")
            XCTAssertEqual(without.status, 1, without.everything)
            XCTAssertTrue(without.errors.contains("cannot find '\(name)' in scope"), without.errors)
        }
    }

    func testFoundationExportsCoreGraphics() throws {
        let frameworks = try FrameworkBuild.made()
        let exported = try frameworks.typeCheck("import Foundation\nlet _: CoreGraphics.CGFloat = CGFloat(1)\n", name: "core-graphics-exported")
        XCTAssertTrue(exported.silentSuccess, exported.everything)
    }

    func testGradientCoreArithmetic() throws {
        let source = repository.appendingPathComponent("Sources/CoreGraphics/GradientCore.swift")
        try expectChecks(74, of: try FrameworkBuild.made().program("GradientCore", in: valueTypePrograms, with: [source]))
    }

    func testPredicateMacroAndLocalizedExpressionEvaluateFirstAppExpressions() throws {
        try expectChecks(17, of: try FrameworkBuild.made().program("Predicate", in: valueTypePrograms))
    }

    func testGeometryValuesPassThroughObjectiveC() throws {
        try expectChecks(5, of: try FrameworkBuild.made().program("GeometryValues", in: valueTypePrograms))
    }

    func testCFDataIsTheFoundationObjectItWasMadeFrom() throws {
        try expectChecks(11, of: try FrameworkBuild.made().program("DataBridge", in: valueTypePrograms, linkOptions: ["-lCoreFoundation"]))
    }

    /// A pointer taken from a slice of a buffer is valid while its data object is, and the buffer
    /// is given back when both are gone.
    func testTheBytePointerOfAShortSliceDoesNotKeepItsBuffer() throws {
        try expectChecks(2, of: try FrameworkBuild.made().program("DataBytePointer", in: valueTypePrograms, linkOptions: ["-lCoreFoundation"]))
    }

    /// The modules are built with library evolution, so a client that deploys to an earlier iOS
    /// version than the one they were built for compiles against them, and the availability of
    /// a declaration that states its iOS version itself is checked as on iOS.
    func testAClientOfAnEarlierDeploymentVersionCompiles() throws {
        let frameworks = try FrameworkBuild.made()
        let pieces = frameworks.flags.triple.split(separator: "-").map(String.init)
        XCTAssertEqual(pieces.count, 4, frameworks.flags.triple)
        let earlier = [pieces[0], pieces[1], pieces[2] + "17.0", pieces[3]].joined(separator: "-")
        let source = """
            import Foundation
            let made: (Data, URL?, Date, NSString, Calendar, Locale) =
                (Data([1, 2]), URL(string: "a:b"), Date(timeIntervalSince1970: 0), "x" as NSString, Calendar(identifier: .gregorian), Locale(identifier: "en_US"))
            _ = (made, try JSONEncoder().encode([1]))

            """
        let ended = try frameworks.typeCheck(source, name: "value-types-earlier", triple: earlier)
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertEqual(ended.everything, "")
        let guarded = try frameworks.typeCheck("import Foundation\n_ = Date.now.formatted(.dateTime)\n", name: "value-types-guarded", triple: pieces[0] + "-" + pieces[1] + "-" + pieces[2] + "14.0-" + pieces[3])
        XCTAssertEqual(guarded.status, 1, guarded.everything)
        XCTAssertTrue(guarded.errors.contains("is only available in iOS 15"), guarded.errors)
    }

    /// A declaration of swift-foundation is introduced with the iOS version that introduces it
    /// on iOS, not with the one version upstream's build gives them all: below that version a
    /// client needs a guard, from it on none, at the default version (26.2) as at an earlier one.
    func testDeclarationsAreIntroducedWithTheirVersionsOfIOS() throws {
        let frameworks = try FrameworkBuild.made()
        let pieces = frameworks.flags.triple.split(separator: "-").map(String.init)
        XCTAssertEqual(pieces.count, 4, frameworks.flags.triple)
        func triple(_ version: String) -> String { [pieces[0], pieces[1], pieces[2] + version, pieces[3]].joined(separator: "-") }
        let uses: [(name: String, use: String, introduced: String, before: String?, from: String?)] = [
            ("occurrences", "_ = Calendar.RecurrenceRule.End.afterOccurrences(3).occurrences", "18.2", triple("18.1"), triple("18.2")),
            ("date", "_ = Calendar.RecurrenceRule.End.never.date", "18.2", triple("18.1"), triple("18.2")),
            ("preferred", "_ = Locale.preferredLocales", "26.0", triple("18.6"), nil),
            ("alphabet", "_ = Data.Base64EncodingOptions.base64URLAlphabet", "26.4", nil, triple("26.4")),
            ("random", "var generator = SystemRandomNumberGenerator()\n_ = UUID.random(using: &generator)", "26.4", nil, triple("26.4")),
            ("iana", "_ = String.Encoding.utf8.ianaName", "26.4", nil, triple("26.4")),
            ("progress", "_ = ProgressManager.self", "27.0", nil, triple("27.0")),
            ("subprogress", "_ = Subprogress.self", "27.0", triple("26.4"), triple("27.0")),
        ]
        for (name, use, introduced, before, from) in uses {
            // `before: nil` is the default version, 26.2; `from: nil` is the default version too.
            let refused = try frameworks.typeCheck("import Foundation\n\(use)\n", name: "value-types-before-\(name)", triple: before)
            XCTAssertEqual(refused.status, 1, "\(name): \(refused.everything)")
            XCTAssertTrue(refused.errors.contains("is only available in iOS \(introduced) or newer"), "\(name): \(refused.errors)")
            let accepted = try frameworks.typeCheck("import Foundation\n\(use)\n", name: "value-types-from-\(name)", triple: from)
            XCTAssertEqual(accepted.status, 0, "\(name): \(accepted.everything)")
            XCTAssertEqual(accepted.everything, "", name)
            let guarded = try frameworks.typeCheck("import Foundation\nif #available(iOS \(introduced), *) {\n\(use)\n}\n", name: "value-types-guarded-\(name)", triple: before)
            XCTAssertEqual(guarded.status, 0, "\(name): \(guarded.everything)")
            XCTAssertEqual(guarded.everything, "", name)
        }
    }

    /// The sources under ThirdParty/ are those of the commits the toolchain pins.
    func testTheSourcesAreAtThePinsOfTheToolchain() throws {
        struct Pins: Decodable {
            struct Repository: Decodable {
                var name: String
                var repository: String
                var tag: String
                var commit: String
            }
            var repositories: [Repository]
        }
        let pins = try JSONDecoder().decode(Pins.self, from: Data(contentsOf: repository.appendingPathComponent("toolchain/PINS.json")))
        for name in ["swift-foundation", "swift-collections", "swift-corelibs-foundation", "llvm-project"] {
            let pin = try XCTUnwrap(pins.repositories.first { $0.name == name }, name)
            let version = try String(contentsOf: repository.appendingPathComponent("ThirdParty/\(name)/VERSION"), encoding: .utf8)
            let lines = version.split(separator: "\n").map(String.init)
            XCTAssertEqual(lines.count, 4, version)
            XCTAssertEqual(lines.first { $0.hasPrefix("repository: ") }, "repository: " + String(pin.repository.dropLast(".git".count)), name)
            XCTAssertEqual(lines.first { $0.hasPrefix("tag: ") }, "tag: " + pin.tag, name)
            XCTAssertEqual(lines.first { $0.hasPrefix("commit: ") }, "commit: " + pin.commit, name)
        }
    }

    /// Every question a source of swift-foundation asks about Linux it asks about the target
    /// too (ThirdParty/swift-foundation/README.md, change 1): no `os(Linux)` stands alone.
    func testEveryLinuxConditionOfSwiftFoundationHoldsOnTheTarget() throws {
        let sources = repository.appendingPathComponent("ThirdParty/swift-foundation/Sources")
        let both = "(os(Linux) || (os(iOS) && canImport(Glibc)))"
        var asked = 0
        var files = 0
        let percentEncoding = repository.appendingPathComponent("Sources/Foundation/String/StringPercentEncoding.swift")
        XCTAssertTrue(FileManager.default.fileExists(atPath: percentEncoding.path))
        let walk = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        for case let file as URL in walk where file.pathExtension == "swift" {
            files += 1
            let text = try String(contentsOf: file, encoding: .utf8)
            let all = text.components(separatedBy: "os(Linux)").count - 1
            let widened = text.components(separatedBy: both).count - 1
            XCTAssertEqual(all, widened, file.path)
            asked += widened
        }
        // The inventory includes the three Swift files added for TimeZone and the Locale identifier list,
        // and the three vendored host macro sources.
        XCTAssertEqual(files, 311)
        XCTAssertEqual(asked, 15)
    }

    // MARK: - The build of the value types

    /// Every run builds what the sources say now: nothing of an earlier run is kept.
    func testEveryRunBuildsWhatTheSourcesSay() throws {
        let stand = try StandIn(name: "follows")
        try stand.build()
        XCTAssertEqual(try stand.answer(), "7 14 76\n")
        try (StandIn.imports + "public func essential() -> Int { Int(shim_three()) + 5 + collected() }\n").write(to: stand.essentials, atomically: true, encoding: .utf8)
        try stand.build()
        XCTAssertEqual(try stand.answer(), "9 18 76\n")
        // A header of the C module counts as a source does.
        try "static inline int shim_three(void) { return 4; }\n".write(to: stand.shimHeader, atomically: true, encoding: .utf8)
        try stand.build()
        XCTAssertEqual(try stand.answer(), "10 20 76\n")
    }

    /// A source of Foundation builds when it names a declaration of swift-foundation that no
    /// source of Foundation named before (`Data.Base64DecodingOptions.ignoreUnknownCharacters`,
    /// `Locale.current`, and `getCFUniCharBitmapDataArray` of the C module _FoundationCShims,
    /// when this test was written): the build of Sources/Foundation as it is with those sources
    /// added, against the modules of the value types as the build of the target made them, says
    /// nothing, and a client of it runs the sources.
    func testAFoundationSourceThatNamesAFurtherDeclarationBuilds() throws {
        let frameworks = try FrameworkBuild.made()
        let top = frameworks.directory.appendingPathComponent("further")
        let foundation = top.appendingPathComponent("foundation")
        try FileManager.default.createDirectory(at: top, withIntermediateDirectories: true)
        try FileManager.default.copyItem(at: repository.appendingPathComponent("Sources/Foundation"), to: foundation)
        let further = foundation.appendingPathComponent("Further/Further.swift")
        try FileManager.default.createDirectory(at: further.deletingLastPathComponent(), withIntermediateDirectories: true)
        try ("import FoundationEssentials\n"
             + "public func further() -> String { String(decoding: Data(base64Encoded: \"TmFz aGk=\", options: .ignoreUnknownCharacters) ?? Data(), as: UTF8.self) }\n")
            .write(to: further, atomically: true, encoding: .utf8)
        try ("internal import _FoundationCShims\nimport FoundationEssentials\n"
             + "public func shimmed() -> Bool { getCFUniCharBitmapDataArray().pointee._numPlanes > 0 }\n"
             + "public func current() -> Bool { !Locale.current.identifier.isEmpty }\n")
            .write(to: further.deletingLastPathComponent().appendingPathComponent("Shimmed.swift"), atomically: true, encoding: .utf8)
        let out = top.appendingPathComponent("out")
        let ended = try execute([buildFrameworks, "--out", out.path, "--foundation", foundation.path, "--value-types", frameworks.built.path,
                                 "--timeout", String(hungBuildSeconds)])
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertFalse(ended.signalled)
        XCTAssertEqual(ended.everything, "")
        XCTAssertEqual(try clientAnswer(of: out, printing: "further(), shimmed(), current()", in: top), "Nashi true true\n")
    }

    /// A directory named for --foundation, --modules or --value-types must be one, not a file or a link to
    /// one; that of --value-types must hold the value types an earlier run made; and --value-types
    /// builds none, so --third-party and --official-swiftc do not go with it. Nothing is built.
    func testTheDirectoriesOfFoundationAndOfTheValueTypesAreChecked() throws {
        let frameworks = try FrameworkBuild.made()
        let top = frameworks.directory.appendingPathComponent("directories")
        let out = top.appendingPathComponent("out")
        let file = top.appendingPathComponent("file")
        let linked = top.appendingPathComponent("linked")
        let unbuilt = top.appendingPathComponent("unbuilt")
        try FileManager.default.createDirectory(at: unbuilt, withIntermediateDirectories: true)
        try "".write(to: file, atomically: true, encoding: .utf8)
        try FileManager.default.createSymbolicLink(at: linked, withDestinationURL: frameworks.built)
        let foundation = repository.appendingPathComponent("Sources/Foundation").path
        let cases: [(arguments: [String], status: Int32, said: String)] = [
            (["--foundation", file.path], 1, "--foundation \(file.path) is not a directory"),
            (["--foundation", top.appendingPathComponent("absent").path], 1, "--foundation \(top.appendingPathComponent("absent").path) is not a directory"),
            (["--foundation", linked.path], 1, "--foundation \(linked.path) is not a directory"),
            (["--modules", file.path], 1, "--modules \(file.path) is not a directory"),
            (["--modules", top.appendingPathComponent("absent").path], 1, "--modules \(top.appendingPathComponent("absent").path) is not a directory"),
            (["--modules", linked.path], 1, "--modules \(linked.path) is not a directory"),
            (["--value-types", file.path], 1, "--value-types \(file.path) is not a directory"),
            (["--value-types", linked.path], 1, "--value-types \(linked.path) is not a directory"),
            (["--value-types", unbuilt.path], 1, "--value-types \(unbuilt.path) holds no build of the value types"),
            (["--value-types", frameworks.built.path, "--third-party", foundation], 2, "--value-types builds no value types"),
            (["--value-types", frameworks.built.path, "--official-swiftc", frameworks.flags.swiftc], 2, "--value-types builds no value types"),
        ]
        for (arguments, status, said) in cases {
            let ended = try execute([buildFrameworks, "--out", out.path] + arguments)
            XCTAssertEqual(ended.status, status, "\(arguments): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains(said), "\(arguments): \(ended.errors)")
            XCTAssertEqual(ended.output, "", "\(arguments)")
            XCTAssertFalse(FileManager.default.fileExists(atPath: out.path), "\(arguments)")
        }

        // --out may not be the directory of --value-types, lie below it, or hold it, since
        // emptying --out would remove the earlier build: it is refused and that build stays whole.
        let earlier = top.appendingPathComponent("earlier")
        let holding = top.appendingPathComponent("holding")
        let held = holding.appendingPathComponent("obj/earlier")
        try FileManager.default.createDirectory(at: held.deletingLastPathComponent(), withIntermediateDirectories: true)
        try "made by Sources/ObjCRuntime/build-frameworks\n".write(to: holding.appendingPathComponent(".nashi-frameworks"), atomically: true, encoding: .utf8)
        for directory in [earlier, held] {
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            for name in ["include", "lib"] {
                try FileManager.default.copyItem(at: frameworks.built.appendingPathComponent(name), to: directory.appendingPathComponent(name))
            }
        }
        let overlapping: [(out: URL, earlier: URL)] = [
            (earlier, earlier), (earlier.appendingPathComponent("lib"), earlier), (earlier.appendingPathComponent("include/inner"), earlier),
            (holding, held), (top.appendingPathComponent("linked-earlier"), earlier),
        ]
        try FileManager.default.createSymbolicLink(at: top.appendingPathComponent("linked-earlier"), withDestinationURL: earlier)
        for (out, earlier) in overlapping {
            let before = try files(below: earlier)
            XCTAssertFalse(before.isEmpty, earlier.path)
            let ended = try execute([buildFrameworks, "--out", out.path, "--foundation", foundation, "--value-types", earlier.path])
            XCTAssertEqual(ended.status, 1, "\(out.path): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains("--out \(out.path) and --value-types \(earlier.path) are one directory or one holds the other"),
                          "\(out.path): \(ended.errors)")
            XCTAssertEqual(ended.output, "", out.path)
            XCTAssertEqual(try files(below: earlier), before, out.path)
        }
        XCTAssertFalse(FileManager.default.fileExists(atPath: earlier.appendingPathComponent("include/inner").path))
        XCTAssertFalse(FileManager.default.fileExists(atPath: holding.appendingPathComponent("include").path))
    }

    /// What is no regular file among the sources, and a module without sources, fail the build
    /// with their names.
    func testSourcesThatAreNotFilesFailTheBuild() throws {
        let linked = try StandIn(name: "linked")
        try FileManager.default.createSymbolicLink(at: linked.essentials.deletingLastPathComponent().appendingPathComponent("Linked.swift"),
                                                   withDestinationURL: linked.essentials)
        var ended = try linked.run()
        XCTAssertEqual(ended.status, 1, ended.everything)
        XCTAssertTrue(ended.errors.contains("Linked.swift is neither a regular file nor a directory"), ended.errors)

        let empty = try StandIn(name: "empty")
        try FileManager.default.removeItem(at: empty.essentials)
        try FileManager.default.removeItem(at: empty.essentials.deletingLastPathComponent().deletingLastPathComponent().appendingPathComponent("Other.swift"))
        ended = try empty.run()
        XCTAssertEqual(ended.status, 1, ended.everything)
        XCTAssertTrue(ended.errors.contains("no *.swift file was found for the module FoundationEssentials"), ended.errors)

        let broken = try StandIn(name: "broken")
        try (StandIn.imports + "public func essential() -> Int { nothing }\n").write(to: broken.essentials, atomically: true, encoding: .utf8)
        ended = try broken.run()
        XCTAssertEqual(ended.status, 1, ended.everything)
        XCTAssertTrue(ended.errors.contains("cannot find 'nothing' in scope"), ended.errors)
        XCTAssertFalse(FileManager.default.fileExists(atPath: broken.out.appendingPathComponent("flags.json").path))
    }

    /// The code derived from other projects is compiled into the module its directory names: that
    /// of ThirdParty/icu into FoundationInternationalization, where Nashi's own sources and it use
    /// each other, and that of ThirdParty/ucd into Foundation, with its Objective-C sources, which
    /// reach the headers of Foundation's parts; of ThirdParty/swift-foundation, the sources below
    /// the directory Foundation, which reach those of Foundation's parts.
    func testDerivedCodeIsCompiledIntoTheModuleItsDirectoryNames() throws {
        let stand = try StandIn(name: "derived")
        try "func nashiSupport() -> Int { 40 }\npublic func derivedInternational() -> Int { derivedRule() }\n"
            .write(to: stand.foundation.appendingPathComponent("Calendar/Internationalization/Support.swift"), atomically: true, encoding: .utf8)
        try "func derivedRule() -> Int { nashiSupport() + 2 }\n".write(to: stand.derivedInternational, atomically: true, encoding: .utf8)
        try "let derivedTable: [UInt16] = [5, 6, 7]\n".write(to: stand.derivedFoundation, atomically: true, encoding: .utf8)
        try "func changeOffset() -> Int { Int(derivedTable[0]) }\n".write(to: stand.swiftFoundation, atomically: true, encoding: .utf8)
        try "public func derivedEntry() -> UInt16 { derivedTable[2] }\npublic func changeEntry() -> Int { changeOffset() + 4 }\n"
            .write(to: stand.foundation.appendingPathComponent("Root/Entry.swift"), atomically: true, encoding: .utf8)
        try "int stand_derived_one(void);\nint stand_derived_two(void);\n#define STAND_SHARED 30\n"
            .write(to: stand.foundation.appendingPathComponent("Root/Shared.h"), atomically: true, encoding: .utf8)
        try "#include <Foundation/Stand.h>\n#include \"Shared.h\"\nint stand_in_unused(void) { return stand_derived_one() + stand_derived_two(); }\n"
            .write(to: stand.foundation.appendingPathComponent("Root/Stand.m"), atomically: true, encoding: .utf8)
        // One name in two directories: neither object takes the place of the other.
        for (file, text) in [("Same.m", "int stand_derived_one(void) { return STAND_SHARED; }\n"), ("Inner/Same.m", "int stand_derived_two(void) { return 4; }\n")] {
            let source = stand.derivedFoundation.deletingLastPathComponent().appendingPathComponent(file)
            try FileManager.default.createDirectory(at: source.deletingLastPathComponent(), withIntermediateDirectories: true)
            try ("#include \"Root/Shared.h\"\n" + text).write(to: source, atomically: true, encoding: .utf8)
        }
        try "__attribute__((visibility(\"default\"))) int stand_in_unused(void);\n"
            .write(to: stand.foundation.appendingPathComponent("Root/include/Foundation/Stand.h"), atomically: true, encoding: .utf8)
        try stand.build()
        XCTAssertEqual(try clientAnswer(of: stand.out, printing: "derivedInternational(), derivedEntry(), changeEntry(), stand_in_unused()", in: stand.top), "42 7 9 34\n")
    }

    /// What lies below the sources of a directory of derived code and is compiled into nothing
    /// fails the build with its name, and so does a directory that is not there; nothing is built.
    func testDerivedCodeThatIsCompiledIntoNothingFailsTheBuild() throws {
        let stand = try StandIn(name: "derived-unused")
        let sources = stand.thirdParty.appendingPathComponent("ucd/Sources")
        func refused(_ said: String, line: UInt = #line) throws {
            let ended = try stand.run()
            XCTAssertEqual(ended.status, 1, ended.everything, line: line)
            XCTAssertTrue(ended.errors.contains(said), ended.errors, line: line)
            XCTAssertFalse(FileManager.default.fileExists(atPath: stand.out.path), line: line)
        }
        for name in ["CoreGraphics/Table.m", "CoreGraphics/Table.h", "Foundation/Table.c", "Foundation/Table.h",
                     "FoundationInternationalization/Table.m", "Elsewhere/Table.m", "Elsewhere/Table.swift",
                     "Table.swift", "Foundation.swift"] {
            let file = sources.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try "\n".write(to: file, atomically: true, encoding: .utf8)
            try refused("\(file.path) has an unsupported source extension for its module (CoreGraphics, Foundation, FoundationEssentials, FoundationInternationalization)")
            try FileManager.default.removeItem(at: file)
        }
        let header = stand.swiftFoundation.deletingLastPathComponent().appendingPathComponent("Table.h")
        try "\n".write(to: header, atomically: true, encoding: .utf8)
        try refused("\(header.path) has an unsupported source extension for its module (CoreGraphics, Foundation, FoundationEssentials, FoundationInternationalization)")
        try FileManager.default.removeItem(at: header)
        let linked = sources.appendingPathComponent("Foundation/Linked.swift")
        try FileManager.default.createSymbolicLink(at: linked, withDestinationURL: stand.derivedFoundation)
        try refused("Linked.swift is neither a regular file nor a directory")
        try FileManager.default.removeItem(at: linked)
        try FileManager.default.removeItem(at: sources)
        try refused("\(sources.path): No such file or directory")
    }

    /// ICU comes from the official toolchain of the pinned release: with a swiftc that is not
    /// its compiler there is no build and no directory (status 3).
    func testWithoutTheOfficialToolchainThereIsNoBuild() throws {
        let stand = try StandIn(name: "official")
        let nashi = try FrameworkBuild.made().flags.swiftc
        let script = stand.top.appendingPathComponent("swiftc")
        try "#!/bin/sh\necho 'Swift version 0.0 (swift-0.0-RELEASE)'\n".write(to: script, atomically: true, encoding: .utf8)
        try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: script.path)
        for (swiftc, said) in [(stand.top.appendingPathComponent("absent").path, "is not an executable file"),
                               (script.path, "is not the swiftc of swift-"),
                               (nashi, "the official toolchain holds no ICU there")] {
            let ended = try stand.run(["--official-swiftc", swiftc])
            XCTAssertEqual(ended.status, 3, "\(swiftc): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains(said), "\(swiftc): \(ended.errors)")
            XCTAssertEqual(ended.output, "")
            XCTAssertFalse(FileManager.default.fileExists(atPath: stand.out.path), swiftc)
        }
    }

}

/// The relative paths and sizes of the regular files below `directory`.
private func files(below directory: URL) throws -> [String: Int] {
    var found: [String: Int] = [:]
    guard let walk = FileManager.default.enumerator(at: directory, includingPropertiesForKeys: [.isRegularFileKey, .fileSizeKey]) else {
        throw CocoaError(.fileReadUnknown)
    }
    for case let url as URL in walk {
        let values = try url.resourceValues(forKeys: [.isRegularFileKey, .fileSizeKey])
        if values.isRegularFile == true {
            found[String(url.path.dropFirst(directory.path.count))] = values.fileSize
        }
    }
    return found
}

/// Compiles a client of the module Foundation that `out`, an output directory of build-frameworks,
/// holds, which prints `expression`, in `top`; runs it and answers what it printed.
private func clientAnswer(of out: URL, printing expression: String, in top: URL) throws -> String {
    let flags = try JSONDecoder().decode(FrameworkBuild.Flags.self, from: Data(contentsOf: out.appendingPathComponent("flags.json")))
    let source = top.appendingPathComponent("client.swift")
    try "import Foundation\nprint(\(expression))\n".write(to: source, atomically: true, encoding: .utf8)
    let program = top.appendingPathComponent("client")
    let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + [source.path] + flags.link_flags + ["-o", program.path])
    guard compiled.status == 0, compiled.everything.isEmpty else {
        throw TestFailure(description: "the client was not compiled:\n\(compiled.everything)")
    }
    let ran = try executeProgram([program.path])
    guard ran.status == 0, !ran.signalled, ran.errors.isEmpty else {
        throw TestFailure(description: "the client ended with status \(ran.status):\n\(ran.everything)")
    }
    return ran.output
}

/// A small stand-in for ThirdParty/, for Sources/Foundation and for the sources of CoreGraphics,
/// ImageIO and CoreFoundation: the directories and the module
/// names build-frameworks expects, with sources of a few lines that name nothing of each other but
/// what they declare themselves, and an output directory of its own.
private final class StandIn {
    static let imports = "import _FoundationCShims\nimport _FoundationCollections\n"
    let top: URL
    var thirdParty: URL { top.appendingPathComponent("third-party") }
    var foundation: URL { top.appendingPathComponent("foundation") }
    var modules: URL { top.appendingPathComponent("modules") }
    var out: URL { top.appendingPathComponent("out") }
    var essentials: URL { thirdParty.appendingPathComponent("swift-foundation/Sources/FoundationEssentials/Inner/Essential.swift") }
    var derivedInternational: URL { thirdParty.appendingPathComponent("icu/Sources/FoundationInternationalization/Rules.swift") }
    var derivedFoundation: URL { thirdParty.appendingPathComponent("ucd/Sources/Foundation/Table.swift") }
    var swiftFoundation: URL { thirdParty.appendingPathComponent("swift-foundation/Sources/Foundation/Change.swift") }
    var shimHeader: URL { thirdParty.appendingPathComponent("swift-foundation/Sources/_FoundationCShims/include/three.h") }

    init(name: String) throws {
        top = try FrameworkBuild.made().directory.appendingPathComponent("stand-in-\(name)")
        let sources = thirdParty.appendingPathComponent("swift-foundation/Sources")
        let files: [(URL, String)] = [
            (thirdParty.appendingPathComponent("swift-collections/Sources/One/Collected.swift"), "public func collected() -> Int { 1 }\n"),
            (sources.appendingPathComponent("_FoundationCShims/shim.c"), "#include \"three.h\"\nint shim_unused(void) { return shim_three(); }\n"),
            (shimHeader, "static inline int shim_three(void) { return 3; }\n"),
            (sources.appendingPathComponent("_FoundationCShims/include/module.modulemap"), "module _FoundationCShims {\n    header \"three.h\"\n    export *\n}\n"),
            (essentials, StandIn.imports + "public func essential() -> Int { Int(shim_three()) + 3 + collected() }\n"),
            (sources.appendingPathComponent("FoundationEssentials/Other.swift"), "public func other() -> Int { essential() }\n"),
            (sources.appendingPathComponent("FoundationInternationalization/International.swift"),
             "import FoundationEssentials\npublic func international() -> Int { essential() * 2 }\n"),
            (derivedInternational, "let derivedRuleCount = 1\n"),
            (derivedFoundation, "let derivedTableCount = 1\n"),
            (swiftFoundation, "let changeCount = 1\n"),
            (thirdParty.appendingPathComponent("llvm-project/Sources/Foundation/Bounds.swift"), "let derivedBoundCount = 1\n"),
            (thirdParty.appendingPathComponent("swift-corelibs-foundation/Sources/Foundation/Text.swift"), "let derivedTextCount = 1\n"),
            (thirdParty.appendingPathComponent("swift-overlay/Sources/Foundation/Bridged.swift"), "let derivedBridgeCount = 1\n"),
            // Compiled into FoundationInternationalization, as the ICU calendars of Sources/Foundation
            // are, and imports ICU `internal`, as every source of swift-foundation does. ICU writes all
            // four bytes of the version: the pointer is to the whole tuple, as one to its first element
            // alone may be to a copy of that element (it was on x86_64).
            (foundation.appendingPathComponent("Calendar/Internationalization/Version.swift"),
             "internal import _FoundationICU\n"
             + "public func unicodeVersion() -> Int { var version = UVersionInfo(0, 0, 0, 0); withUnsafeMutableBytes(of: &version) { u_getVersion($0.baseAddress!.assumingMemoryBound(to: UInt8.self)) }; return Int(version.0) }\n"),
            // Compiled into FoundationEssentials, as the classes of Sources/Foundation/ValueTypes/Essentials are.
            (foundation.appendingPathComponent("ValueTypes/Essentials/Nashi.swift"), "public func nashiEssential() -> Int { essential() }\n"),
            // A part of Foundation with a header, its module map, an Objective-C source, and the
            // Swift source that exports the value types again.
            (foundation.appendingPathComponent("Root/include/Foundation.modulemap"),
             "module Foundation [system] {\n  umbrella header \"Foundation/Foundation.h\"\n  export *\n}\n"),
            (foundation.appendingPathComponent("Root/include/Foundation/Stand.h"), "int stand_in_unused(void);\n"),
            (foundation.appendingPathComponent("Root/Stand.m"), "#include <Foundation/Stand.h>\nint stand_in_unused(void) { return 0; }\n"),
            (foundation.appendingPathComponent("Root/ValueTypes.swift"), "@_exported import FoundationEssentials\n@_exported import FoundationInternationalization\n"),
            // The three modules above the value types. The font backend of the build takes CGFloat
            // and the plain geometry types from CoreGraphics.
            (modules.appendingPathComponent("CoreGraphics/include/CoreGraphics.modulemap"), "module CoreGraphics { header \"CoreGraphics/Stand.h\" }\n"),
            (modules.appendingPathComponent("CoreGraphics/include/CoreGraphics/Stand.h"), "int stand_graphics(void);\n"),
            (modules.appendingPathComponent("CoreGraphics/Stand.swift"),
             "public typealias CGFloat = Double\n"
             + "public struct CGPoint: Hashable, Codable, Sendable { public var x, y: CGFloat; public init(x: CGFloat, y: CGFloat) { self.x = x; self.y = y }; public static var zero: CGPoint { CGPoint(x: 0, y: 0) } }\n"
             + "public struct CGSize: Hashable, Codable, Sendable { public var width, height: CGFloat; public init(width: CGFloat, height: CGFloat) { self.width = width; self.height = height }; public static var zero: CGSize { CGSize(width: 0, height: 0) } }\n"
             + "public struct CGRect: Hashable, Codable, Sendable { public var origin: CGPoint; public var size: CGSize; public init(origin: CGPoint, size: CGSize) { self.origin = origin; self.size = size }; public init(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) { self.init(origin: CGPoint(x: x, y: y), size: CGSize(width: width, height: height)) }; public static var zero: CGRect { CGRect(x: 0, y: 0, width: 0, height: 0) } }\n"),
            // The C interface to Clipper2 that CoreGraphics is linked with.
            (modules.appendingPathComponent("CoreGraphics/Clipper/module.modulemap"), "module CNashiClipper { header \"shim.h\" }\n"),
            (modules.appendingPathComponent("CoreGraphics/Clipper/shim.h"), "int stand_clip(void);\n"),
            (modules.appendingPathComponent("CoreGraphics/Clipper/shim.cpp"), "extern \"C\" {\n#include \"shim.h\"\n}\nint stand_clip(void) { return 0; }\n"),
            (modules.appendingPathComponent("ImageIO/include/ImageIO.modulemap"), "module ImageIO { header \"ImageIO/Stand.h\" }\n"),
            (modules.appendingPathComponent("ImageIO/include/ImageIO/Stand.h"), "int stand_image(void);\n"),
            (modules.appendingPathComponent("ImageIO/Stand.swift"), "let standImageCount = 1\n"),
            (modules.appendingPathComponent("CoreFoundation/Stand.swift"), "let standCoreCount = 1\n"),
        ]
        for (file, text) in files {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: file, atomically: true, encoding: .utf8)
        }
    }

    func run(_ more: [String] = []) throws -> Ended {
        try execute([buildFrameworks, "--out", out.path, "--third-party", thirdParty.path, "--foundation", foundation.path,
                     "--modules", modules.path, "--timeout", String(hungBuildSeconds)] + more)
    }

    /// Runs the build, which must succeed without a word.
    func build() throws {
        let ended = try run()
        guard ended.status == 0, !ended.signalled, ended.everything.isEmpty else {
            throw TestFailure(description: "build-frameworks ended with status \(ended.status) and said:\n\(ended.everything)")
        }
    }

    /// What a client of the module Foundation of this build prints.
    func answer() throws -> String {
        try clientAnswer(of: out, printing: "essential(), international(), unicodeVersion()", in: top)
    }
}
