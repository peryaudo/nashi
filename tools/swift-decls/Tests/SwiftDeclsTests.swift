// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

@testable import SwiftDeclsCore

final class SwiftDeclsTests: XCTestCase {
    func names(_ sources: [String]) throws -> [String] {
        try scan(sources.enumerated().map { ("f\($0).swift", $1) }).files.flatMap { $0.declarations.map(\.name) }
    }

    func stubs(_ source: String) throws -> [String] {
        try scan([("f.swift", source)]).files[0].stubs.map { "\($0.name): \($0.what)" }
    }

    func testInitializersSubscriptsAndOperatorsAreNamedWithTheirLabels() throws {
        XCTAssertEqual(try names(["""
            public struct A {
                public init() {}
                public init?(x: Int, _ y: Int) { return nil }
                public subscript(index: Int) -> Int { 0 }
                public subscript(bounds r: Range<Int>) -> Int { 0 }
                public subscript(_ a: Int, b c: Int) -> Int { 0 }
                public static func == (lhs: A, rhs: A) -> Bool { true }
                public static prefix func - (x: A) -> A { x }
                public func `default`(of value: Int, _ other: Int) {}
            }
            """]), ["A", "A.init()", "A.init(x:_:)", "A.subscript(_:)", "A.subscript(bounds:)", "A.subscript(_:b:)",
                    "A.==(_:_:)", "A.-(_:)", "A.default(of:_:)"])
    }

    func testPropertiesCasesAndTypeMembersAreNamed() throws {
        XCTAssertEqual(try names(["""
            public enum E {
                case a, b(Int), c(x: Int, _ y: Int)
                public typealias T = Int
                public let (p, q) = (0, 0)
                public static let r = 1, s = 2
            }
            public protocol P {
                associatedtype Q
                var v: Int { get }
                func f(_ x: Int)
            }
            public macro M() = #externalMacro(module: "m", type: "t")
            """]), ["E", "E.a", "E.b(_:)", "E.c(x:_:)", "E.T", "E.p", "E.q", "E.r", "E.s", "P", "P.Q", "P.v", "P.f(_:)", "M"])
    }

    func testExtensionMembersAreNamedAfterTheExtendedType() throws {
        XCTAssertEqual(try names(["""
            public enum Outer {}
            extension Outer {
                public struct Inner {
                    public func g() {}
                }
                func hidden() {}
            }
            extension Outer.Inner {
                public var h: Int { 1 }
            }
            public extension Array where Element == Int {
                func sum() -> Int { 0 }
                private func not() {}
            }
            extension Optional<Int> {
                public static var none2: Int? { nil }
            }
            """]), ["Outer", "Outer.Inner", "Outer.Inner.g()", "Outer.Inner.h", "Array.sum()", "Optional.none2"])
    }

    func testATypeWithoutAccessInAPublicExtensionIsPublicInEveryFile() throws {
        XCTAssertEqual(try names(["""
            extension Outer.Inner {
                public func f() {}
            }
            extension Outer.Inner.Deep {
                public func g() {}
            }
            """, """
            public enum Outer {}
            public extension Outer {
                struct Inner {}
            }
            extension Outer.Inner {
                public struct Deep {}
            }
            internal extension Outer {
                struct Hidden {}
            }
            extension Outer.Hidden {
                public func h() {}
            }
            """]), ["Outer.Inner.f()", "Outer.Inner.Deep.g()", "Outer", "Outer.Inner", "Outer.Inner.Deep"])
    }

    func testOnlyWhatOtherModulesSeeIsListed() throws {
        XCTAssertEqual(try names(["""
            struct Internal {
                public func f() {}
                public struct Nested {}
            }
            public struct Shown {
                func internalMember() {}
                internal var i = 0
                fileprivate var fp = 0
                package var pk = 0
                public private(set) var limited = 0
                open func o() {}
                public func body() {
                    struct Local { public func l() {} }
                }
            }
            public enum E {
                case shown
                func notACase() {}
            }
            private extension Shown {
                func hidden() {}
            }
            """, """
            extension Internal {
                public func g() {}
            }
            extension Internal.Nested {
                public func k() {}
            }
            """]), ["Shown", "Shown.limited", "Shown.o()", "Shown.body()", "E", "E.shown"])
    }

    func testEveryClauseOfAConditionalBlockIsRead() throws {
        XCTAssertEqual(try names(["""
            #if os(iOS)
            public func a() {}
            #else
            public func b() {}
            #endif
            public struct S {
                #if DEBUG
                public func c() {}
                #elseif FOO
                public var d: Int { 1 }
                #endif
            }
            """]), ["a()", "b()", "S", "S.c()", "S.d"])
    }

    func testDeclarationsGiveTheirLineAndEnclosingType() throws {
        let report = try scan([("f.swift", "// a\n@frozen\npublic struct S {\n    public\n    func f() {}\n}\n")])
        XCTAssertEqual(report.files[0].declarations, [Declaration(name: "S", kind: "type", line: 3, enclosing: ""),
                                                      Declaration(name: "S.f()", kind: "func", line: 5, enclosing: "S")])
    }

    func testGraphVisibilityUsesTheNashiCompilerSymbolGraphRules() throws {
        let report = try scan([
            ("a.swift", """
                open class Base {
                    public required init?(coder: Int) {}
                    open func f() {}
                    open func g() {}
                }
                public class Sub: Base {
                    @available(*, unavailable, message: "fixture")
                    public required init?(coder: Int) { fatalError() }
                    @available(*, unavailable) public override func f() {}
                    public override func g() {}
                    public func _hidden() {}
                    public func visible(_ x: Int) {}
                    public func label(_hidden x: Int) {}
                    public func internalName(_ _hidden: Int) {}
                }
                @available(*, unavailable) public struct Unavailable {
                    public func member() {}
                }
                public struct _Hidden { public func member() {} }
                public struct Other {}
                @available(*, unavailable) extension Other { public func member() {} }
                @available(iOS, unavailable) public func iosUnavailable() {}
                @available(anyAppleOS, unavailable) public func appleUnavailable() {}
                @available(macOS, unavailable) public func macUnavailable() {}
                @available(*, deprecated) public func deprecated() {}
                @_spi(Fixture) public struct SPI { public func member() {} }
                public enum Cases { case shown, _hidden, associated(_hidden: Int) }
                """),
            ("b.swift", """
                extension Unavailable { public func another() {} }
                extension _Hidden { public func another() {} }
                extension Other { public func visible() {} }
                """)
        ])
        let declarations = report.files.flatMap(\.declarations)
        XCTAssertEqual(declarations.filter(\.graphVisible).map(\.name), [
            "Base", "Base.init(coder:)", "Base.f()", "Base.g()", "Sub", "Sub.g()", "Sub.visible(_:)",
            "Other", "macUnavailable()", "deprecated()", "Cases", "Cases.shown", "Cases.associated(_hidden:)",
            "Other.visible()"
        ])
        XCTAssertEqual(declarations.filter { !$0.graphVisible }.map(\.name), [
            "Sub.init(coder:)", "Sub.f()", "Sub._hidden()", "Sub.label(_hidden:)", "Sub.internalName(_:)",
            "Unavailable", "Unavailable.member()", "_Hidden", "_Hidden.member()", "Other.member()", "iosUnavailable()",
            "appleUnavailable()", "SPI", "SPI.member()", "Cases._hidden", "Unavailable.another()", "_Hidden.another()"
        ])
    }

    func testInheritanceClausesAreListed() throws {
        let report = try scan([("f.swift", "public class C: NSObject, P {}\nextension C.D: Q where T: R {}\nstruct S {}\n")])
        XCTAssertEqual(report.files[0].declarations.filter(\.isClass).map(\.name), ["C"])
        XCTAssertEqual(report.files[0].inheritance, [Inheritance(type: "C", inherits: ["NSObject", "P"], line: 1),
                                                     Inheritance(type: "C.D", inherits: ["Q"], line: 2)])
    }

    func testEmptyBodiesAndLiteralsWithoutACommentAreStubs() throws {
        XCTAssertEqual(try stubs("""
            public struct S {
                public func a() {}
                public func b() -> Int { return 0 }
                public var c: String { "" }
                public var d: Int? {
                    get { nil }
                    set {}
                }
                public subscript(i: Int) -> Double { -1.5 }
                public func e() -> [Int] { [] }
                public func f() -> [Int: Int] { [:] }
                public var g: Bool { true }
                public var h: String { "text" }
            }
            """), ["S.a(): empty body", "S.b(): returns a literal", "S.c: returns a literal", "S.d (get): returns a literal",
                   "S.d (set): empty body", "S.subscript(_:): returns a literal", "S.e(): returns a literal", "S.f(): returns a literal",
                   "S.g: returns a literal", "S.h: returns a literal"])
    }

    func testTrappingDeclarationBodies() throws {
        let report = try SwiftDeclsCore.scan([("fixture.swift", """
            public struct S {
                public init() { nashiUnimplemented("S.init()") }
                public func f() -> Int { return nashiUnimplemented("S.f()") }
                public var g: Int { nashiUnimplemented("S.g") }
                public var h: Int {
                    get { 1 }
                    set { nashiUnimplemented("S.h") }
                }
                public subscript(i: Int) -> Int { nashiUnimplemented("S.subscript") }
                public func implemented() -> Int { 1 }
                public func conditional(_ flag: Bool) {
                    if flag { nashiUnimplemented("conditional") }
                }
                public var text: String { "nashiUnimplemented" }
            }
            """)])
        XCTAssertEqual(report.files[0].declarations.filter(\.traps).map(\.name),
                       ["S.init()", "S.f()", "S.g", "S.h", "S.subscript(_:)"])
        XCTAssertEqual(report.files[0].declarations.filter { !$0.traps }.map(\.name),
                       ["S", "S.implemented()", "S.conditional(_:)", "S.text"])
    }

    func testBodiesThatDoSomethingOrSaySomethingAreNotStubs() throws {
        XCTAssertEqual(try stubs("""
            public struct S {
                public init() {}
                public func a() { nashiUnimplemented("S.a()") }
                public func b() -> Int { 1 + 1 }
                public var c: String { "\\(1)" }
                public func d() {
                    // Nothing to do (the memo, D1).
                }
                /// D2: always zero.
                public var e: Int { 0 }
                public var f: Int { 0 } // D3
                public var g: Int {
                    /* D4 */ get { 0 }
                }
                public func h() -> Int { /* D5 */ 0 }
                func internalMember() {}
                public func i() -> [Int] { [1] }
            }
            struct Internal {
                public func j() {}
            }
            public protocol P {
                func k()
            }
            """), [])
    }

    func testACommentThatNamesNoSourceDoesNotExemptABody() throws {
        XCTAssertEqual(try stubs("""
            public struct S {
                // MARK: - Values
                public var a: Int { 0 }
                /// The number of items.
                public var b: Int { 0 }
                /// D1: always zero.

                public var c: Int { 0 }
                /// D2: always zero.
                \u{20}\u{20}
                public var d: Int { 0 }
                public func e() {
                    // later
                }
                public func f() -> Bool { /* Done. */ false } // Simple.
                public var g: Int {
                    // Only a getter.
                    get { 0 }
                }
                /// Documented at https://developer.apple.com/documentation/x/y.
                public var h: Int { 0 }
                /// As docs/spec/Combine/Sink.md says.
                public var i: Int { 0 }
                public var j: Int { 0 } // see docs/spec or D
            }
            """), ["S.a: returns a literal", "S.b: returns a literal", "S.c: returns a literal", "S.d: returns a literal",
                   "S.e(): empty body", "S.f(): returns a literal", "S.g (get): returns a literal", "S.j: returns a literal"])
    }

    func testCommentsComeWithTheirKindAndLines() throws {
        let source = "/// doc\n// line\nlet x = 1 // trailing\n/* block\n   two */\n/** docBlock */\nlet s = \"// not a comment\"\n"
        let found = try scan([("f.swift", source)]).files[0].comments
        XCTAssertEqual(found, [Comment(kind: "docLine", line: 1, endLine: 1, text: "/// doc"),
                               Comment(kind: "line", line: 2, endLine: 2, text: "// line"),
                               Comment(kind: "line", line: 3, endLine: 3, text: "// trailing"),
                               Comment(kind: "block", line: 4, endLine: 5, text: "/* block\n   two */"),
                               Comment(kind: "docBlock", line: 6, endLine: 6, text: "/** docBlock */")])
    }

    func testASourceWithSyntaxErrorsIsRefused() {
        XCTAssertThrowsError(try scan([("bad.swift", "public func (")])) { error in
            XCTAssertEqual(error as? Failure, Failure("bad.swift: the parser reports syntax errors"))
        }
    }

    func testTheCommandRefusesWhatIsNotARegularUTF8File() throws {
        let directory = NSTemporaryDirectory() + "swift-decls-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: directory + "/d.swift", withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(atPath: directory) }
        try Data([0xFF, 0xFE]).write(to: URL(fileURLWithPath: directory + "/latin.swift"))
        try Data("public func f() {}".utf8).write(to: URL(fileURLWithPath: directory + "/good.swift"))
        try FileManager.default.createSymbolicLink(atPath: directory + "/link.swift", withDestinationPath: directory + "/good.swift")
        for (arguments, message) in [([directory + "/d.swift"], directory + "/d.swift is not a regular file"),
                                     ([directory + "/link.swift"], directory + "/link.swift is not a regular file"),
                                     ([directory + "/latin.swift"], directory + "/latin.swift is not UTF-8"),
                                     ([directory + "/missing.swift"], directory + "/missing.swift cannot be examined (No such file or directory)"),
                                     ([directory + "/good.swift", directory + "/good.swift"], "a file is named twice"),
                                     ([], "usage: swift-decls <file.swift>..."),
                                     (["--help"], "usage: swift-decls <file.swift>...")] {
            XCTAssertThrowsError(try SwiftDeclsCore.run(arguments)) { error in
                XCTAssertEqual(error as? Failure, Failure(message))
            }
        }
        let answer = try SwiftDeclsCore.run([directory + "/good.swift"])
        let report = try JSONDecoder().decode(Report.self, from: Data(answer.utf8))
        XCTAssertEqual(report.format, 6)
        XCTAssertEqual(report.files.map(\.path), [directory + "/good.swift"])
        XCTAssertEqual(report.files[0].declarations.map(\.name), ["f()"])
    }
}
