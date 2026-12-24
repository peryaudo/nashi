// SPDX-License-Identifier: Apache-2.0
import Foundation
import XCTest

@testable import ApiUsageCore

/// A directory of clones built for one test and removed after it.
final class Tree {
    let root: String

    init() throws {
        root = NSTemporaryDirectory() + "api-usage-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: root, withIntermediateDirectories: true)
    }

    deinit {
        try? FileManager.default.removeItem(atPath: root)
    }

    func write(_ path: String, _ text: String) throws {
        try write(path, Data(text.utf8))
    }

    func write(_ path: String, _ data: Data) throws {
        let full = root + "/" + path
        try FileManager.default.createDirectory(atPath: (full as NSString).deletingLastPathComponent, withIntermediateDirectories: true)
        try data.write(to: URL(fileURLWithPath: full))
    }

    /// The commit the tests pin the app at `index` to: one hexadecimal digit, forty times.
    static func commit(_ index: Int) -> String {
        String(repeating: String(index + 1, radix: 16), count: 40)
    }

    /// Writes PINS.json with the apps named pinned, in that order, and then those removed.
    func pin(_ names: [String], removed: [String] = [], secret: [String] = []) throws {
        var entries = names.enumerated().map { "{\"index\": \($0 + 1), \"name\": \"\($1)\", \"repository\": \"o/\($1)\", \"status\": \"pinned\", \"commit\": \"\(Self.commit($0))\"}" }
        entries += removed.map { "{\"index\": 9, \"name\": \"\($0)\", \"repository\": \"o/\($0)\", \"status\": \"removed\", \"reason\": \"gone\"}" }
        entries += secret.map { "{\"index\": 8, \"name\": \"\($0)\", \"repository\": \"o/\($0)\", \"status\": \"pinned\", \"private\": true, \"commit\": \"\(Self.commit(7))\"}" }
        try write("PINS.json", "{\"schema\": 1, \"apps\": [" + entries.joined(separator: ", ") + "]}\n")
    }
}

private func pins(_ names: String..., removed: [String] = []) -> Pins {
    Pins(pinned: names.enumerated().map { Pins.App(name: $1, commit: Tree.commit($0)) }, removed: removed)
}

private func tally(_ sources: String...) throws -> AppTally {
    var tally = AppTally(name: "app", commit: Tree.commit(0))
    Scan.resolve(try sources.map { try XCTUnwrap(FileFacts.collect(source: $0)) }, into: &tally)
    return tally
}

final class ApiUsageCollectorTests: XCTestCase {
    func testSourceTalliesRetainWrittenReceiverRoots() throws {
        let source = """
            import Kit
            struct Custom: FrameworkView {
                var body: some FrameworkView { let custom: Custom = Custom(); custom.decorate() }
            }
            extension Status {
                func check() { switch self { case .ready: break; default: break } }
            }
            func run(queue: Queue, callback: @escaping (Options) -> Void) {
                queue.main.schedule()
                queue.main.items.map { $0 }
                let other = Widget()
                other.render()
                let configuration = Configuration.standard
                configuration.configure()
                Factory.current().activate()
                callback([.banner, .sound])
                generatedValue.render()
                let closure = { queue in queue.schedule() }
            }
            """
        let facts = try XCTUnwrap(FileFacts.collect(source: source, extendedReferences: true))
        var result = AppTally(name: "app", commit: Tree.commit(0))
        Scan.resolve([facts], into: &result)
        XCTAssertEqual(result.members["FrameworkView..decorate()"], 1)
        XCTAssertEqual(result.members["Status..ready"], 1)
        XCTAssertEqual(result.members["Queue.main...schedule()"], 1)
        XCTAssertEqual(result.members[".schedule()"], 1)
        XCTAssertEqual(result.members["Widget....render()"], 1)
        XCTAssertEqual(result.members["Configuration.standard...configure()"], 1)
        XCTAssertEqual(result.members["Factory.current()...activate()"], 1)
        XCTAssertEqual(result.members["generatedValue"], 1)
        XCTAssertNil(result.members["queue"])
        XCTAssertEqual(result.members["Options..banner"], 1)
        XCTAssertEqual(result.members["Options..sound"], 1)
        XCTAssertEqual(result.members["Queue.main.items...map()"], 1)
        XCTAssertNil(result.members["Queue..map()"])
    }

    func testSourceReceiversUseCastsBindingsAndCrossBlockProperties() throws {
        let declarations = """
            protocol Repository { var session: Connection { get } }
            struct Worker { func visit() {} }
            struct Screen: FrameworkView {
                let worker: Worker
                @State var flag: Bool
            }
            """
        let uses = """
            extension Repository {
                func run(response: Any) {
                    session.send()
                    session.result.convert()
                    (response as? Response)?.status
                    (response as! Response).status
                    (response as Response).status
                    guard let components = Components(), components.host != nil else { return }
                    components.host
                    if let other = Components(), other.host != nil { other.host }
                }
            }
            extension Screen {
                func run() { self.worker.visit(); self.flag.toggle(); self._flag = State(wrappedValue: true); self._flag = .init(initialValue: false) }
            }
            extension FrameworkCenter { func run() { publisher(for: 1); shared.activate() } }
            """
        let files = try [declarations, uses].map { try XCTUnwrap(FileFacts.collect(source: $0, extendedReferences: true)) }
        var result = AppTally(name: "app", commit: Tree.commit(0))
        Scan.resolve(files, into: &result)
        XCTAssertEqual(result.members["Connection..send()"], 1)
        XCTAssertEqual(result.propertyTypes["Repository.session"], ["Connection"])
        XCTAssertEqual(result.members["Response..status"], 3)
        XCTAssertEqual(result.members["Components..host"], 4)
        XCTAssertEqual(result.members["Repository.session.result...convert()"], 1)
        XCTAssertEqual(result.members[".visit()"], 1)
        XCTAssertEqual(result.members["Bool..toggle()"], 1)
        XCTAssertEqual(result.propertyTypes["Screen._flag"], ["State"])
        XCTAssertEqual(result.members["=State..init(initialValue:)"], 1)
        XCTAssertNil(result.members["._flag"])
        XCTAssertEqual(result.members["FrameworkCenter...publisher(for:)"], 1)
        XCTAssertEqual(result.members["FrameworkCenter.shared...activate()"], 1)
        XCTAssertNil(result.members["FrameworkView..visit()"])
        XCTAssertNil(result.members["FrameworkView.._flag"])
    }

    func testImportsAreCountedByTheirModule() throws {
        let app = try tally("import UIKit\nimport struct Foundation.Date\n@testable import UIKit.UIGestureRecognizerSubclass\n")
        XCTAssertEqual(app.imports, ["UIKit": 2, "Foundation": 1])
    }

    func testObjcSelectorAndConditionCounts() throws {
        let app = try tally(
            """
            @objcMembers class A: NSObject {
                @objc func a() {}
                @objc(b:) func b(_ x: Int) {}
                func c() { _ = #selector(a); _ = #selector(b(_:)) ; _ = #keyPath(A.d) }
                @objc var d = 0
            }
            #if os(iOS)
            let x = 1
            #elseif os(macOS) || !os(iOS)
            let x = 2
            #elseif os(tvOS)
            let x = 3
            #endif
            #if canImport(UIKit) && os(iOS)
            let y = 1
            #endif
            #if canImport(AppKit)
            let z = 1
            #endif
            """)
        XCTAssertEqual(app.objcAttributes, 3)
        XCTAssertEqual(app.objcMembersAttributes, 1)
        XCTAssertEqual(app.selectors, 2)
        XCTAssertEqual(app.ifOSiOS, 3)
        XCTAssertEqual(app.ifCanImportUIKit, 1)
    }

    func testConditionNamesAreNotReferences() throws {
        let app = try tally("#if DEBUG && canImport(UIKit)\nlet a = 1\n#endif\n")
        XCTAssertEqual(app.types, [:])
        XCTAssertEqual(app.members, [:])
    }

    func testTypeAndMemberReferences() throws {
        let app = try tally(
            """
            func f(v: UIView, m: UIView.AutoresizingMask, o: [String: Int]?) {
                let c = UIColor.red
                let w = UIView(frame: .zero)
                v.addSubview(w)
                v.insertSubview(w, at: 0)
                UIView.animate(withDuration: 1) {}
                _ = URLSession.Configuration()
                _ = v.frame.size
                _ = \\UIView.alpha
            }
            """)
        XCTAssertEqual(
            app.types,
            ["UIView": 5, "UIView.AutoresizingMask": 1, "String": 1, "Int": 1, "UIColor": 1, "URLSession": 1, "URLSession.Configuration": 1])
        XCTAssertEqual(
            app.members,
            [
                "UIColor.red": 1, "UIView.init(frame:)": 1, ".zero": 1, ".addSubview(_:)": 1, ".insertSubview(_:at:)": 1,
                "UIView.animate(withDuration:)": 1, "URLSession.Configuration.init()": 1, ".frame": 1, ".size": 1, ".alpha": 1,
            ])
    }

    func testCallsWithClosuresGenericArgumentsAndEveryConditionBranch() throws {
        let app = try tally(
            """
            #if os(macOS)
            class M: NSObject { @objc func m() { _ = #selector(m) } }
            #else
            let a = Array<Int>()
            #endif
            func f(xs: [Int]) {
                Task { }
                _ = xs.map { $0 }
                _ = Foo.Bar.baz(1, y: 2)
                self.go()
                super.viewDidLoad()
                view.backgroundColor = .red
                _ = `Type`.`default`
                _ = Optional<Int>.none
            }
            """)
        XCTAssertEqual(app.objcAttributes, 1)
        XCTAssertEqual(app.selectors, 1)
        XCTAssertEqual(app.ifOSiOS, 0)
        XCTAssertEqual(app.types, ["NSObject": 1, "Array": 1, "Int": 3, "Task": 1, "Foo": 1, "Foo.Bar": 1, "Type": 1, "Optional": 1])
        XCTAssertEqual(
            app.members,
            [
                "Array.init()": 1, "Task.init()": 1, ".map()": 1, "Foo.Bar.baz(_:y:)": 1, ".go()": 1, ".viewDidLoad()": 1,
                ".backgroundColor": 1, ".red": 1, "Type.default": 1, "Optional.none": 1,
            ])
    }

    func testCommentsAndStringsAreNotCounted() throws {
        let app = try tally(
            """
            // import UIKit; @objc #selector(a) UIView.animate()
            /* #if os(iOS) */
            let s = "@objc #selector(a) import UIKit UIColor.red"
            let t = \"\"\"
                #if os(iOS)
                @objc UIView()
                #endif
                \"\"\"
            """)
        XCTAssertEqual(app.imports, [:])
        XCTAssertEqual(app.objcAttributes, 0)
        XCTAssertEqual(app.selectors, 0)
        XCTAssertEqual(app.ifOSiOS, 0)
        XCTAssertEqual(app.types, [:])
        XCTAssertEqual(app.members, [:])
    }

    func testAttributesCountOnlyCapitalizedNames() throws {
        let app = try tally("struct V { @State var a = 0\n @available(iOS 13, *) @discardableResult func f() -> Int { 0 } }\n")
        XCTAssertEqual(app.types, ["State": 1, "Int": 1])
    }

    func testAnAppsOwnTypesAreLeftOutAcrossFiles() throws {
        let app = try tally(
            "struct Model { var date: Date }\nextension Model { static let one = Model(date: Date()) }\n",
            "func g(m: Model) -> Model.Kind { _ = Model.one; return Other.make() }\n")
        XCTAssertEqual(app.types, ["Date": 2, "Other": 1])
        XCTAssertEqual(app.members, ["Date.init()": 1, "Other.make()": 1])
    }

    func testANestedTypeHidesANameOnlyInsideItsParent() throws {
        let app = try tally(
            """
            struct Feature { struct State {} ; var s: State }
            extension Feature { func f(_ s: State) {} }
            struct Screen { @State var on = false }
            struct Box<T> { var t: T ; func m<U>(_ u: U) -> T { U.self as! T } }
            """)
        XCTAssertEqual(app.types, ["State": 1])
    }

    func testATypeLocalToAFunctionHidesItsNameOnlyInsideThatBody() throws {
        let app = try tally(
            """
            func helper() { struct Data {} ; _ = Data() ; _ = Data.empty }
            func g() -> Data { return Data() }
            """)
        XCTAssertEqual(app.types, ["Data": 2])
        XCTAssertEqual(app.members, ["Data.init()": 1])
    }

    func testATypeInAnExtensionOfAnUnnamedTypeHidesItsNameOnlyInsideThatExtension() throws {
        let app = try tally(
            """
            extension [Int] { struct Color {} ; func f() -> Color { Color() } }
            let c = Color.red
            """)
        XCTAssertEqual(app.types, ["Int": 1, "Color": 1])
        XCTAssertEqual(app.members, ["Color.red": 1])
    }

    func testLocalTypesInEveryKindOfBodyStayLocal() throws {
        let app = try tally(
            """
            class C {
                func m() { struct Date {} ; _ = Date() }
                var p: Int { enum URL { case a } ; _ = URL.a ; return 0 }
                let q = { () -> Int in typealias Locale = Int ; return Locale(1) }()
                init() { if true { class Timer {} ; _ = Timer() } ; _ = Timer() }
                func s(x: Int) {
                    switch x {
                    case 0: struct UUID {} ; _ = UUID()
                    default: _ = UUID()
                    }
                    #if DEBUG
                    struct Bundle {}
                    #endif
                    _ = Bundle.main
                }
                func t() -> (Date, URL, Locale, Bundle) { fatalError() }
            }
            extension C { func u() -> Date { Date() } }
            """)
        XCTAssertEqual(app.types, ["Int": 4, "Timer": 1, "UUID": 1, "Date": 3, "URL": 1, "Locale": 1, "Bundle": 1])
        XCTAssertEqual(app.members, ["Timer.init()": 1, "UUID.init()": 1, "Date.init()": 1])
    }

    func testATypeNestedInALocalTypeStaysLocal() throws {
        let app = try tally(
            """
            func f() {
                struct Data<T> { struct Iterator {} ; var i: Iterator ; var t: T }
                _ = Data<Int>.Iterator()
                _ = Iterator()
            }
            struct Data2 {}
            extension Data { func n() -> Iterator { Iterator() } }
            func h(t: T) {}
            """)
        XCTAssertEqual(app.types, ["Int": 1, "Iterator": 3, "Data": 1, "T": 1])
        XCTAssertEqual(app.members, ["Iterator.init()": 2])
    }

    func testDeclaredMembersLeaveOutOverridesAndLocals() throws {
        let app = try tally(
            """
            class C: Base {
                var title = ""
                override func viewDidLoad() { let local = 1; _ = local }
                func add(_ a: Int, to b: Int) {}
                init(x: Int) {}
                enum E { case one, two(Int, label: Int) }
            }
            """)
        XCTAssertEqual(app.declaredMembers, [".title", ".add(_:to:)", ".init(x:)", ".one", ".two(_:label:)"])
    }

    func testSourceWithSyntaxErrorsIsNotCollected() {
        XCTAssertNil(FileFacts.collect(source: "func f( {\n"))
        XCTAssertNotNil(FileFacts.collect(source: "func f() {}\n"))
    }
}

final class ApiUsageScanTests: XCTestCase {
    func testFilesAreCountedByKindAndSuffixWhateverItsCase() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "import UIKit\n")
        try tree.write("a/src/deep/Two.SWIFT", "import UIKit\n")
        try tree.write("a/src/dir.swift/Three.swift", "import Combine\n")
        try tree.write("a/src/.hidden/Four.swift", "import Combine\n")
        try tree.write("a/src/.git/Five.swift", "import Git\n")
        try tree.write("a/src/x.m", "")
        try tree.write("a/src/y.MM", "")
        try tree.write("a/src/z.h", "")
        try tree.write("a/src/notes.txt", "import Text\n")
        try tree.write("a/src/Bad.swift", "func f( {\n")
        try tree.write("a/src/Latin.swift", Data([0x2f, 0x2f, 0xff, 0x0a]))
        try tree.write("a/scenario.swift", "import Outside\n")
        try tree.write("PINS.json", "{}")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/a/src/Link.swift", withDestinationPath: "One.swift")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/a/src/linked", withDestinationPath: "deep")
        let apps = try Scan.apps(in: tree.root, pins: pins("a"))
        XCTAssertEqual(apps.count, 1)
        let app = try XCTUnwrap(apps.first)
        XCTAssertEqual(app.name, "a")
        XCTAssertEqual(app.commit, Tree.commit(0))
        XCTAssertEqual(app.swiftFiles, 4)
        XCTAssertEqual(app.imports, ["UIKit": 2, "Combine": 2])
        XCTAssertEqual(app.objcSources, 2)
        XCTAssertEqual(app.headers, 1)
        XCTAssertEqual(app.symlinks, 2)
        XCTAssertEqual(app.untallied, [.init(path: "Bad.swift", reason: "syntax errors"), .init(path: "Latin.swift", reason: "not UTF-8")])
    }

    func testABuildDirectoryIsNotTalliedButALinkOfThatNameIsCounted() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "import UIKit\n")
        try tree.write("a/src/.build/nashi/Generated.swift", "import Combine\n")
        try tree.write("a/src/deep/.build/x.h", "")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/a/src/.build/nashi/latest", withDestinationPath: "Generated.swift")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/a/src/deep/link", withDestinationPath: "../One.swift")
        try tree.write("b/src/Two.swift", "import UIKit\n")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/b/src/.build", withDestinationPath: "elsewhere")
        try tree.write("PINS.json", "{}")
        let apps = try Scan.apps(in: tree.root, pins: pins("a", "b"))
        XCTAssertEqual(apps.map(\.swiftFiles), [1, 1])
        XCTAssertEqual(apps.map(\.imports), [["UIKit": 1], ["UIKit": 1]])
        XCTAssertEqual(apps.map(\.headers), [0, 0])
        XCTAssertEqual(apps.map(\.symlinks), [1, 1])
    }

    func testAppsComeInTheOrderOfTheirNamesAndARemovedAppIsNotTallied() throws {
        let tree = try Tree()
        try tree.write("b/src/One.swift", "import B\n")
        try tree.write("a/src/One.swift", "import A\n")
        try tree.write("gone/src/One.swift", "import Gone\n")
        let sorted = Pins(pinned: [.init(name: "a", commit: Tree.commit(1)), .init(name: "b", commit: Tree.commit(0))], removed: ["gone"])
        let apps = try Scan.apps(in: tree.root, pins: sorted)
        XCTAssertEqual(apps.map(\.name), ["a", "b"])
        XCTAssertEqual(apps.map(\.commit), [Tree.commit(1), Tree.commit(0)])
        XCTAssertEqual(apps.map(\.imports), [["A": 1], ["B": 1]])
        XCTAssertEqual(Scan.clones(in: tree.root, pins: sorted), 2)
        XCTAssertEqual(Scan.clones(in: tree.root, pins: pins("a", "c")), 1)
        XCTAssertEqual(Scan.clones(in: tree.root, pins: pins("c", "d")), 0)
    }

    private func failure(_ tree: Tree, _ pins: Pins, file: StaticString = #filePath, line: UInt = #line) -> String {
        do {
            _ = try Scan.apps(in: tree.root, pins: pins)
            XCTFail("the scan did not fail", file: file, line: line)
            return ""
        } catch {
            return (error as? Failure)?.message ?? "another error: \(error)"
        }
    }

    func testAMissingAppsDirectoryFails() throws {
        let tree = try Tree()
        try FileManager.default.removeItem(atPath: tree.root)
        XCTAssertEqual(failure(tree, pins("a")), "\(tree.root) cannot be examined (No such file or directory)")
    }

    func testADirectoryThePinsDoNotNameFails() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "")
        try tree.write("stray/src/One.swift", "")
        XCTAssertEqual(failure(tree, pins("a")), "the directory \(tree.root)/stray is not an app the list of pins names")
        let hidden = try Tree()
        try hidden.write("a/src/One.swift", "")
        try hidden.write(".a/src/One.swift", "")
        XCTAssertEqual(failure(hidden, pins("a")), "the directory \(hidden.root)/.a is not an app the list of pins names")
        let cased = try Tree()
        try cased.write("a/src/One.swift", "")
        try cased.write("A/src/One.swift", "")
        XCTAssertEqual(failure(cased, pins("a")), "the directory \(cased.root)/A is not an app the list of pins names")
    }

    func testAPinnedAppWithoutSourceFails() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "")
        try tree.write("b/scenario.json", "{}")
        XCTAssertEqual(failure(tree, pins("a", "b")), "the app b has no source directory \(tree.root)/b/src that can be examined")
        let absent = try Tree()
        try absent.write("a/src/One.swift", "")
        XCTAssertEqual(failure(absent, pins("a", "b")), "the app b has no source directory \(absent.root)/b/src that can be examined")
    }

    func testASourceThatIsALinkOrAFileFails() throws {
        let tree = try Tree()
        try tree.write("real/One.swift", "")
        try FileManager.default.createDirectory(atPath: tree.root + "/a", withIntermediateDirectories: true)
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/a/src", withDestinationPath: "../real")
        XCTAssertEqual(failure(tree, pins("a", "real")), "the source directory \(tree.root)/a/src of the app a is not a directory")
        let file = try Tree()
        try file.write("a/src", "import UIKit\n")
        XCTAssertEqual(failure(file, pins("a")), "the source directory \(file.root)/a/src of the app a is not a directory")
    }

    func testALinkedAppDirectoryFails() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/b", withDestinationPath: "a")
        XCTAssertEqual(failure(tree, pins("a", "b")), "\(tree.root)/b is neither an app directory nor a regular file")
    }

    func testAFifoInTheSourceFails() throws {
        let tree = try Tree()
        try tree.write("a/src/One.swift", "")
        XCTAssertEqual(mkfifo(tree.root + "/a/src/Pipe.swift", 0o600), 0)
        XCTAssertEqual(failure(tree, pins("a")), "\(tree.root)/a/src/Pipe.swift is not a regular file, a directory, or a symbolic link")
    }

    func testAnUnreadableSwiftFileFails() throws {
        try XCTSkipIf(getuid() == 0, "the superuser reads every file")
        let tree = try Tree()
        try tree.write("a/src/One.swift", "")
        XCTAssertEqual(chmod(tree.root + "/a/src/One.swift", 0), 0)
        XCTAssertEqual(failure(tree, pins("a")), "\(tree.root)/a/src/One.swift cannot be read")
    }
}

final class ApiUsagePinsTests: XCTestCase {
    func testPinnedAppsAreSortedAndRemovedAppsAreKeptApart() throws {
        let tree = try Tree()
        try tree.pin(["b", "a"], removed: ["z", "c"])
        let read = try Pins.read(tree.root + "/PINS.json")
        XCTAssertEqual(read.pinned, [.init(name: "a", commit: Tree.commit(1)), .init(name: "b", commit: Tree.commit(0))])
        XCTAssertEqual(read.removed, ["c", "z"])
    }

    private func failure(_ text: String, file: StaticString = #filePath, line: UInt = #line) throws -> String {
        let tree = try Tree()
        try tree.write("PINS.json", text)
        do {
            _ = try Pins.read(tree.root + "/PINS.json")
            XCTFail("the pins were read", file: file, line: line)
            return ""
        } catch {
            let message = (error as? Failure)?.message ?? "another error: \(error)"
            return message.replacingOccurrences(of: tree.root + "/PINS.json", with: "PINS")
        }
    }

    private func entry(_ name: String, _ status: String = "pinned", commit: String? = Tree.commit(0)) -> String {
        "{\"name\": \"\(name)\", \"status\": \"\(status)\"" + (commit.map { ", \"commit\": \"\($0)\"" } ?? "") + "}"
    }

    func testAFileThatIsNotTheDocumentedJsonFails() throws {
        let format = "the list of pins PINS is not JSON in the format tools/clone-apps documents"
        XCTAssertEqual(try failure(""), format)
        XCTAssertEqual(try failure("{}"), format)
        XCTAssertEqual(try failure("[]"), format)
        XCTAssertEqual(try failure("{\"schema\": 1}"), format)
        XCTAssertEqual(try failure("{\"schema\": true, \"apps\": [\(entry("a"))]}"), format)
        XCTAssertEqual(try failure("{\"schema\": \"1\", \"apps\": [\(entry("a"))]}"), format)
        XCTAssertEqual(try failure("{\"schema\": 1, \"apps\": [{\"name\": \"a\"}]}"), format)
        XCTAssertEqual(try failure("{\"schema\": 1, \"apps\": [{\"name\": 1, \"status\": \"pinned\"}]}"), format)
        XCTAssertEqual(try failure("{\"schema\": 2, \"apps\": [\(entry("a"))]}"), "the list of pins PINS has schema 2; this tool reads schema 1")
    }

    func testEntriesThatCannotBeTalliedFail() throws {
        func file(_ entries: String...) -> String {
            "{\"schema\": 1, \"apps\": [" + entries.joined(separator: ",") + "]}"
        }
        XCTAssertEqual(try failure(file()), "the list of pins PINS pins no app")
        XCTAssertEqual(try failure(file(entry("gone", "removed", commit: nil))), "the list of pins PINS pins no app")
        let name = "the list of pins PINS names an app outside [A-Za-z0-9._-] or starting with a punctuation mark"
        for bad in ["", ".a", "a|b", "a/b", "a b", "-a", "é", ".."] {
            XCTAssertEqual(try failure(file(entry(bad))), name, bad)
        }
        XCTAssertEqual(try failure(file(entry("App"), entry("app"))), "the list of pins PINS names App and app, which are the same or differ only in case")
        XCTAssertEqual(try failure(file(entry("a"), entry("a", "removed"))), "the list of pins PINS names a and a, which are the same or differ only in case")
        let commit = "the list of pins PINS gives the pinned app a no commit of 40 hexadecimal digits"
        for bad in [nil, "", String(repeating: "a", count: 39), String(repeating: "a", count: 41), String(repeating: "A", count: 40), String(repeating: "g", count: 40)] {
            XCTAssertEqual(try failure(file(entry("a", commit: bad))), commit, bad ?? "nil")
        }
        XCTAssertEqual(try failure(file(entry("a"), entry("b", "unpinned", commit: nil))), "the list of pins PINS has the app b unpinned; tools/clone-apps pins it")
        XCTAssertEqual(try failure(file(entry("a", "Pinned"))), "the list of pins PINS gives the app a a status that is not pinned, removed, or unpinned")
    }

    func testNoFailureNamesAPrivateApp() throws {
        func secret(_ name: String, _ status: String = "pinned", mark: String = "true", commit: String? = Tree.commit(0)) -> String {
            let commit = commit.map { ", \"commit\": \"\($0)\"" } ?? ""
            return "{\"name\": \"\(name)\", \"status\": \"\(status)\", \"private\": \(mark)\(commit)}"
        }
        func file(_ entries: String...) -> String {
            "{\"schema\": 1, \"apps\": [" + entries.joined(separator: ",") + "]}"
        }
        let commit = "the list of pins PINS gives a private app no commit of 40 hexadecimal digits"
        XCTAssertEqual(try failure(file(entry("a"), secret("hidden", commit: "abc"))), commit)
        XCTAssertEqual(try failure(file(entry("a"), secret("hidden", "unpinned", commit: nil))), "the list of pins PINS has a private app unpinned; tools/clone-apps pins it")
        XCTAssertEqual(try failure(file(entry("a"), secret("hidden", "Pinned"))), "the list of pins PINS gives a private app a status that is not pinned, removed, or unpinned")
        let same = "the list of pins PINS names a private app and another entry, whose names are the same or differ only in case"
        XCTAssertEqual(try failure(file(entry("hidden"), secret("Hidden"))), same)
        XCTAssertEqual(try failure(file(secret("hidden"), entry("Hidden"))), same)
        XCTAssertEqual(try failure(file(secret("hidden"))), "the list of pins PINS pins no app")
        for mark in ["false", "null", "1", "\"true\""] {
            XCTAssertEqual(try failure(file(entry("a"), secret("hidden", mark: mark))), "the list of pins PINS is not JSON in the format tools/clone-apps documents", mark)
        }
    }

    func testWhatIsNotARegularFileOfBoundedSizeFails() throws {
        let tree = try Tree()
        func failure(_ path: String, file: StaticString = #filePath, line: UInt = #line) -> String {
            do {
                _ = try Pins.read(path)
                XCTFail("the pins were read", file: file, line: line)
                return ""
            } catch {
                return (error as? Failure)?.message ?? "another error: \(error)"
            }
        }
        func expected(_ path: String) -> String {
            "the list of pins \(path) is not a regular file of at most 1048576 bytes that can be read"
        }
        try tree.pin(["a"])
        XCTAssertEqual(failure(tree.root + "/absent.json"), expected(tree.root + "/absent.json"))
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/link.json", withDestinationPath: "PINS.json")
        XCTAssertEqual(failure(tree.root + "/link.json"), expected(tree.root + "/link.json"))
        try FileManager.default.createDirectory(atPath: tree.root + "/dir.json", withIntermediateDirectories: true)
        XCTAssertEqual(failure(tree.root + "/dir.json"), expected(tree.root + "/dir.json"))
        XCTAssertEqual(mkfifo(tree.root + "/pipe.json", 0o600), 0)
        XCTAssertEqual(failure(tree.root + "/pipe.json"), expected(tree.root + "/pipe.json"))
        let valid = try String(contentsOfFile: tree.root + "/PINS.json", encoding: .utf8)
        try tree.write("fits.json", valid + String(repeating: " ", count: Pins.maximumBytes - valid.utf8.count))
        XCTAssertEqual(try Pins.read(tree.root + "/fits.json").pinned.map(\.name), ["a"])
        try tree.write("large.json", valid + String(repeating: " ", count: Pins.maximumBytes - valid.utf8.count + 1))
        XCTAssertEqual(failure(tree.root + "/large.json"), expected(tree.root + "/large.json"))
    }
}

final class ApiUsageCommandTests: XCTestCase {
    private func run(_ arguments: [String]) -> (status: Int32, output: String, diagnostics: String) {
        var output = ""
        var diagnostics = ""
        let status = Command.run(arguments, output: { output += $0 }, diagnostics: { diagnostics += $0 })
        return (status, output, diagnostics)
    }

    private func twoApps() throws -> Tree {
        let tree = try Tree()
        try tree.write("alpha/src/A.swift", "import UIKit\nclass A { @objc func go() { _ = #selector(go); view.layoutIfNeeded(); _ = UIColor.red } }\n")
        try tree.write("alpha/src/a.m", "")
        try tree.write("beta/src/B.swift", "import UIKit\nimport Combine\n#if os(iOS)\nstruct B { var layoutIfNeeded = UIColor.red }\n#endif\n")
        try tree.write("beta/src/Bad.swift", "}")
        try tree.pin(["beta", "alpha"])
        return tree
    }

    static let expected = """
        # API usage in TARGET_APPS

        Written by `tools/api-usage/run` from the clones under `apps/`, each at the commit
        `apps/PINS.json` pins it to; never edited by hand.
        `tools/api-usage/README.md` says how each number is counted. The counts are syntactic:
        every `#if` branch is read, a capitalized name is taken for a type, the types an app
        declares itself are left out for that app, and a member written after a value (`.name`)
        is counted under its name alone because the type of the value is not known.

        ## Apps

        | App | Pinned commit | Swift files | Swift files not tallied | ObjC sources (.m, .mm) | Headers (.h) | `@objc` | `@objcMembers` | `#selector` | `#if os(iOS)` | `#if canImport(UIKit)` | Symbolic links not followed |
        |---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
        | alpha | `2222222222222222222222222222222222222222` | 1 | 0 | 1 | 0 | 1 | 0 | 1 | 0 | 0 | 0 |
        | beta | `1111111111111111111111111111111111111111` | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 1 | 0 | 0 |
        | **Total** | | 2 | 1 | 1 | 0 | 1 | 0 | 1 | 1 | 0 | 0 |

        ## Imports

        2 modules.

        | Module | Import declarations | Apps |
        |---|---:|---:|
        | `UIKit` | 2 | 2 |
        | `Combine` | 1 | 1 |

        ## Type references

        All 1 types.

        | Type | References | Apps |
        |---|---:|---:|
        | `UIColor` | 2 | 2 |

        ## Member references

        All 2 members.

        | Member | References | Apps | Apps declaring a member of that name |
        |---|---:|---:|---:|
        | `UIColor.red` | 2 | 2 | 0 |
        | `.layoutIfNeeded()` | 1 | 1 | 0 |

        ## Swift files not tallied

        - `beta/Bad.swift`: syntax errors

        """

    func testWritesTheTallyAndChecksIt() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        let written = run(["--apps", tree.root, "--out", out])
        XCTAssertEqual(written.status, 0)
        XCTAssertEqual(written.output, "api-usage: wrote \(out) (2 apps, 2 Swift files tallied, 1 not tallied)\n")
        XCTAssertEqual(written.diagnostics, "api-usage: not tallied (syntax errors): \(tree.root)/beta/src/Bad.swift\n")
        XCTAssertEqual(try String(contentsOfFile: out, encoding: .utf8), Self.expected)
        let same = run(["--apps", tree.root, "--check", out])
        XCTAssertEqual(same.status, 0)
        XCTAssertEqual(same.output, "api-usage: \(out) is the tally of \(tree.root) (2 apps, 2 Swift files tallied, 1 not tallied)\n")
        try tree.write("beta/src/More.swift", "import Photos\n")
        let stale = run(["--apps", tree.root, "--check", out])
        XCTAssertEqual(stale.status, 1)
        XCTAssertEqual(stale.output, "")
        XCTAssertEqual(stale.diagnostics.split(separator: "\n").last.map(String.init),
                       "api-usage: \(out) differs from the tally of \(tree.root) (2 apps, 3 Swift files tallied, 1 not tallied)")
        XCTAssertEqual(try String(contentsOfFile: out, encoding: .utf8), Self.expected)
        XCTAssertEqual(run(["--apps", tree.root, "--check", tree.root + "/absent.md"]).status, 5)
    }

    func testACountEditedByHandFailsTheCheck() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out]).status, 0)
        try tree.write("out.md", Self.expected.replacingOccurrences(of: "| `UIColor` | 2 | 2 |", with: "| `UIColor` | 3 | 2 |"))
        XCTAssertEqual(run(["--apps", tree.root, "--check", out]).status, 1)
    }

    func testTheCheckComparesTheAppsAndCommitsWithThePins() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out]).status, 0)
        let moved = try Tree()
        try moved.pin(["beta", "alpha"])
        try moved.write("beta/src/B.swift", "")
        try moved.write("alpha/src/A.swift", "")
        for pinned in [["alpha", "beta"], ["beta"], ["beta", "alpha", "gamma"], ["beta", "alpha2"]] {
            try moved.pin(pinned)
            let other = run(["--apps", moved.root, "--check", out])
            XCTAssertEqual(other.status, 1, "\(pinned)")
            XCTAssertEqual(other.diagnostics, "api-usage: \(out) does not list the apps and commits that \(moved.root)/PINS.json pins\n", "\(pinned)")
        }
    }

    func testAPrivateAppIsLeftOutAndNamedNowhereWithOrWithoutItsClone() throws {
        let tree = try twoApps()
        try tree.pin(["beta", "alpha"], secret: ["hidden"])
        let out = tree.root + "/out.md"
        let json = tree.root + "/out.json"
        func leftOut(_ state: String) throws {
            let written = run(["--apps", tree.root, "--out", out, "--json", json])
            XCTAssertEqual(written.status, 0, state)
            XCTAssertEqual(written.output, "api-usage: wrote \(out) (2 apps, 2 Swift files tallied, 1 not tallied)\n", state)
            XCTAssertEqual(written.diagnostics, "api-usage: not tallied (syntax errors): \(tree.root)/beta/src/Bad.swift\n", state)
            XCTAssertEqual(try String(contentsOfFile: out, encoding: .utf8), Self.expected, state)
            XCTAssertFalse(try String(contentsOfFile: json, encoding: .utf8).contains("hidden"), state)
            XCTAssertEqual(run(["--apps", tree.root, "--check", out]).status, 0, state)
        }
        try leftOut("no clone")
        try tree.write("hidden/src/Secret.swift", "}")
        try leftOut("a clone")
        try FileManager.default.removeItem(atPath: tree.root + "/hidden")
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/hidden", withDestinationPath: "nowhere")
        try leftOut("a link")
        try FileManager.default.removeItem(atPath: tree.root + "/hidden")
        try tree.write("Hidden/notes", "")
        try leftOut("another case")
    }

    func testBesideAPrivateAppAPublicOneMissingOrMovedStillFailsTheCheck() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out]).status, 0)
        let failure = "api-usage: \(out) does not list the apps and commits that \(tree.root)/PINS.json pins\n"
        let missing = Self.expected.split(separator: "\n", omittingEmptySubsequences: false).filter { !$0.hasPrefix("| beta |") }.joined(separator: "\n")
        XCTAssertNotEqual(missing, Self.expected)
        let moved = Self.expected.replacingOccurrences(of: Tree.commit(0), with: Tree.commit(5))
        XCTAssertNotEqual(moved, Self.expected)
        for secret in [[], ["hidden"]] {
            try tree.pin(["beta", "alpha"], secret: secret)
            for text in [missing, moved] {
                try tree.write("out.md", text)
                let result = run(["--apps", tree.root, "--check", out])
                XCTAssertEqual(result.status, 1, "\(secret)")
                XCTAssertEqual(result.diagnostics, failure, "\(secret)")
            }
        }
    }

    func testWithOnlyThePrivateCloneTheCheckComparesThePinsAlone() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out]).status, 0)
        let bare = try Tree()
        try bare.pin(["beta", "alpha"], secret: ["hidden"])
        try bare.write("hidden/src/Secret.swift", "")
        let result = run(["--apps", bare.root, "--check", out])
        XCTAssertEqual(result.status, 0)
        XCTAssertEqual(result.output,
                       "api-usage: \(out) lists the 2 apps and commits of \(bare.root)/PINS.json; no clone is under \(bare.root), so the counts were not compared\n")
    }

    func testWithoutAnyCloneTheCheckComparesThePinsAloneAndSaysSo() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out]).status, 0)
        let bare = try Tree()
        try bare.pin(["beta", "alpha"])
        try bare.write("alpha/scenario.json", "{}")
        let pinsOnly = run(["--apps", bare.root, "--check", out])
        XCTAssertEqual(pinsOnly.status, 0)
        XCTAssertEqual(pinsOnly.output,
                       "api-usage: \(out) lists the 2 apps and commits of \(bare.root)/PINS.json; no clone is under \(bare.root), so the counts were not compared\n")
        XCTAssertEqual(pinsOnly.diagnostics, "")
        try bare.pin(["alpha", "beta"])
        XCTAssertEqual(run(["--apps", bare.root, "--check", out]).status, 1)
        try bare.pin(["beta", "alpha"])
        try bare.write("alpha/src/A.swift", "import UIKit\nclass A { @objc func go() { _ = #selector(go); view.layoutIfNeeded(); _ = UIColor.red } }\n")
        let partial = run(["--apps", bare.root, "--check", out])
        XCTAssertEqual(partial.status, 5)
        XCTAssertEqual(partial.diagnostics, "api-usage: the app beta has no source directory \(bare.root)/beta/src that can be examined\n")
        XCTAssertEqual(run(["--apps", bare.root, "--out", bare.root + "/new.md"]).status, 5)
        XCTAssertFalse(FileManager.default.fileExists(atPath: bare.root + "/new.md"))
    }

    func testACheckedFileWithoutTheAppsTableIsStatusFive() throws {
        let tree = try twoApps()
        func checked(_ text: String) throws -> (status: Int32, output: String, diagnostics: String) {
            try tree.write("doc.md", text)
            return run(["--apps", tree.root, "--check", tree.root + "/doc.md"])
        }
        XCTAssertEqual(try checked(Self.expected).status, 0)
        let table = "api-usage: \(tree.root)/doc.md has no Apps table as this tool writes it\n"
        for text in ["", "# API usage\n", "## Apps\n", Self.expected.replacingOccurrences(of: "| **Total** |", with: "| Sum |"),
                     Self.expected.replacingOccurrences(of: "## Apps", with: "## The apps"),
                     String(Self.expected.prefix(while: { $0 != "*" }))] {
            let result = try checked(text)
            XCTAssertEqual(result.status, 5, text)
            XCTAssertEqual(result.diagnostics, table, text)
        }
        try tree.write("latin.md", Data([0x23, 0xff, 0x0a]))
        XCTAssertEqual(run(["--apps", tree.root, "--check", tree.root + "/latin.md"]).status, 5)
        try FileManager.default.createSymbolicLink(atPath: tree.root + "/link.md", withDestinationPath: "doc.md")
        let link = run(["--apps", tree.root, "--check", tree.root + "/link.md"])
        XCTAssertEqual(link.status, 5)
        XCTAssertEqual(link.diagnostics, "api-usage: \(tree.root)/link.md is not a regular file that can be read\n")
    }

    func testThePinsMayLieElsewhereAndRemovedAppsAreNamed() throws {
        let tree = try twoApps()
        let other = try Tree()
        try other.pin(["beta", "alpha"], removed: ["old"])
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--pins", other.root + "/PINS.json", "--out", out]).status, 0)
        let line = "| **Total** | | 2 | 1 | 1 | 0 | 1 | 0 | 1 | 1 | 0 | 0 |\n\nRemoved from the targets and not tallied (`docs/known-gaps.md` says why): `old`.\n\n## Imports\n"
        let text = try String(contentsOfFile: out, encoding: .utf8)
        XCTAssertEqual(text.replacingOccurrences(of: line, with: "| **Total** | | 2 | 1 | 1 | 0 | 1 | 0 | 1 | 1 | 0 | 0 |\n\n## Imports\n"), Self.expected)
        XCTAssertEqual(run(["--apps", tree.root, "--pins", other.root + "/PINS.json", "--check", out]).status, 0)
        XCTAssertEqual(run(["--apps", tree.root, "--check", out]).status, 1)
        let missing = run(["--apps", tree.root, "--pins", other.root + "/none.json", "--out", out])
        XCTAssertEqual(missing.status, 5)
        XCTAssertEqual(missing.diagnostics, "api-usage: the list of pins \(other.root)/none.json is not a regular file of at most 1048576 bytes that can be read\n")
    }

    func testTopLimitsTheTablesAndSaysSo() throws {
        let tree = try twoApps()
        let out = tree.root + "/out.md"
        XCTAssertEqual(run(["--apps", tree.root, "--out", out, "--top", "1"]).status, 0)
        let text = try String(contentsOfFile: out, encoding: .utf8)
        XCTAssertTrue(text.contains("\nThe 1 most referenced of 2 members.\n"))
        XCTAssertTrue(text.contains("| `UIColor.red` | 2 | 2 | 0 |\n\n## Swift files not tallied"))
    }

    func testJsonHoldsEveryCount() throws {
        let tree = try twoApps()
        let json = tree.root + "/out.json"
        XCTAssertEqual(run(["--apps", tree.root, "--out", tree.root + "/out.md", "--json", json]).status, 0)
        let document = try XCTUnwrap(JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: json))) as? [String: Any])
        XCTAssertEqual(document["version"] as? Int, 1)
        XCTAssertEqual(document["removed"] as? [String], [])
        let apps = try XCTUnwrap(document["apps"] as? [[String: Any]])
        XCTAssertEqual(apps.map { $0["name"] as? String }, ["alpha", "beta"])
        XCTAssertEqual(apps.map { $0["commit"] as? String }, [Tree.commit(1), Tree.commit(0)])
        XCTAssertEqual(apps[0]["members"] as? [String: Int], ["UIColor.red": 1, ".layoutIfNeeded()": 1])
        XCTAssertEqual(apps[0]["types"] as? [String: Int], ["UIColor": 1])
        XCTAssertEqual(apps[0]["imports"] as? [String: Int], ["UIKit": 1])
        XCTAssertEqual(apps[0]["objcAttributes"] as? Int, 1)
        XCTAssertEqual(apps[0]["selectors"] as? Int, 1)
        XCTAssertEqual(apps[0]["objcSources"] as? Int, 1)
        XCTAssertEqual(apps[1]["declaredMembers"] as? [String], [".layoutIfNeeded"])
        XCTAssertEqual(apps[1]["ifOSiOS"] as? Int, 1)
        XCTAssertEqual((apps[1]["untallied"] as? [[String: String]]), [["path": "Bad.swift", "reason": "syntax errors"]])
    }

    func testWrongCommandLines() throws {
        for arguments in [["--bogus"], ["--apps"], ["--apps", "a", "--apps", "b"], ["--out", "a", "--check", "b"], ["--json", "a", "--check", "b"],
                          ["--top", "0"], ["--top", "100001"], ["--top", "1e3"], ["--top", "-1"], ["--top", "nan"], ["--out", ""], ["--pins"],
                          ["--top", "99999999999999999999"], ["--help", "--top", "1"]] {
            let result = run(arguments)
            XCTAssertEqual(result.status, 2, "\(arguments)")
            XCTAssertTrue(result.diagnostics.hasSuffix(Command.help), "\(arguments)")
        }
        let help = run(["--help"])
        XCTAssertEqual(help.status, 0)
        XCTAssertEqual(help.output, Command.help)
    }

    func testAMissingInputOrAnUnwritableOutputIsStatusFive() throws {
        let tree = try twoApps()
        let missing = run(["--apps", tree.root + "/none", "--out", tree.root + "/out.md"])
        XCTAssertEqual(missing.status, 5)
        XCTAssertFalse(FileManager.default.fileExists(atPath: tree.root + "/out.md"))
        let unwritable = run(["--apps", tree.root, "--out", tree.root + "/no/such/out.md"])
        XCTAssertEqual(unwritable.status, 5)
        XCTAssertEqual(unwritable.diagnostics.split(separator: "\n").last.map(String.init),
                       "api-usage: \(tree.root)/no/such/out.md cannot be written (the file could not be created)")
    }

    func testCodeSpansEscapeWhatWouldBreakATable() {
        XCTAssertEqual(Report.code("a|b`c\nd\\"), "`a\\u{7c}b\\u{60}c\\u{a}d\\u{5c}`")
    }
}
