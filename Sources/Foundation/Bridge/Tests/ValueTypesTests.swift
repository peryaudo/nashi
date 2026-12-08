// SPDX-License-Identifier: Apache-2.0

// Tests of the value types of Foundation on the Nashi target (Sources/Foundation/ValueTypes,
// ADR-0041): Apple's swift-foundation, built from ThirdParty/ by
// Sources/ObjCRuntime/build-frameworks and exported again by the module Foundation, beside the
// classes of the Objective-C layer. They lie in this target because it is the one of Foundation
// that the package holds; they share its one build of the modules (FrameworkBuild.swift).
//
// The tests of that build itself give build-frameworks a small stand-in for
// the two source trees, with --third-party, so that each of its runs takes seconds; everything
// else of those runs is the real build, with Nashi's compilers and the ICU of the toolchain.

import Foundation
import XCTest

private let valueTypePrograms = repository.appendingPathComponent("Sources/Foundation/ValueTypes/Tests/Programs")
private let buildFrameworks = repository.appendingPathComponent("Sources/ObjCRuntime/build-frameworks").path

final class ValueTypesTests: XCTestCase {
    /// One file imports Foundation and uses the value types and the classes of the Objective-C
    /// layer together; an Objective-C source of the same program uses the headers.
    func testOneFileUsesValueTypesAndTheObjectiveCLayer() throws {
        try expectChecks(40, of: try FrameworkBuild.made().program("ValueTypes", in: valueTypePrograms))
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
        for name in ["swift-foundation", "swift-collections"] {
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
        let walk = try XCTUnwrap(FileManager.default.enumerator(at: sources, includingPropertiesForKeys: nil))
        for case let file as URL in walk where file.pathExtension == "swift" {
            files += 1
            let text = try String(contentsOf: file, encoding: .utf8)
            let all = text.components(separatedBy: "os(Linux)").count - 1
            let widened = text.components(separatedBy: both).count - 1
            XCTAssertEqual(all, widened, file.path)
            asked += widened
        }
        XCTAssertEqual(files, 299)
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

/// A small stand-in for ThirdParty/: the directories and the module names build-frameworks
/// expects, with sources of a few lines, and an output directory of its own.
private final class StandIn {
    static let imports = "import _FoundationCShims\nimport _FoundationCollections\n"
    let top: URL
    var thirdParty: URL { top.appendingPathComponent("third-party") }
    var out: URL { top.appendingPathComponent("out") }
    var essentials: URL { thirdParty.appendingPathComponent("swift-foundation/Sources/FoundationEssentials/Inner/Essential.swift") }
    var shimHeader: URL { thirdParty.appendingPathComponent("swift-foundation/Sources/_FoundationCShims/include/three.h") }

    init(name: String) throws {
        top = try FrameworkBuild.made().directory.appendingPathComponent("stand-in-\(name)")
        let foundation = thirdParty.appendingPathComponent("swift-foundation/Sources")
        let files: [(URL, String)] = [
            (thirdParty.appendingPathComponent("swift-collections/Sources/One/Collected.swift"), "public func collected() -> Int { 1 }\n"),
            (foundation.appendingPathComponent("_FoundationCShims/shim.c"), "#include \"three.h\"\nint shim_unused(void) { return shim_three(); }\n"),
            (shimHeader, "static inline int shim_three(void) { return 3; }\n"),
            // With the module of the five option sets of NSData that Data's aliases name.
            (foundation.appendingPathComponent("_FoundationCShims/include/options.h"),
             ["Reading", "Writing", "Base64Encoding", "Base64Decoding", "Search"].map { "typedef enum __attribute__((flag_enum, enum_extensibility(open))) NSData\($0)Options : unsigned long { NSData\($0)None = 0 } NSData\($0)Options;\n" }.joined()),
            (foundation.appendingPathComponent("_FoundationCShims/include/module.modulemap"),
             "module _FoundationCShims {\n    header \"three.h\"\n    export *\n}\nmodule _NashiDataOptions {\n    header \"options.h\"\n    export *\n}\n"),
            (essentials, StandIn.imports + "public func essential() -> Int { Int(shim_three()) + 3 + collected() }\n"),
            // With what Foundation's own sources name of the two modules (Sources/Foundation/RunLoop,
            // Sources/Foundation/Number, Sources/Foundation/Error, Sources/Foundation/Bridge,
            // Sources/Foundation/String, Sources/Foundation/Dictionary, Sources/Foundation/Formatter,
            // Sources/Foundation/Calendar, Sources/Foundation/Date, Sources/Foundation/Data,
            // Sources/Foundation/ValueTypes).
            (foundation.appendingPathComponent("FoundationEssentials/Other.swift"),
             "import _NashiDataOptions\npublic func other() -> Int { essential() }\npublic typealias TimeInterval = Double\n"
             + "public struct Date: Hashable, Sendable, CustomStringConvertible, CustomDebugStringConvertible {\n    public var timeIntervalSinceReferenceDate: TimeInterval\n"
             + "    public init(timeIntervalSinceReferenceDate: TimeInterval) { self.timeIntervalSinceReferenceDate = timeIntervalSinceReferenceDate }\n"
             + "    public init() { self.init(timeIntervalSinceReferenceDate: 0) }\n"
             + "    public var description: String { \"\" }\n    public var debugDescription: String { \"\" }\n"
             + "    public static var distantFuture: Date { Date(timeIntervalSinceReferenceDate: 63_113_904_000) }\n"
             + "    public static var distantPast: Date { Date(timeIntervalSinceReferenceDate: -63_114_076_800) }\n    public var timeIntervalSinceNow: TimeInterval { timeIntervalSinceReferenceDate }\n}\n"
             + "public enum ComparisonResult: Int, Sendable {\n    case orderedAscending = -1\n    case orderedSame\n    case orderedDescending\n}\n"
             + "public struct Locale: Sendable {\n    public init(identifier: String) {}\n}\n"
             + "public struct TimeZone: Sendable {\n    public let identifier: String\n    public init?(identifier: String) { self.identifier = identifier }\n"
             + "    @_spi(SwiftCorelibsFoundation) public static var _default: TimeZone {\n        get { TimeZone(identifier: \"GMT\")! }\n        set {}\n    }\n}\n"
             + "public struct Decimal: Sendable {\n    public init(_ value: Int64) {}\n    public init(_ value: UInt64) {}\n"
             + "    public init?(string: String, locale: Locale? = nil) { return nil }\n    public static var nan: Decimal { Decimal(0 as Int64) }\n}\n"
             + "public protocol LocalizedError: Error {\n    var errorDescription: String? { get }\n    var failureReason: String? { get }\n"
             + "    var recoverySuggestion: String? { get }\n    var helpAnchor: String? { get }\n}\n"
             + "extension String {\n    public struct CompareOptions: OptionSet, Sendable {\n        public let rawValue: UInt\n"
             + "        public init(rawValue: UInt) { self.rawValue = rawValue }\n"
             + "        public static let caseInsensitive = CompareOptions(rawValue: 1)\n        public static let literal = CompareOptions(rawValue: 2)\n"
             + "        public static let backwards = CompareOptions(rawValue: 4)\n        public static let anchored = CompareOptions(rawValue: 8)\n"
             + "        public static let numeric = CompareOptions(rawValue: 64)\n        public static let diacriticInsensitive = CompareOptions(rawValue: 128)\n"
             + "        public static let widthInsensitive = CompareOptions(rawValue: 256)\n        public static let forcedOrdering = CompareOptions(rawValue: 512)\n"
             + "        public static let regularExpression = CompareOptions(rawValue: 1024)\n    }\n}\n"
             + "public let NSDebugDescriptionErrorKey = \"NSDebugDescription\"\n"
             + "public struct Data: Hashable, Sendable, Sequence, CustomStringConvertible, CustomDebugStringConvertible {\n    var bytes: [UInt8]\n"
             + "    public init() { bytes = [] }\n    public init<S: Sequence>(_ elements: S) where S.Element == UInt8 { bytes = Array(elements) }\n"
             + "    public var isEmpty: Bool { bytes.isEmpty }\n    public func makeIterator() -> IndexingIterator<[UInt8]> { bytes.makeIterator() }\n"
             + "    public var description: String { \"\" }\n    public var debugDescription: String { \"\" }\n"
             + "    public func withUnsafeBytes<R>(_ body: (UnsafeRawBufferPointer) throws -> R) rethrows -> R { try bytes.withUnsafeBytes(body) }\n"
             + "    public enum Deallocator {\n        case custom((UnsafeMutableRawPointer, Int) -> Void)\n    }\n"
             + "    public typealias ReadingOptions = NSDataReadingOptions\n    public typealias WritingOptions = NSDataWritingOptions\n"
             + "    public typealias Base64EncodingOptions = NSDataBase64EncodingOptions\n    public typealias Base64DecodingOptions = NSDataBase64DecodingOptions\n"
             + "    public typealias SearchOptions = NSDataSearchOptions\n"
             + "    package struct _BridgedStorage {\n        package let range: Range<Int>\n        package let base: UnsafeRawPointer?\n        package let copyWillRetain: Bool\n    }\n"
             + "    package var _bridgedStorage: _BridgedStorage? { nil }\n"
             + "    package init(_referencing bytes: UnsafeRawPointer, count: Int, owner: AnyObject) { self.bytes = Array(UnsafeRawBufferPointer(start: bytes, count: count)) }\n}\n"
             + "public struct URL: Sendable {}\n"
             + "public struct Calendar: Hashable, Sendable, CustomStringConvertible, CustomDebugStringConvertible {\n"
             + "    public enum Identifier: Sendable {\n        case gregorian\n        package var cfCalendarIdentifier: String { \"gregorian\" }\n    }\n"
             + "    public var description: String { \"\" }\n    public var debugDescription: String { \"\" }\n}\n"
             + "public struct FileAttributeKey: RawRepresentable, Sendable {\n    public let rawValue: String\n    public init(rawValue: String) { self.rawValue = rawValue }\n"
             + "    public static let size = FileAttributeKey(rawValue: \"size\")\n"
             + "    public static let type = FileAttributeKey(rawValue: \"type\")\n"
             + "    public static let creationDate = FileAttributeKey(rawValue: \"creationDate\")\n"
             + "    public static let modificationDate = FileAttributeKey(rawValue: \"modificationDate\")\n"
             + "    public static let posixPermissions = FileAttributeKey(rawValue: \"posixPermissions\")\n"
             + "    public static let ownerAccountID = FileAttributeKey(rawValue: \"ownerAccountID\")\n"
             + "    public static let ownerAccountName = FileAttributeKey(rawValue: \"ownerAccountName\")\n"
             + "    public static let groupOwnerAccountID = FileAttributeKey(rawValue: \"groupOwnerAccountID\")\n"
             + "    public static let groupOwnerAccountName = FileAttributeKey(rawValue: \"groupOwnerAccountName\")\n"
             + "    public static let extensionHidden = FileAttributeKey(rawValue: \"extensionHidden\")\n"
             + "    public static let immutable = FileAttributeKey(rawValue: \"immutable\")\n"
             + "    public static let appendOnly = FileAttributeKey(rawValue: \"appendOnly\")\n"
             + "    public static let systemFileNumber = FileAttributeKey(rawValue: \"systemFileNumber\")\n"
             + "    public static let systemNumber = FileAttributeKey(rawValue: \"systemNumber\")\n"
             + "    public static let hfsTypeCode = FileAttributeKey(rawValue: \"hfsTypeCode\")\n"
             + "    public static let hfsCreatorCode = FileAttributeKey(rawValue: \"hfsCreatorCode\")\n"
             + "}\n"
             + "public struct FileAttributeType: RawRepresentable, Sendable {\n    public let rawValue: String\n    public init(rawValue: String) { self.rawValue = rawValue }\n}\n"),
            // Imported `internal`, as every source of swift-foundation does, with the ICU helpers of
            // its ICU+Enums.swift and ICU+Foundation.swift that Sources/Foundation/Calendar/Internationalization uses.
            (foundation.appendingPathComponent("FoundationInternationalization/International.swift"),
             "import FoundationEssentials\ninternal import _FoundationICU\npublic func international() -> Int { essential() * 2 }\n"
             + "extension UBool {\n    static let `true` = UBool(1)\n    static let `false` = UBool(0)\n    var boolValue: Bool { self != 0 }\n}\n"
             + "extension UErrorCode {\n    var isSuccess: Bool { rawValue <= U_ZERO_ERROR.rawValue }\n}\n"
             // ICU writes all four bytes of the version: the pointer is to the whole tuple, as one to
             // its first element alone may be to a copy of that element (it was on x86_64).
             + "public func unicodeVersion() -> Int { var version = UVersionInfo(0, 0, 0, 0); withUnsafeMutableBytes(of: &version) { u_getVersion($0.baseAddress!.assumingMemoryBound(to: UInt8.self)) }; return Int(version.0) }\n"
             + "public struct NumberFormatStyleConfiguration {\n    public struct Precision {\n        public static func fractionLength(_ length: Int) -> Precision { Precision() }\n    }\n}\n"
             + "public struct IntegerFormatStyle<Value: BinaryInteger> {\n    public init(locale: Locale) {}\n    public func format(_ value: Value) -> String { \"\" }\n}\n"
             + "public struct FloatingPointFormatStyle<Value: BinaryFloatingPoint> {\n    public init(locale: Locale) {}\n"
             + "    public func precision(_ precision: NumberFormatStyleConfiguration.Precision) -> Self { self }\n    public func format(_ value: Value) -> String { \"\" }\n}\n"
             + "extension Decimal {\n    public struct FormatStyle {\n        public init(locale: Locale) {}\n"
             + "        public func precision(_ precision: NumberFormatStyleConfiguration.Precision) -> Self { self }\n        public func format(_ value: Decimal) -> String { \"\" }\n    }\n}\n"),
        ]
        for (file, text) in files {
            try FileManager.default.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
            try text.write(to: file, atomically: true, encoding: .utf8)
        }
    }

    func run(_ more: [String] = []) throws -> Ended {
        try execute([buildFrameworks, "--out", out.path, "--third-party", thirdParty.path] + more)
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
        let flags = try JSONDecoder().decode(FrameworkBuild.Flags.self, from: Data(contentsOf: out.appendingPathComponent("flags.json")))
        let source = top.appendingPathComponent("client.swift")
        try "import Foundation\nprint(essential(), international(), unicodeVersion())\n".write(to: source, atomically: true, encoding: .utf8)
        let program = top.appendingPathComponent("client")
        let compiled = try execute([flags.swiftc, "-target", flags.triple] + flags.swiftc_flags + [source.path] + flags.link_flags + ["-o", program.path])
        guard compiled.status == 0, compiled.everything.isEmpty else {
            throw TestFailure(description: "the client was not compiled:\n\(compiled.everything)")
        }
        let ran = try execute([program.path], seconds: 120)
        guard ran.status == 0, !ran.signalled, ran.errors.isEmpty else {
            throw TestFailure(description: "the client ended with status \(ran.status):\n\(ran.everything)")
        }
        return ran.output
    }
}
