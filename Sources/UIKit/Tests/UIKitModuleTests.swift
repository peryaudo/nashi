// SPDX-License-Identifier: Apache-2.0

// Tests of the module UIKit as Sources/UIKit/build-module builds it for the Nashi target, beside
// the modules Sources/ObjCRuntime/build-frameworks makes with the compilers toolchain/build kept.
// The fixtures use the checkout build when available, with the flags in its flags.json files.
// A machine without Nashi's toolchain fails these tests: nothing is skipped.
//
// What is held: `canImport(UIKit)` is true and `import UIKit` resolves exactly when the module is
// on the search path, acceptance test 4 of toolchain/acceptance passes with it and fails without
// it, each public declaration has an API inventory entry, the UIColor area declares all its
// documented symbols, and the tool refuses what it cannot build from.

import Foundation
import XCTest

/// The hang limit of a compiled test program. It only ends a program that hangs: 20 seconds ended
/// one that was still running on a fully loaded machine.
let hungProgramSeconds = 300

/// A test program's connection to the request server of its own application, which opens
/// `requests.sock` on the main thread and may do so after the asking thread runs. As
/// `session_request` in `nashi` does, only absence and refusal are tried again. The bound leaves
/// the program time to say what it waited for before its hang limit ends it.
let sessionConnection = """
    func connectSession(_ descriptor: Int32, seconds: Int = \(hungProgramSeconds / 2),
                        retried: (Int32) -> Void = { _ in }) -> Int32 {
        let client = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0)
        precondition(client >= 0)
        var address = sockaddr_un()
        address.sun_family = sa_family_t(AF_UNIX)
        withUnsafeMutableBytes(of: &address.sun_path) {
            $0.copyBytes(from: "/proc/self/fd/\\(descriptor)/requests.sock".utf8)
        }
        let deadline = DispatchTime.now() + .seconds(seconds)
        while true {
            let connected = withUnsafePointer(to: &address) {
                $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                    connect(client, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
                }
            }
            if connected == 0 { return client }
            let error = errno
            precondition(error == ENOENT || error == ECONNREFUSED, "connect: errno \\(error)")
            precondition(DispatchTime.now() < deadline, "no request server: errno \\(error)")
            retried(error)
            usleep(20_000)
        }
    }
    """

private let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
    .deletingLastPathComponent().deletingLastPathComponent()
private let moduleTool = repository.appendingPathComponent("Sources/UIKit/build-module").path
private let acceptanceRunner = repository.appendingPathComponent("toolchain/acceptance/run").path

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
        struct Location: Decodable {
            var uri: String
        }

        var location: Location?
        var pathComponents: [String]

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
    let frameworks: URL
    let baseFrameworks: URL
    let module: URL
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
            let frameworks: URL
            let baseFrameworks: URL
            let module: URL
            if let output = try TargetTestBuild.existing("UIKit", in: repository) {
                guard let below = try TargetTestBuild.existing("QuartzCore", in: repository) else {
                    throw TestFailure(description: "the UIKit build at \(output.path) has no sibling QuartzCore build")
                }
                frameworks = below
                guard let base = try TargetTestBuild.existing("frameworks", in: repository) else {
                    throw TestFailure(description: "the QuartzCore build has no sibling frameworks build")
                }
                baseFrameworks = base
                module = output
            } else {
                baseFrameworks = try TargetTestBuild.frameworks(in: repository, scratch: work)
                frameworks = work.appendingPathComponent("QuartzCore")
                try TargetTestBuild.build([moduleTool, "--frameworks", baseFrameworks.path, "--out", frameworks.path, "--module", "QuartzCore"])
                module = work.appendingPathComponent("UIKit")
                try TargetTestBuild.build([moduleTool, "--frameworks", frameworks.path, "--out", module.path])
            }
            return .success(ModuleBuild(directory: work, frameworks: frameworks, baseFrameworks: baseFrameworks, module: module,
                                        below: try Flags.read(frameworks), flags: try Flags.read(module)))
        } catch {
            return .failure(TestFailure(description: "the module builds could not be loaded: \(error)"))
        }
    }()

    static func made() throws -> ModuleBuild {
        try shared.get()
    }

    private init(directory: URL, frameworks: URL, baseFrameworks: URL, module: URL, below: Flags, flags: Flags) {
        self.directory = directory
        self.frameworks = frameworks
        self.baseFrameworks = baseFrameworks
        self.module = module
        self.below = below
        self.flags = flags
    }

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
    func compile(_ text: String, name: String, with flags: Flags, parseAsLibrary: Bool = false) throws -> (ended: Ended, program: URL) {
        let work = try fresh(name)
        let source = work.appendingPathComponent("main.swift"), program = work.appendingPathComponent("program")
        try text.write(to: source, atomically: true, encoding: .utf8)
        let mode = parseAsLibrary ? ["-parse-as-library"] : []
        let ended = try execute([flags.swiftc, "-target", flags.triple] + mode + flags.swiftc_flags + [source.path] + flags.link_flags + ["-o", program.path], in: work)
        return (ended, program)
    }

    /// Runs the acceptance tests of M2 with `flags`; the runner's lines and how it ended.
    func acceptance(with flags: Flags) throws -> (lines: [String], ended: Ended) {
        var command = [acceptanceRunner, "--toolchain", baseFrameworks.appendingPathComponent("toolchain").path, "--target", flags.triple]
        command += flags.swiftc_flags.map { "--swiftc-flag=" + $0 }
        command += flags.clang_flags.map { "--clang-flag=" + $0 }
        command += flags.link_flags.map { "--link-flag=" + $0 }
        let ended = try executeAcceptance(command)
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
        let ended = try execute([moduleTool, "--frameworks", (given ?? frameworks).path, "--out", out.path,
                                 "--sources", directory.path, "--timeout", String(hungBuildSeconds)])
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
        let ran = try execute([with.program.path])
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
        let ran = try execute([without.program.path])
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

    func testImportImageIOResolvesOnTarget() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile("import ImageIO\n", name: "import-imageio", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        XCTAssertTrue(try execute([compiled.program.path]).silentSuccess)
    }

    func testFirstAppFrameworkImportsResolveOnTarget() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        for module in ["SwiftUI", "SwiftData", "UserNotifications", "CoreText"] {
            let compiled = try build.compile("import \(module)\n", name: "import-\(module)", with: flags)
            XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
            let ran = try execute([compiled.program.path])
            XCTAssertTrue(ran.silentSuccess, ran.everything)
        }
    }

    func testFirstAppMacrosExpandAndCompileOnTarget() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-swift-version", "6"]
        let source = #"""
            import Foundation
            import SwiftData
            import SwiftUI

            enum DBModel {}

            extension DBModel {
                @Model final class Country {
                    @Attribute(.unique) var code: String
                    @Relationship(inverse: \Region.countries) var regions: [Region] = []
                    @Relationship(inverse: \Language.countries) var languages: [Language] = []
                    var names: [String: String?] = [:]
                    var website: URL?
                    @Transient var cachedName: String? = nil
                    @Transient var previousName: String? = nil
                    @Transient var edits = 0
                    var name = "" {
                        willSet { previousName = name }
                        didSet { edits += 1 }
                    }
                    var displayName: String { name }
                    var displayCode: String { get { code } }
                    init(code: String) { self.code = code }
                }

                @Model final class Region {
                    var name: String
                    var countries: [Country]?
                    @Relationship(inverse: \Language.regions) var languages: [Language] = []
                    init(name: String) { self.name = name }
                }

                @Model final class Language {
                    var code: String
                    var countries: [Country]?
                    var regions: [Region]?
                    init(code: String) { self.code = code }
                }
            }

            @ModelActor final actor CountryStore {
                func context() -> ModelContext { modelContext }
            }

            final class CallbackCount: @unchecked Sendable {
                private let lock = NSLock()
                private var count = 0
                func increment() { lock.withLock { count += 1 } }
                var value: Int { lock.withLock { count } }
            }

            func requireModel<T: PersistentModel>(_ model: T) -> T { model }
            func requireActor<T: ModelActor>(_ actor: T) -> T { actor }
            func createStore(_ container: ModelContainer) -> CountryStore {
                let actor = requireActor(CountryStore(modelContainer: container))
                _ = container.configurations
                return actor
            }
            func identity(_ model: DBModel.Country) -> PersistentIdentifier { model.id }

            #Preview("Countries") { fatalError("a preview body ran") }
            #Preview(traits: .fixedLayout(width: 120, height: 80)) { EmptyView() }

            let _: Never.Type = EmptyView.Body.self
            let _: Never.Type = Never.Body.self

            let _: PersistentIdentifier.Type = DBModel.Country.ID.self
            let country = requireModel(DBModel.Country(code: "FR"))
            if CommandLine.arguments.contains("identity") {
                let identifier = identity(country)
                precondition(identifier == country.persistentModelID)
                precondition(identifier == identity(country))
                let other = requireModel(DBModel.Country(code: "DE"))
                precondition(identifier != identity(other))
                print("identity verified")
            }
            let region = requireModel(DBModel.Region(name: "Europe"))
            let language = requireModel(DBModel.Language(code: "fr"))
            country.regions.append(region)
            country.languages.append(language)
            region.countries = [country]
            region.languages.append(language)
            language.countries = [country]
            language.regions = [region]
            country.names = ["en": "France", "fr": nil]
            country.website = URL(string: "https://example.com")
            country.cachedName = "France"
            precondition(country.regions.first === region && region.countries?.first === country)
            precondition(country.languages.first === language && language.countries?.first === country)
            precondition(region.languages.first === language && language.regions?.first === region)
            precondition(country.names.count == 2 && country.website != nil)
            precondition(country.cachedName == "France")

            let callbacks = CallbackCount()
            withObservationTracking {
                _ = country.name
            } onChange: {
                callbacks.increment()
            }
            country.name = "France"
            precondition(callbacks.value == 1)
            precondition(country.previousName == nil && country.edits == 0)
            precondition(country.displayName == "France" && country.displayCode == "FR")
            print("macros expanded")
            """#
        let compiled = try build.compile(source, name: "first-app-macros", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        guard compiled.ended.silentSuccess else { return }
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled)
        XCTAssertEqual(ran.output, "macros expanded\n")
        XCTAssertEqual(ran.errors, "")

        let identity = try execute([compiled.program.path, "identity"])
        XCTAssertEqual(identity.status, 0, identity.everything)
        XCTAssertFalse(identity.signalled)
        XCTAssertEqual(identity.output, "identity verified\nmacros expanded\n")
        XCTAssertEqual(identity.errors, "")
    }

    func testImportCoreFoundationShowsTheTypeNamesOnTarget() throws {
        let build = try ModuleBuild.made()
        let source = """
            import CoreFoundation
            let _: CFString.Type = CFString.self
            let _: CFData.Type = CFData.self
            let _: CFURL.Type = CFURL.self
            let _: CFDictionary.Type = CFDictionary.self
            let _: CFTypeID.Type = CFTypeID.self
            let _: CFIndex.Type = CFIndex.self

            """
        let compiled = try build.compile(source, name: "import-corefoundation", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        XCTAssertTrue(try execute([compiled.program.path]).silentSuccess)
    }

    func testCoreFoundationTypeNamesAreUnambiguousBesideTheOtherFrameworks() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let imports = ["CoreFoundation", "CoreGraphics", "CoreText", "ImageIO", "Foundation", "UIKit"]
        let source = imports.map { "import \($0)\n" }.joined() + """
            let _: CFTypeID = UInt(0)
            let _: CFIndex = Int(0)

            """
        let compiled = try build.compile(source, name: "import-corefoundation-beside", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
    }

    func testImportImageIOAloneStillShowsCFTypeID() throws {
        let build = try ModuleBuild.made()
        let compiled = try build.compile("import ImageIO\nlet _: CFTypeID = CGImageSourceGetTypeID()\n",
                                         name: "imageio-typeid", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
    }

    func testUIKitReexportsQuartzCoreAndFoundation() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            let _: CATransform3D.Type = CATransform3D.self
            let _: NSObject.Type = NSObject.self
            """
        let compiled = try build.compile(source, name: "reexports", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        XCTAssertTrue(try execute([compiled.program.path]).silentSuccess)
    }

    func testLayerRenderComposesTransformedClippedSubtreeAsGroup() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            let ctx = CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8,
                                bytesPerRow: 128, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            let root = CALayer()
            root.bounds = CGRect(x: 0, y: 0, width: 32, height: 32)
            root.backgroundColor = CGColor(srgbRed: 1, green: 1, blue: 1, alpha: 1)
            let parent = CALayer()
            parent.bounds = CGRect(x: 4, y: 6, width: 8, height: 8)
            parent.anchorPoint = .zero
            parent.position = CGPoint(x: 8, y: 8)
            parent.setAffineTransform(CGAffineTransform(scaleX: 2, y: 1))
            parent.backgroundColor = CGColor(srgbRed: 1, green: 0, blue: 0, alpha: 1)
            parent.opacity = 0.5
            parent.masksToBounds = true
            root.addSublayer(parent)
            let child = CALayer()
            child.frame = CGRect(x: 8, y: 6, width: 8, height: 8)
            child.backgroundColor = CGColor(srgbRed: 0, green: 0, blue: 1, alpha: 1)
            parent.addSublayer(child)
            let hidden = CALayer()
            hidden.frame = root.bounds
            hidden.backgroundColor = CGColor(srgbRed: 0, green: 1, blue: 0, alpha: 1)
            hidden.isHidden = true
            root.addSublayer(hidden)
            ctx.translateBy(x: 0, y: 32)
            ctx.scaleBy(x: 1, y: -1)
            let before = ctx.ctm
            root.render(in: ctx)
            precondition(ctx.ctm == before)
            let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
            func expect(_ x: Int, _ y: Int, _ rgba: [Int]) {
                for channel in 0..<4 {
                    precondition(abs(Int(bytes[y * ctx.bytesPerRow + x * 4 + channel]) - rgba[channel]) <= 2)
                }
            }
            expect(10, 10, [255, 127, 127, 255])
            expect(20, 10, [127, 127, 255, 255])
            expect(26, 10, [255, 255, 255, 255])
            expect(10, 20, [255, 255, 255, 255])
            for opacity in [Float(-0.5), -.infinity, .nan] {
                ctx.clear(root.bounds)
                root.opacity = opacity
                root.render(in: ctx)
                expect(10, 10, [0, 0, 0, 0])
            }
            for opacity in [Float(1.5), .infinity] {
                ctx.clear(root.bounds)
                root.opacity = opacity
                root.render(in: ctx)
                expect(20, 10, [127, 127, 255, 255])
            }
            """
        let compiled = try build.compile(source, name: "layer-render", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testLabelTextColorAndViewTraitCollection() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            @MainActor func check() {
            let label = UILabel()
            precondition(label.backgroundColor == UIColor.clear && UIView().backgroundColor == nil)
            precondition(label.textColor === UIColor.label)
            label.textColor = .systemRed
            precondition(label.textColor === UIColor.systemRed)
            label.textColor = nil
            precondition(label.textColor === UIColor.label)

            let parent = UIView()
            parent.addSubview(label)
            precondition(label.traitCollection.userInterfaceStyle == .light)
            parent.overrideUserInterfaceStyle = .dark
            precondition(label.traitCollection.userInterfaceStyle == .dark)
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "label-color-traits", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ran = try execute(["/usr/bin/env",
                               "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                               "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                               compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // docs/spec/UIKit/UIView.md, "Appearance changes".
    func testStyleChangeOutsideAWindowIsDeliveredOnEntering() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            final class Watched: UIView {
                var tints = 0, draws: [UIUserInterfaceStyle] = []
                override func tintColorDidChange() { super.tintColorDidChange(); tints += 1 }
                override func draw(_ rect: CGRect) { draws.append(traitCollection.userInterfaceStyle) }
            }
            @MainActor func check() {
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.makeKeyAndVisible()
                let view = Watched(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
                func enter(_ parent: UIView, _ added: UIView, _ expected: UIUserInterfaceStyle, _ message: String) {
                    view.tints = 0
                    view.draws = []
                    parent.addSubview(added)
                    view.layer.displayIfNeeded()
                    precondition(view.tints == 1, "\\(message): \\(view.tints) tint calls")
                    precondition(view.draws.last == expected, "\\(message): drawn \\(view.draws.map(\\.rawValue))")
                }
                window.addSubview(view)
                view.layer.displayIfNeeded()
                precondition(view.draws.last == .light, "first drawing")

                view.removeFromSuperview()
                view.overrideUserInterfaceStyle = .dark
                enter(window, view, .dark, "own override set outside a window")

                view.removeFromSuperview()
                view.overrideUserInterfaceStyle = .unspecified
                let container = UIView(frame: window.bounds)
                container.addSubview(view)
                enter(window, container, .light, "inside a detached container")

                let dark = UIView(frame: window.bounds)
                dark.overrideUserInterfaceStyle = .dark
                window.addSubview(dark)
                view.removeFromSuperview()
                enter(dark, view, .dark, "under a dark parent")
                view.removeFromSuperview()
                enter(window, view, .light, "back from a dark parent")
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "style-on-entering", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testTextFieldDrawsItsContentBorderAndInsertionPoint() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            struct Ink { var xs: [Int] = [], ys: [Int] = [] }
            // The pixels of a 100 by 40 field, row 0 at the top, that the test accepts.
            @MainActor func ink(_ field: UITextField, _ wanted: (Int, Int, Int, Int) -> Bool) -> Ink {
                field.layoutIfNeeded()
                let context = CGContext(data: nil, width: 100, height: 40, bitsPerComponent: 8, bytesPerRow: 400,
                                        space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: 40)
                context.scaleBy(x: 1, y: -1)
                field.layer.render(in: context)
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                var found = Ink()
                for y in 0..<40 {
                    for x in 0..<100 {
                        let at = y * 400 + x * 4
                        if wanted(Int(bytes[at]), Int(bytes[at + 1]), Int(bytes[at + 2]), Int(bytes[at + 3])) {
                            found.xs.append(x)
                            found.ys.append(y)
                        }
                    }
                }
                return found
            }
            func red(_ r: Int, _ g: Int, _ b: Int, _ a: Int) -> Bool { r > 100 && g < 40 && b < 40 }
            func green(_ r: Int, _ g: Int, _ b: Int, _ a: Int) -> Bool { g > 200 && r < 40 && b < 40 }
            func painted(_ r: Int, _ g: Int, _ b: Int, _ a: Int) -> Bool { a > 0 }
            func height(_ ink: Ink) -> Int { ink.ys.max()! - ink.ys.min()! + 1 }
            final class RightHalf: UITextField {
                override func textRect(forBounds bounds: CGRect) -> CGRect {
                    CGRect(x: bounds.midX, y: bounds.minY, width: bounds.width / 2, height: bounds.height)
                }
            }
            @MainActor func check() {
                let frame = CGRect(x: 0, y: 0, width: 100, height: 40)
                let field = UITextField(frame: frame)
                precondition(ink(field, painted).xs.isEmpty)
                precondition((field.layer.sublayers ?? []).isEmpty)

                field.textColor = .red
                field.text = "HH"
                let left = ink(field, red)
                precondition(!left.xs.isEmpty && left.xs.max()! < 40, "left \\(left.xs.max() ?? -1)")
                precondition(left.ys.min()! >= 8 && left.ys.max()! <= 31)
                field.textAlignment = .right
                let right = ink(field, red)
                precondition(!right.xs.isEmpty && right.xs.min()! > 60)
                field.textAlignment = .center
                let center = ink(field, red)
                precondition(center.xs.min()! > left.xs.max()! - 10 && center.xs.max()! < right.xs.min()! + 10)
                field.textAlignment = .left
                field.font = UIFont.systemFont(ofSize: 30)
                precondition(height(ink(field, red)) > height(left) + 5)
                field.font = nil
                precondition(height(ink(field, red)) == height(left))
                field.isSecureTextEntry = true
                let dots = ink(field, red)
                precondition(!dots.xs.isEmpty && height(dots) < height(left) * 2 / 3, "dots \\(height(dots))")
                // At 17 points a dot is 22 pixels wide and high at three pixels a point, and the next one
                // begins 31 pixels on (UIKit/TextInput/look_secure_dots_17).
                let close = CGContext(data: nil, width: 300, height: 120, bitsPerComponent: 8, bytesPerRow: 1200,
                                      space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                close.translateBy(x: 0, y: 120)
                close.scaleBy(x: 3, y: -3)
                field.layer.render(in: close)
                let fineDots = close.data!.assumingMemoryBound(to: UInt8.self)
                func solid(_ x: Int, _ y: Int) -> Bool { fineDots[y * 1200 + x * 4 + 3] > 127 }
                let columns = (0..<300).filter { x in (0..<120).contains { solid(x, $0) } }
                let rows = (0..<120).filter { y in (0..<300).contains { solid($0, y) } }
                let starts = columns.filter { !columns.contains($0 - 1) }
                precondition(starts.count == 2 && (30...32).contains(starts[1] - starts[0]), "starts \\(starts)")
                precondition((42...44).contains(columns.count) && (21...23).contains(rows.count),
                             "dot size \\(columns.count) \\(rows.count)")
                // The dots are in the layer's rendering and left out of the hierarchy's drawing, which
                // keeps the text of a field that shows it.
                func hierarchyPaints() -> Bool {
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 1
                    let image = UIGraphicsImageRenderer(size: frame.size, format: format).image { _ in
                        _ = field.drawHierarchy(in: frame, afterScreenUpdates: true)
                    }
                    let copy = CGContext(data: nil, width: 100, height: 40, bitsPerComponent: 8, bytesPerRow: 400,
                                         space: CGColorSpaceCreateDeviceRGB(),
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    copy.draw(image.cgImage!, in: frame)
                    let bytes = copy.data!.assumingMemoryBound(to: UInt8.self)
                    return (0..<4000).contains { red(Int(bytes[$0 * 4]), Int(bytes[$0 * 4 + 1]), Int(bytes[$0 * 4 + 2]), 0) }
                }
                precondition(!hierarchyPaints(), "dots in the hierarchy's drawing")
                precondition(!ink(field, red).xs.isEmpty, "dots gone after the hierarchy's drawing")
                // An emptied field that draws nothing at all shows its dots again with its next text.
                field.text = ""
                precondition(ink(field, painted).xs.isEmpty, "something left in an emptied field")
                field.text = "xyz"
                precondition(!ink(field, red).xs.isEmpty, "no dots after an emptied field")
                field.text = "HH"
                field.isSecureTextEntry = false
                field.layoutIfNeeded()
                precondition(hierarchyPaints(), "text left out")

                field.text = ""
                field.placeholder = "HH"
                let prompt = ink(field, painted)
                precondition(!prompt.xs.isEmpty && ink(field, red).xs.isEmpty)
                field.text = "H"
                precondition(ink(field, red).xs.count > 0 && ink(field, painted).xs.max()! < prompt.xs.max()!)
                field.placeholder = nil

                // A text longer than the field stays inside it.
                field.text = String(repeating: "H", count: 40)
                precondition(ink(field, red).xs.max()! >= 85)

                let narrowed = RightHalf(frame: frame)
                narrowed.textColor = .red
                narrowed.text = "HH"
                precondition(ink(narrowed, red).xs.min()! >= 50)

                let rounded = UITextField(frame: frame)
                rounded.borderStyle = .roundedRect
                let shape = ink(rounded, painted)
                precondition(!zip(shape.xs, shape.ys).contains { $0 == (0, 0) }, "square corner")
                precondition(!ink(rounded, { r, g, b, a in a == 255 && r == 255 && g == 255 && b == 255 }).xs.isEmpty)
                let edge = ink(rounded, { r, g, b, a in a == 255 && r > 190 && r < 230 })
                precondition(zip(edge.xs, edge.ys).contains { $0 == (50, 0) })
                // The border's line is one pixel of the screen: at the screen's scale the next row is the inside.
                let scale = Int(UIScreen.main.scale)
                let fine = CGContext(data: nil, width: 100 * scale, height: 40 * scale, bitsPerComponent: 8,
                                     bytesPerRow: 400 * scale, space: CGColorSpaceCreateDeviceRGB(),
                                     bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                fine.translateBy(x: 0, y: CGFloat(40 * scale))
                fine.scaleBy(x: CGFloat(scale), y: -CGFloat(scale))
                rounded.layer.render(in: fine)
                let pixels = fine.data!.assumingMemoryBound(to: UInt8.self)
                func gray(_ row: Int) -> UInt8 { pixels[row * 400 * scale + 50 * scale * 4] }
                precondition(scale > 1 && gray(0) < 230 && gray(1) == 255 && gray(40 * scale - 2) == 255
                                 && gray(40 * scale - 1) < 230, "line \\(gray(0)) \\(gray(1))")
                precondition(gray(0) == 204 && gray(40 * scale / 2) == 255, "enabled \\(gray(0))")
                rounded.isEnabled = false
                rounded.layoutIfNeeded()
                fine.clear(CGRect(x: 0, y: 0, width: 100, height: 40))
                rounded.layer.render(in: fine)
                precondition(gray(0) == 207 && gray(40 * scale / 2) == 250, "disabled \\(gray(0)) \\(gray(40 * scale / 2))")
                rounded.isEnabled = true
                for style in [UITextField.BorderStyle.line, .bezel] {
                    rounded.borderStyle = style
                    let framed = ink(rounded, painted)
                    precondition(zip(framed.xs, framed.ys).contains { $0 == (0, 0) })
                    precondition(!zip(framed.xs, framed.ys).contains { $0 == (50, 20) })
                }
                rounded.borderStyle = .none
                precondition(ink(rounded, painted).xs.isEmpty)

                rounded.textColor = .red
                rounded.text = String(repeating: "H", count: 40)
                for style in [UITextField.BorderStyle.line, .bezel, .roundedRect] {
                    rounded.borderStyle = style
                    let inside = ink(rounded, red)
                    let side = style == .line ? 2 : 7
                    precondition(!inside.xs.isEmpty && inside.xs.min()! >= side && inside.xs.max()! < 100 - side)
                }

                let window = UIWindow(frame: frame)
                let focused = UITextField(frame: frame)
                focused.tintColor = .green
                focused.textColor = .red
                window.addSubview(focused)
                window.makeKeyAndVisible()
                precondition(ink(focused, green).xs.isEmpty)
                precondition(focused.becomeFirstResponder())
                let start = ink(focused, green)
                precondition(!start.xs.isEmpty && start.xs.max()! <= 2 && height(start) >= 14)
                focused.insertText("HH")
                let after = ink(focused, green)
                precondition(!after.xs.isEmpty && after.xs.min()! >= ink(focused, red).xs.max()!)
                focused.deleteBackward()
                precondition(ink(focused, green).xs.min()! < after.xs.min()!)
                focused.tintColor = .red
                precondition(ink(focused, green).xs.isEmpty)
                focused.tintColor = .green
                focused.text = String(repeating: "H", count: 40)
                precondition(!ink(focused, green).xs.isEmpty)

                // The editing overlay is a subview. The raster backing still takes no subview index.
                precondition(focused.subviews.count == 1)
                let editing = focused.subviews[0]
                let first = UIView(), second = UIView(), third = UIView()
                focused.addSubview(first)
                focused.insertSubview(second, at: 2)
                focused.insertSubview(third, at: 0)
                precondition(focused.subviews == [third, editing, first, second])
                focused.exchangeSubview(at: 0, withSubviewAt: 3)
                precondition(focused.subviews == [second, editing, first, third])

                precondition(focused.resignFirstResponder())
                precondition(ink(focused, green).xs.isEmpty)
                precondition(focused.subviews == [second, editing, first, third])
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "text-field-drawing", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ran = try execute(["/usr/bin/env",
                               "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                               "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                               compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testFontMetricsNonFiniteInputsAndTheTrapOnScalingAgain() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            @MainActor func check() {
            let metrics = UIFontMetrics.default
            let traits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
            precondition(metrics.scaledValue(for: .nan, compatibleWith: traits).isNaN)
            precondition(metrics.scaledValue(for: .infinity, compatibleWith: traits) == .infinity)
            precondition(metrics.scaledValue(for: -.infinity, compatibleWith: traits) == -.infinity)
            let base = UIFont.systemFont(ofSize: 17)
            for maximum in [CGFloat.nan, .infinity, -.infinity, 0] {
                let font = metrics.scaledFont(for: base, maximumPointSize: maximum, compatibleWith: traits)
                precondition(font.pointSize == 48, "\\(maximum) \\(font.pointSize)")
            }
            print("scaled once")
            fflush(stdout)
            _ = metrics.scaledFont(for: metrics.scaledFont(for: base))
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "font-metrics-inputs", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        guard compiled.ended.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ran = try execute(["/usr/bin/env",
                               "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                               "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                               compiled.program.path])
        XCTAssertTrue(ran.signalled, ran.everything)
        XCTAssertTrue(ran.everything.contains("scaled once"), ran.everything)
        XCTAssertTrue(ran.everything.contains("a font returned by UIFontMetrics was scaled again"), ran.everything)
    }

    func testJapaneseSystemTextIsTrackedAndTextInAFontByNameKeepsTheFullEm() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import CoreText
            func width(_ text: String, _ font: UIFont) -> CGFloat { (text as NSString).size(withAttributes: [.font: font]).width }
            func check(_ text: String, _ size: CGFloat, _ ems: CGFloat, weight: UIFont.Weight = .regular) {
                let measured = width(text, UIFont.systemFont(ofSize: size, weight: weight))
                precondition(abs(measured - ems * size) < 0.001, "\\(text) at \\(size): \\(measured)")
            }
            @MainActor func run() {
                // A base of each class plus the tracking of the size: 0, -1, -3, -4 (20.1), -6 and -18.
                check("\u{3042}", 10, 2070.0 / 2179)
                check("\u{30A2}", 12, 2069.0 / 2179, weight: .bold)
                check("\u{6771}", 17, 1019.0 / 1028)
                check("\u{6771}", 20, 1019.0 / 1064)
                check("\u{6771}", 20.1, 1018.0 / 1064)
                check("\u{300C}", 21, 1016.0 / 1064)
                check("\u{FF71}", 60, 1028.0 / 2179)
                check("\u{FF61}", 17, 519.0 / 1028)
                // Past the recorded sizes the tracking of the last one stays.
                check("\u{3042}", 8, 2070.0 / 2179)
                check("\u{3042}", 100, 2052.0 / 2179)
                let system = UIFont.systemFont(ofSize: 17)
                precondition(abs(width("A\u{3042}", system) - width("A", system) - 17 * 2067 / 2179) < 0.001)
                let bounds = ("\u{3042}\u{3042}" as NSString).boundingRect(
                    with: CGSize(width: 20, height: 1000), options: .usesLineFragmentOrigin,
                    attributes: [.font: system], context: nil)
                precondition(abs(bounds.width - 17 * 2067 / 2179) < 0.001 && bounds.height > system.lineHeight * 1.5,
                             "\\(bounds)")
                let named = CTFontCreateWithName("NoSuchFontByThisName" as CFString, 17, nil)
                let line = CTLineCreateWithAttributedString(NSAttributedString(
                    string: "\u{3042}\u{6771}", attributes: [NSAttributedString.Key(kCTFontAttributeName as String): named]))
                precondition(CTLineGetTypographicBounds(line, nil, nil, nil) == 34)
                print("measured")
            }
            MainActor.assumeIsolated { run() }
            """
        // The flags of the build with every module, for CoreText.
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let compiled = try build.compile(source, name: "japanese-advances", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        guard compiled.ended.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty")
        let settings = ["REGULAR": "liberation-fonts/LiberationSans-Regular",
                        "BOLD": "liberation-fonts/LiberationSans-Bold",
                        "JAPANESE_REGULAR": "biz-udgothic/BIZUDGothic-Regular",
                        "JAPANESE_BOLD": "biz-udgothic/BIZUDGothic-Bold"]
            .map { "NASHI_SYSTEM_FONT_\($0.key)=\(fonts.appendingPathComponent($0.value + ".ttf").path)" }
        let ran = try execute(["/usr/bin/env"] + settings + [compiled.program.path])
        XCTAssertTrue(ran.status == 0 && !ran.signalled && ran.output == "measured\n", ran.everything)
    }

    func testSystemFontVariantsMeasureWithTheirFacesAndAWidthTraps() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            func width(_ text: String, _ font: UIFont) -> CGFloat { (text as NSString).size(withAttributes: [.font: font]).width }
            func oneWidth(_ texts: [String], _ font: UIFont) -> Bool { Set(texts.map { width($0, font) }).count == 1 }
            @MainActor func check() {
            let digits = (0...9).map { String(repeating: String($0), count: 8) }
            let letters = ["iiiiiiii", "MMMMMMMM", "WWWWWWWW", "........"]
            let plain = UIFont.systemFont(ofSize: 17)
            // The face kerns a pair of ones, which equal digit widths must undo.
            precondition(width("11111111", plain) < width("00000000", plain))
            let italic = UIFont.italicSystemFont(ofSize: 17)
            precondition(italic.pointSize == 17 && italic.fontDescriptor.symbolicTraits == .traitItalic)
            precondition(italic.fontName == "NashiSystemFont-Italic" && italic != plain)
            precondition(italic == UIFont.italicSystemFont(ofSize: 17) && italic.hash == UIFont.italicSystemFont(ofSize: 17).hash)
            precondition(width("Waffle", italic) > 0)
            precondition(UIFont.italicSystemFont(ofSize: 0).pointSize == 0)
            precondition(UIFont.italicSystemFont(ofSize: 0).fontDescriptor.symbolicTraits.rawValue == 1 << 31)
            for size: CGFloat in [-1, .nan] { precondition(UIFont.italicSystemFont(ofSize: size).pointSize == 12) }
            for weight: UIFont.Weight in [.regular, .bold] {
                let mono = UIFont.monospacedSystemFont(ofSize: 17, weight: weight)
                precondition(oneWidth(digits + letters, mono), "monospaced")
                var traits = UIFontDescriptor.SymbolicTraits(rawValue: 1 << 10 | 1 << 14)
                if weight == .bold { traits.insert(.traitBold) }
                precondition(mono.fontDescriptor.symbolicTraits == traits, "\\(mono.fontDescriptor.symbolicTraits.rawValue)")
                precondition(mono == UIFont.monospacedSystemFont(ofSize: 17, weight: weight))
                precondition(mono != UIFont.systemFont(ofSize: 17, weight: weight))
                precondition(mono == UIFont(descriptor: mono.fontDescriptor, size: 17))
                precondition(oneWidth(digits + letters, mono.withSize(30)))
                precondition(oneWidth(digits + letters, UIFontMetrics.default.scaledFont(
                    for: mono, compatibleWith: UITraitCollection(preferredContentSizeCategory: .extraExtraLarge))))
                precondition(mono.ascender == UIFont.systemFont(ofSize: 17).ascender && mono.leading == 0)
                precondition(mono.xHeight == 17 * (weight == .bold ? 1100 : 1083) / 2048)
                let slanted = UIFont(descriptor: mono.fontDescriptor.withSymbolicTraits(
                    traits.union(.traitItalic).intersection([.traitBold, .traitItalic]))!, size: 17)
                precondition(slanted != mono)
                precondition(oneWidth(digits + letters, slanted))
                precondition(slanted.fontDescriptor.symbolicTraits.rawValue == traits.rawValue + 1)

                let tabular = UIFont.monospacedDigitSystemFont(ofSize: 17, weight: weight)
                precondition(oneWidth(digits, tabular), "digits")
                precondition(!oneWidth(letters, tabular))
                precondition(tabular == UIFont.monospacedDigitSystemFont(ofSize: 17, weight: weight))
                precondition(tabular != UIFont.systemFont(ofSize: 17, weight: weight))
                precondition(tabular.ascender == UIFont.systemFont(ofSize: 17, weight: weight).ascender)
                precondition(oneWidth(digits, tabular.withSize(30)))
                precondition(width("1111", tabular) == width("1111", UIFont.monospacedSystemFont(ofSize: 17, weight: weight)))
                // Measures by line and by attributed string use the same digits.
                for text in ["11110000", "a11 b"] {
                    let bounds = NSAttributedString(string: text, attributes: [.font: tabular])
                        .boundingRect(with: CGSize(width: 1000, height: 1000), options: .usesLineFragmentOrigin, context: nil)
                    precondition(bounds.width == width(text, tabular), "\\(text) \\(bounds.width)")
                }
                precondition(UIFont.systemFont(ofSize: 17, weight: weight, width: .standard)
                             == UIFont.systemFont(ofSize: 17, weight: weight))
            }
            let bold = UIFont.monospacedSystemFont(ofSize: 17, weight: .regular).fontDescriptor.withSymbolicTraits(.traitBold)!
            precondition(oneWidth(digits + letters, UIFont(descriptor: bold, size: 17)))
            precondition(UIFont.monospacedSystemFont(ofSize: 0, weight: .regular).pointSize == 12)
            let named: [(UIFont.Weight, CGFloat)] = [(.ultraLight, 1077), (.thin, 1077), (.light, 1077), (.regular, 1083),
                (.medium, 1088), (.semibold, 1093), (.bold, 1100), (.heavy, 1113), (.black, 1113)]
            for (weight, units) in named {
                precondition(UIFont.monospacedSystemFont(ofSize: 17, weight: weight).xHeight == 17 * units / 2048)
            }
            precondition(UIFont.monospacedDigitSystemFont(ofSize: -1, weight: .regular).pointSize == 12)
            print("measured")
            fflush(stdout)
            if CommandLine.arguments.count > 1 {
                _ = UIFont.monospacedSystemFont(ofSize: 17, weight: UIFont.Weight(0.1)).xHeight
            }
            _ = UIFont.systemFont(ofSize: 17, weight: .regular, width: .condensed)
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "system-font-variants", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        guard compiled.ended.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let settings = ["/usr/bin/env",
                               "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                               "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                               "NASHI_SYSTEM_FONT_ITALIC=\(fonts.appendingPathComponent("LiberationSans-Italic.ttf").path)",
                               compiled.program.path]
        for (arguments, member) in [([], "UIFont.systemFont(ofSize:weight:width:)"), (["x-height"], "UIFont.xHeight")] {
            let ran = try execute(settings + arguments)
            XCTAssertTrue(ran.signalled, ran.everything)
            XCTAssertTrue(ran.everything.contains("measured"), ran.everything)
            XCTAssertTrue(ran.everything.contains(member), ran.everything)
        }
    }

    func testFixedWidthDigitsAreTheSystemFontsDigitsInTheMiddleOfTheirCells() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import NashiFontBackend
            typealias Outline = [(UInt8, [CGPoint])]
            func same(_ a: Outline, _ b: Outline, movedBy dx: CGFloat) -> Bool {
                a.count == b.count && zip(a, b).allSatisfy { x, y in
                    x.0 == y.0 && x.1 == y.1.map { CGPoint(x: $0.x + dx, y: $0.y) }
                }
            }
            @MainActor func check() {
            let faces = [(SystemFontFaces.regular, SystemFontFaces.tabularRegular),
                         (SystemFontFaces.bold, SystemFontFaces.tabularBold),
                         (SystemFontFaces.italic, SystemFontFaces.tabularItalic),
                         (SystemFontFaces.boldItalic, SystemFontFaces.tabularBoldItalic)]
            let member = "test"
            // Outlines are in font units, which every point size scales alike.
            for (plain, tabular) in faces {
                for digit in "0123456789".map(String.init) {
                    let own = plain.measure(digit, member: member).0, cell = tabular.measure(digit, member: member).0
                    let half = (cell - own) / 2
                    precondition(own == 1139 && cell == 1229, "cell \\(digit) \\(own) \\(cell)")
                    let drawn = tabular.outlines(digit)
                    precondition(!drawn.isEmpty && same(drawn, plain.outlines(digit), movedBy: half), "outline \\(digit)")
                    let glyph = tabular.nominalGlyph(digit.unicodeScalars.first!.value)!
                    precondition(same(tabular.outline(UInt32(glyph)), plain.outline(UInt32(glyph)), movedBy: half), "glyph \\(digit)")
                    precondition(tabular.horizontalAdvance(glyph) == cell, "advance \\(digit)")
                    let box = tabular.glyphBox(glyph)!, source = plain.glyphBox(glyph)!
                    precondition(box.low.x == source.low.x + half && box.high.x == source.high.x + half, "box \\(digit)")
                    precondition(tabular.shape(digit, member: member).map(\\.advance) == [cell], "shape \\(digit)")
                    precondition(tabular.drawnAdvance(digit) == cell)
                }
                // No pair with a digit is kerned, on either side of it, and the other characters keep theirs.
                let one = tabular.measure("1", member: member).0
                precondition(plain.measure("11", member: member).0 < 2 * plain.measure("1", member: member).0)
                precondition(tabular.measure("11", member: member).0 == 2 * one)
                precondition(tabular.measure("1", following: "1", member: member).0 == one)
                for other in ["A", "7", ".", " "] {
                    let beside = tabular.measure(other, member: member).0
                    precondition(tabular.measure(other + "1", member: member).0 == beside + one, "before \\(other)")
                    precondition(tabular.measure("1" + other, member: member).0 == one + beside, "after \\(other)")
                }
                precondition(tabular.measure("AV", member: member).0 == plain.measure("AV", member: member).0)
                precondition(tabular.measure("AV", member: member).0 < plain.measure("A", member: member).0 + plain.measure("V", member: member).0)
                // A mark stays where it is on its digit.
                precondition(same(tabular.outlines("1\\u{302}"), plain.outlines("1\\u{302}"), movedBy: (one - plain.measure("1", member: member).0) / 2), "mark")
            }
            // UIKit's four faces measure and lay ink with the same cells.
            func italic(_ font: UIFont) -> UIFont {
                let traits = font.fontDescriptor.symbolicTraits.intersection(.traitBold).union(.traitItalic)
                return UIFont(descriptor: font.fontDescriptor.withSymbolicTraits(traits)!, size: font.pointSize)
            }
            func width(_ text: String, _ font: UIFont) -> CGFloat { (text as NSString).size(withAttributes: [.font: font]).width }
            func ink(_ text: String, _ font: UIFont) -> CGRect {
                (text as NSString).boundingRect(with: CGSize(width: 2000, height: 2000),
                    options: [.usesLineFragmentOrigin, .usesDeviceMetrics], attributes: [.font: font], context: nil)
            }
            var names: Set<String> = []
            for weight: UIFont.Weight in [.regular, .bold] {
                for slanted in [false, true] {
                    var plain = UIFont.systemFont(ofSize: 128, weight: weight)
                    var tabular = UIFont.monospacedDigitSystemFont(ofSize: 128, weight: weight)
                    if slanted { (plain, tabular) = (italic(plain), italic(tabular)) }
                    names.insert(tabular.fontName)
                    for digit in "0123456789".map(String.init) {
                        let half = (width(digit, tabular) - width(digit, plain)) / 2
                        precondition(half == 45.0 / 16, "width \\(digit) \\(half)")
                        precondition(ink(digit, tabular) == ink(digit, plain).offsetBy(dx: half, dy: 0), "ink \\(digit)")
                    }
                }
            }
            precondition(names.count == 4, "\\(names)")
            print("drawn")
            }
            MainActor.assumeIsolated { check() }
            """
        let compiled = try build.compile(source, name: "fixed-width-digits", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        guard compiled.ended.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let settings = ["REGULAR": "Regular", "BOLD": "Bold", "ITALIC": "Italic", "BOLD_ITALIC": "BoldItalic"]
            .map { "NASHI_SYSTEM_FONT_\($0.key)=\(fonts.appendingPathComponent("LiberationSans-\($0.value).ttf").path)" }
        let ran = try execute(["/usr/bin/env"] + settings + [compiled.program.path])
        XCTAssertTrue(ran.status == 0 && !ran.signalled && ran.output == "drawn\n", ran.everything)
    }

    func testDynamicColorEquality() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            func compare(_ a: UIColor, _ b: UIColor, equal: Bool) {
                precondition(a.isEqual(b) == equal && b.isEqual(a) == equal)
                precondition((a == b) == equal && (b == a) == equal)
                precondition(Set([a, b]).count == (equal ? 1 : 2))
                if equal { precondition(a.hash == b.hash) }
            }
            var calls = 0
            let provider: (UITraitCollection) -> UIColor = { _ in
                calls += 1
                return UIColor(white: 0.4, alpha: 1)
            }
            let a = UIColor(dynamicProvider: provider)
            let b = UIColor(dynamicProvider: provider)
            let c = UIColor { _ in calls += 1; return UIColor(white: 0.4, alpha: 1) }
            let d = UIColor { traits in
                calls += 1
                return traits.userInterfaceStyle == .dark ? .black : .white
            }
            compare(a, a, equal: true)
            compare(a, b, equal: false)
            compare(a, c, equal: false)
            compare(a, d, equal: false)
            let fixed = UIColor(white: 0.4, alpha: 1)
            compare(a, fixed, equal: false)
            precondition(!a.isEqual(nil) && !a.isEqual("color") && !a.isEqual(fixed.cgColor))
            precondition(calls == 0)
            let traits = UITraitCollection(userInterfaceStyle: .light)
            let first = a.resolvedColor(with: traits)
            let second = a.resolvedColor(with: traits)
            compare(a, first, equal: false)
            compare(first, second, equal: true)
            precondition(calls == 2)
            let palette: [UIColor] = [.systemRed, .systemOrange, .systemYellow, .systemGreen,
                .systemMint, .systemTeal, .systemCyan, .systemBlue, .systemIndigo, .systemPurple,
                .systemPink, .systemBrown, .systemBackground, .secondarySystemBackground,
                .tertiarySystemBackground, .systemGroupedBackground, .secondarySystemGroupedBackground,
                .tertiarySystemGroupedBackground, .groupTableViewBackground, .systemFill,
                .secondarySystemFill, .tertiarySystemFill, .quaternarySystemFill, .label,
                .secondaryLabel, .tertiaryLabel, .quaternaryLabel, .placeholderText, .separator,
                .opaqueSeparator, .link, .tintColor, .systemGray, .systemGray2, .systemGray3,
                .systemGray4, .systemGray5, .systemGray6, .darkText, .lightText]
            for (i, color) in palette.enumerated() {
                for (j, other) in palette.enumerated() { compare(color, other, equal: i == j) }
                for style in [UIUserInterfaceStyle.light, .dark, .unspecified] {
                    let fixedLegacyText = color === UIColor.darkText || color === UIColor.lightText
                    compare(color, color.resolvedColor(with: UITraitCollection(userInterfaceStyle: style)), equal: fixedLegacyText)
                }
            }
            compare(.label, .label, equal: true)
            compare(.label, .black, equal: false)
            """
        let compiled = try build.compile(source, name: "dynamic-color-equality", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // docs/spec/UIKit/UITraitCollection.md, "Not probed".
    func testTraitCollectionUnusualValues() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            struct Opaque { let number: Int }
            struct OpaqueTrait: UITraitDefinition { static let defaultValue = Opaque(number: 0) }
            let nan = UITraitCollection(displayScale: .nan)
            precondition(nan.displayScale.isNaN && nan == nan)
            precondition(nan != UITraitCollection(displayScale: .nan) && nan != UITraitCollection())
            precondition(UITraitCollection(displayScale: -0.0) === UITraitCollection())
            precondition(UITraitCollection(displayScale: .infinity).displayScale == .infinity)
            let custom = UITraitCollection(OpaqueTrait.self, value: Opaque(number: 1))
            precondition(custom[OpaqueTrait.self].number == 1 && custom == custom)
            precondition(custom != UITraitCollection(OpaqueTrait.self, value: Opaque(number: 1)))
            """
        let compiled = try build.compile(source, name: "trait-collection-values", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // docs/spec/UIKit/UITraitCollection.md, U13: a secure-coded collection decodes equal.
    func testTraitCollectionLanguageSecureCoding() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            let languages = [
                Locale.Language(identifier: "ja"), Locale.Language(identifier: "zh-Hant"),
                Locale.Language(identifier: "en_GB"), Locale.Language(identifier: "sr-Latn-RS"),
                Locale.Language(languageCode: nil, script: nil, region: nil),
            ]
            for language in languages {
                let made = UITraitCollection(typesettingLanguage: language)
                let data = try NSKeyedArchiver.archivedData(withRootObject: made, requiringSecureCoding: true)
                let read = try NSKeyedUnarchiver.unarchivedObject(ofClass: UITraitCollection.self, from: data)!
                precondition(read !== made && read.typesettingLanguage == language)
                precondition(read == made && read.hash == made.hash)
            }
            """
        let compiled = try build.compile(source, name: "trait-collection-coding", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testBitmapSamplingPixels() throws {
        try checkBitmapSampling(countWork: false)
    }

    func testBitmapSamplingWeightComputations() throws {
        try checkBitmapSampling(countWork: true)
    }

    private func checkBitmapSampling(countWork: Bool) throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import Foundation
            import CoreGraphics
            let bytes = Data((0..<16).flatMap { i -> [UInt8] in
                [UInt8(i * 11), UInt8(i * 7), UInt8(i * 13), 255]
            })
            let image = CGImage(width: 4, height: 4, bitsPerComponent: 8, bitsPerPixel: 32,
                                bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
                                shouldInterpolate: true, intent: .defaultIntent)!
            for size in [2, 5, 4] {
                let ctx = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8,
                                    bytesPerRow: size * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                ctx.drawLayerImage(image, in: CGRect(x: 0, y: 0, width: size, height: size))
                let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                if \(countWork) {
                    if size != 4 {
                        precondition(ctx.imageWeightComputations > 0 && ctx.imageWeightComputations <= 2 * size)
                        if size < 4 {
                            precondition(ctx.imageComponentConversions > 0 && ctx.imageComponentConversions <= bytes.count)
                        }
                        // Layer source mappings use the same axis cache.
                        ctx.drawLayerImage(image, in: CGRect(x: 0, y: 0, width: size, height: size)) { u, v in
                            let scale = CGFloat(size) / 4
                            return (LayerImageAxisSample(coordinate: u * 4, offset: 0, count: 4, deviceScale: scale),
                                    LayerImageAxisSample(coordinate: v * 4, offset: 0, count: 4, deviceScale: scale), true)
                        }
                        precondition(ctx.imageWeightComputations > 0 && ctx.imageWeightComputations <= 2 * size)
                        if size < 4 {
                            precondition(ctx.imageComponentConversions > 0 && ctx.imageComponentConversions <= bytes.count)
                        }
                    }
                } else {
                    // Captured from the drawing implementation before axis filters were cached.
                    let expected: [UInt8]
                    switch size {
                    case 2:
                        expected = [20, 13, 23, 255, 45, 29, 53, 255,
                                    120, 76, 142, 255, 145, 92, 172, 255]
                    case 5:
                        expected = [0, 0, 0, 255, 10, 6, 11, 255, 16, 10, 19, 255, 23, 15, 28, 255, 33, 21, 39, 255,
                                    39, 25, 46, 255, 48, 31, 57, 255, 55, 35, 65, 255, 62, 39, 73, 255, 72, 46, 85, 255,
                                    66, 42, 78, 255, 76, 48, 89, 255, 82, 52, 97, 255, 89, 57, 105, 255, 99, 63, 117, 255,
                                    93, 59, 110, 255, 103, 66, 122, 255, 110, 70, 130, 255, 117, 74, 138, 255, 126, 80, 149, 255,
                                    132, 84, 156, 255, 142, 90, 167, 255, 148, 94, 175, 255, 155, 99, 184, 255, 165, 105, 195, 255]
                    default:
                        expected = Array(bytes)
                    }
                    precondition(Array(UnsafeBufferPointer(start: pixels, count: size * size * 4)) == expected)
                }
            }
            """
        let compiled = try build.compile(source, name: "bitmap-sampling", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // A count of the rasterized tiles, not a time: the same outline drawn again takes its kept
    // coverage, and the pixels of a kept tile are those of a rasterized one.
    func testRepeatedOutlineIsRasterizedOnce() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import Foundation
            import CoreGraphics
            func picture(at origin: CGPoint, diameter: CGFloat) -> [UInt8] {
                let context = CGContext(data: nil, width: 96, height: 96, bitsPerComponent: 8, bytesPerRow: 96 * 4,
                                        space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
                context.fillEllipse(in: CGRect(origin: origin, size: CGSize(width: diameter, height: diameter)))
                return Array(UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self), count: 96 * 96 * 4))
            }
            let first = picture(at: CGPoint(x: 8, y: 8), diameter: 40)
            let tiles = nashiRasterizedTiles
            precondition(tiles > 0 && first.contains { $0 > 0 && $0 < 255 })
            precondition(picture(at: CGPoint(x: 8, y: 8), diameter: 40) == first && nashiRasterizedTiles == tiles, "again")
            // Eight pixels to the side is the same outline in the same place of its tiles.
            let moved = picture(at: CGPoint(x: 16, y: 8), diameter: 40)
            precondition(nashiRasterizedTiles == tiles, "moved")
            for row in 0..<96 {
                precondition(moved[(row * 96 + 8) * 4..<(row * 96 + 96) * 4] == first[row * 96 * 4..<(row * 96 + 88) * 4])
            }
            _ = picture(at: CGPoint(x: 8, y: 8), diameter: 41)
            precondition(nashiRasterizedTiles > tiles, "another outline")
            """
        let compiled = try build.compile(source, name: "kept-tiles", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testImageBlendModeFollowsDestinationByteOrder() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import CoreGraphics
            let image = CGImage(width: 1, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                                bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
                                bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                provider: CGDataProvider(data: Data([128, 64, 32, 192]) as CFData)!, decode: nil,
                                shouldInterpolate: false, intent: .defaultIntent)!
            let last = CGImageAlphaInfo.premultipliedLast.rawValue
            let first = CGImageAlphaInfo.premultipliedFirst.rawValue
            let little = CGBitmapInfo.byteOrder32Little.rawValue
            // The byte that holds each of R, G, B and A.
            let layouts: [(UInt32, [Int])] = [(last, [0, 1, 2, 3]), (first, [1, 2, 3, 0]),
                                              (last | little, [3, 2, 1, 0]), (first | little, [2, 1, 0, 3])]
            for (info, offsets) in layouts {
                let ctx = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
                                    space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: info)!
                let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
                for (channel, value) in [200, 100, 50, 255].enumerated() { bytes[offsets[channel]] = UInt8(value) }
                ctx.setBlendMode(.multiply)
                ctx.draw(image, in: CGRect(x: 0, y: 0, width: 1, height: 1))
                let result = offsets.map { bytes[$0] }
                precondition(result == [150, 50, 19, 255], "layout \\(info): \\(result)")
            }
            """
        let compiled = try build.compile(source, name: "image-blend-order", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testImageIdentifierIsNotCopiedAndRegisteredAssetFollowsTheView() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                func image(_ side: Int) -> UIImage {
                    let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                                            space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    return UIImage(cgImage: context.makeImage()!)
                }
                let light = UITraitCollection(userInterfaceStyle: .light)
                let dark = UITraitCollection(userInterfaceStyle: .dark)
                let first = image(2), second = image(3)
                let identified: any UIAccessibilityIdentification = first
                identified.accessibilityIdentifier = "logo"
                precondition(first.accessibilityIdentifier == "logo")
                precondition(first.withRenderingMode(.alwaysTemplate).accessibilityIdentifier == nil)
                let asset = UIImageAsset()
                let none: UIImage? = asset.image(with: light)
                precondition(none == nil)
                asset.register(first, with: light)
                if let found: UIImage = asset.image(with: dark) { preconditionFailure("\\(found)") }
                let resizable = first.resizableImage(withCapInsets: .zero)
                precondition(first.isEqual(resizable) && !resizable.isEqual(first))
                let view = UIImageView(image: first)
                asset.register(second, with: dark)
                precondition(first.imageAsset === asset && second.imageAsset === asset)
                func shown() -> Int { (view.layer.contents as! CGImage).width }
                precondition(shown() == 2)
                view.overrideUserInterfaceStyle = .dark
                precondition(shown() == 3 && view.intrinsicContentSize.width == 3 && view.image!.size.width == 2)
                view.overrideUserInterfaceStyle = .light
                precondition(shown() == 2)
                switch CommandLine.arguments.dropFirst().first {
                case "own": _ = image(1).imageAsset!.image(with: light)
                case "traits": asset.register(first, with: UITraitCollection(displayScale: 2))
                case "unspecified":
                    let found: UIImage? = asset.image(with: UITraitCollection(displayScale: 3))
                    precondition(found != nil)
                case "onlyDark":
                    let other = UIImageAsset()
                    other.register(second, with: dark)
                    _ = other.image(with: light)
                default: return
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "image-identification", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
        for (argument, member) in [("own", "UIImageAsset.image(with:) of an image's own asset"),
                                   ("traits", "UIImageAsset.register(_:with:)"),
                                   ("onlyDark", "UIImageAsset.image(with:) of light traits where only dark is registered")] {
            let trapped = try execute([compiled.program.path, argument])
            XCTAssertFalse(trapped.silentSuccess, trapped.everything)
            XCTAssertTrue(trapped.everything.contains("unimplemented API reached: \(member) ("), trapped.everything)
        }
        let lightUnspecified = try execute([compiled.program.path, "unspecified"])
        XCTAssertTrue(lightUnspecified.silentSuccess, lightUnspecified.everything)
        let darkUnspecified = try execute(["/usr/bin/env", "NASHI_APPEARANCE=dark", compiled.program.path, "unspecified"])
        XCTAssertFalse(darkUnspecified.silentSuccess, darkUnspecified.everything)
        XCTAssertTrue(darkUnspecified.everything.contains(
            "unimplemented API reached: UIImageAsset.image(with:) of unspecified traits in dark appearance ("),
            darkUnspecified.everything)
    }

    func testBitmapLayerUsesUprightContentsAndImageInitializerInstallsContents() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                let bytes = Data([255, 0, 0, 255, 255, 0, 0, 255,
                                  0, 0, 255, 255, 0, 0, 255, 255])
                let image = CGImage(width: 2, height: 2, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
                                    shouldInterpolate: false, intent: .defaultIntent)!
                let view = UIImageView(image: UIImage(cgImage: image))
                precondition(view.layer.contents as? CGImage === image)
                let bounds = CGRect(x: 0, y: 0, width: 4, height: 4)
                let ctx = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8,
                                    bytesPerRow: 16, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                ctx.translateBy(x: 0, y: 4)
                ctx.scaleBy(x: 1, y: -1)
                let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                func expect(_ x: Int, _ y: Int, _ rgba: [UInt8]) {
                    precondition((0..<4).map { pixels[y * ctx.bytesPerRow + x * 4 + $0] } == rgba)
                }
                let layer = CALayer()
                layer.bounds = bounds
                layer.contents = image
                layer.contentsGravity = .center
                layer.contentsScale = -1
                layer.render(in: ctx)
                expect(1, 1, [255, 0, 0, 255])
                expect(1, 2, [0, 0, 255, 255])
                expect(0, 0, [0, 0, 0, 0])
                ctx.clear(bounds)
                view.frame = bounds
                view.layer.render(in: ctx)
                expect(0, 0, [255, 0, 0, 255])
                expect(0, 3, [0, 0, 255, 255])
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "bitmap-layer-orientation", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImage.md D9 with U39: a capped image is cut along its stored axes, over a region
    // as large as `size`, and then turned,
    // and cap insets that are not finite or negative count as 0 or the whole side.
    func testImageDrawingCutsStoredAxesAndBoundsItsInsets() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            let w = 6, h = 4
            func image(_ width: Int, _ height: Int, _ stored: (Int, Int) -> (Int, Int)) -> CGImage {
                var bytes: [UInt8] = []
                for y in 0..<height {
                    for x in 0..<width {
                        let (column, row) = stored(x, y)
                        bytes += [UInt8(20 + column * 30), UInt8(20 + row * 50), 7, 255]
                    }
                }
                return CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                               bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                               bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                               provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                               shouldInterpolate: false, intent: .defaultIntent)!
            }
            func drawn(_ width: Int = 16, _ height: Int = 12, _ draw: () -> Void) -> [UInt8] {
                let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                    bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                ctx.translateBy(x: 0, y: CGFloat(height))
                ctx.scaleBy(x: 1, y: -1)
                ctx.interpolationQuality = .none
                UIGraphicsPushContext(ctx)
                draw()
                UIGraphicsPopContext()
                return [UInt8](UnsafeRawBufferPointer(start: ctx.data!, count: width * height * 4))
            }
            // The pixel of a w by h grid that D9 puts at (x, y) of the turned one.
            let turns: [(UIImage.Orientation, (Int, Int, Int, Int) -> (Int, Int))] = [
                (.up, { x, y, w, h in (x, y) }), (.down, { x, y, w, h in (w - 1 - x, h - 1 - y) }),
                (.left, { x, y, w, h in (w - 1 - y, x) }), (.right, { x, y, w, h in (y, h - 1 - x) }),
                (.upMirrored, { x, y, w, h in (w - 1 - x, y) }), (.downMirrored, { x, y, w, h in (x, h - 1 - y) }),
                (.leftMirrored, { x, y, w, h in (y, x) }), (.rightMirrored, { x, y, w, h in (w - 1 - y, h - 1 - x) })
            ]
            let caps = UIEdgeInsets(top: 1, left: 1, bottom: 1, right: 2)
            let rect = CGRect(x: 1, y: 1, width: 13, height: 10)
            for (orientation, stored) in turns {
                let turned = UIImage(cgImage: image(w, h, { ($0, $1) }), scale: 1, orientation: orientation)
                let size = turned.size
                let swapped = size.width != CGFloat(w)
                let sw = swapped ? 10 : 13, sh = swapped ? 13 : 10
                // As large as `size` from the stored origin, the edge pixel standing past the image.
                let region = UIImage(cgImage: image(Int(size.width), Int(size.height),
                                                    { (min($0, w - 1), min($1, h - 1)) }))
                for mode: UIImage.ResizingMode in [.tile, .stretch] {
                    let flat = drawn(sw, sh) {
                        region.resizableImage(withCapInsets: caps, resizingMode: mode)
                            .draw(in: CGRect(x: 0, y: 0, width: sw, height: sh))
                    }
                    var expected: [UInt8] = []
                    for y in 0..<10 {
                        for x in 0..<13 {
                            let (column, row) = stored(x, y, sw, sh)
                            expected += flat[(row * sw + column) * 4 ..< (row * sw + column) * 4 + 4]
                        }
                    }
                    let actual = drawn(13, 10) {
                        turned.resizableImage(withCapInsets: caps, resizingMode: mode)
                            .draw(in: CGRect(x: 0, y: 0, width: 13, height: 10))
                    }
                    precondition(actual == expected && actual.contains { $0 != 0 }, "orientation \\(orientation.rawValue) \\(mode.rawValue)")
                }
            }
            let plain = UIImage(cgImage: image(w, h, { ($0, $1) }))
            func capped(_ insets: UIEdgeInsets) -> [UInt8] {
                drawn { plain.resizableImage(withCapInsets: insets, resizingMode: .stretch).draw(in: rect) }
            }
            let odd = UIEdgeInsets(top: .nan, left: -3, bottom: -.infinity, right: 2)
            precondition(capped(odd) == capped(UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 2)))
            let vast = UIEdgeInsets(top: 0, left: .infinity, bottom: 0, right: 2)
            precondition(capped(vast) == capped(UIEdgeInsets(top: 0, left: 6, bottom: 0, right: 0)))
            let blank = [UInt8](repeating: 0, count: 64 * 12)
            for bad in [CGRect(x: CGFloat.nan, y: 0, width: 4, height: 4),
                        CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 4),
                        CGRect(x: 0, y: 0, width: -4, height: 4), .null, .infinite] {
                precondition(drawn { plain.draw(in: bad); plain.drawAsPattern(in: bad) } == blank)
            }
            precondition(drawn { plain.draw(at: CGPoint(x: CGFloat.infinity, y: 0)) } == blank)
            precondition(drawn { plain.draw(in: rect) } != blank)
            // A far edge inside a pixel: that pixel takes the part that ends there.
            func edge(_ insets: UIEdgeInsets, _ mode: UIImage.ResizingMode, x: CGFloat, width: CGFloat,
                      column: Int, _ line: UInt = #line) {
                let resizable = plain.resizableImage(withCapInsets: insets, resizingMode: mode)
                let pixels = drawn { resizable.draw(in: CGRect(x: x, y: 0, width: width, height: 4)) }
                let last = Int((x + width).rounded(.down))
                let offset = (16 + last) * 4
                let red = Int(pixels[offset]), alpha = Int(pixels[offset + 3])
                precondition(alpha > 0 && alpha < 255 && abs(red * 255 / alpha - (20 + column * 30)) <= 3,
                             "line \\(line): \\(red) \\(alpha)")
                for quality: CGInterpolationQuality in [.none, .default] {
                    let turned = drawn {
                        let context = UIGraphicsGetCurrentContext()!
                        context.interpolationQuality = quality
                        context.translateBy(x: 8, y: 1)
                        context.rotate(by: 0.3)
                        resizable.draw(in: CGRect(x: 0, y: 0, width: width, height: 4.25))
                    }
                    precondition(turned != blank, "line \\(line)")
                }
            }
            let noRight = UIEdgeInsets(top: 0, left: 2, bottom: 0, right: 0)
            edge(noRight, .stretch, x: 0, width: 10.25, column: 5)
            edge(.zero, .tile, x: 0, width: 10.25, column: 4)
            edge(.zero, .tile, x: 0.25, width: 12, column: 5)
            edge(noRight, .tile, x: 0.25, width: 10, column: 5)
            edge(UIEdgeInsets(top: 0, left: 4, bottom: 0, right: 2), .stretch, x: 0, width: 3.25, column: 3)
            """
        let compiled = try build.compile(source, name: "image-drawing", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImageView Q24–Q28 and Q33–Q37.
    func testImageViewTintsTemplatesAndTracksAnimationState() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import CoreGraphics
            import Foundation
            import UIKit
            @MainActor func verify() {
                let data = Data([255, 0, 0, 255, 0, 51, 0, 51])
                let image = CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: data as CFData)!, decode: nil,
                                    shouldInterpolate: false, intent: .defaultIntent)!
                let bitmap = UIImage(cgImage: image)
                let ctx = CGContext(data: nil, width: 2, height: 1, bitsPerComponent: 8,
                                    bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                let view = UIImageView(image: bitmap.withRenderingMode(.alwaysTemplate))
                func expect(_ expected: [UInt8], _ line: UInt = #line) {
                    ctx.clear(CGRect(x: 0, y: 0, width: 2, height: 1))
                    view.layer.render(in: ctx)
                    let actual = Array(UnsafeBufferPointer(start: pixels, count: 8))
                    precondition(actual == expected, "line \\(line): \\(actual)")
                }
                let tint = UIColor(red: 0.2, green: 0.4, blue: 0.8, alpha: 1)
                view.tintColor = tint
                expect([51, 102, 204, 255, 10, 20, 41, 51])
                view.tintColor = tint.withAlphaComponent(0.5)
                expect([26, 51, 102, 128, 5, 10, 20, 26])
                view.tintAdjustmentMode = .dimmed
                expect([42, 42, 42, 102, 8, 8, 8, 20])
                view.tintAdjustmentMode = .automatic
                view.tintColor = .blue
                view.image = bitmap.withTintColor(.red, renderingMode: .alwaysOriginal)
                expect([255, 0, 0, 255, 51, 0, 0, 51])
                view.image = bitmap.withTintColor(.red, renderingMode: .alwaysTemplate)
                expect([0, 0, 255, 255, 0, 0, 51, 51])
                precondition(view.image!.cgImage === image)

                let snapshot = ctx.makeImage()!
                let red = nashiTintedImage(snapshot, color: UIColor.red.cgColor)
                precondition(nashiTintedImage(snapshot, color: UIColor.red.cgColor) === red)
                let blue = nashiTintedImage(snapshot, color: UIColor.blue.cgColor)
                precondition(blue !== red && blue.dataProvider!.nashiBytes != red.dataProvider!.nashiBytes)
                let dataTint = nashiTintedImage(image, color: UIColor.red.cgColor)
                precondition(nashiTintedImage(image, color: UIColor.red.cgColor) !== dataTint)

                let still = view.layer.contents as! CGImage
                view.animationImages = [bitmap]
                view.startAnimating()
                precondition(view.isAnimating && view.layer.contents as! CGImage === still)
                view.image = bitmap
                precondition(view.isAnimating)
                view.animationDuration = 1
                precondition(!view.isAnimating)
                view.animationImages = nil
                view.startAnimating()
                precondition(!view.isAnimating)
                view.animationImages = [bitmap]
                view.animationDuration = 0.02
                view.animationRepeatCount = 2
                view.startAnimating()
                precondition(view.isAnimating)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.2))
                precondition(!view.isAnimating)

                let animated = UIImage.animatedImage(with: [bitmap, bitmap], duration: 0)!
                precondition(animated.duration == 2.0 / 30 && animated.images!.count == 2)
                let player = UIImageView(image: animated)
                precondition(!player.isAnimating && player.image === animated)
                precondition(player.layer.contents as! CGImage === image)
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "image-view-tint-animation", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImage.md "Files", "Preparation and thumbnails" and "Right-to-left layout".
    func testImageFilesThumbnailsAndRightToLeftCopies() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            let bytes = Data([255, 0, 0, 255, 0, 0, 255, 255])
            let source = CGImage(width: 2, height: 1, bitsPerComponent: 8, bitsPerPixel: 32,
                                 bytesPerRow: 8, space: CGColorSpaceCreateDeviceRGB(),
                                 bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                 provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
                                 shouldInterpolate: false, intent: .defaultIntent)!
            func samples(_ image: UIImage) -> [UInt8] {
                let cg = image.cgImage!
                let context = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                        bytesPerRow: cg.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
                let data = context.data!.assumingMemoryBound(to: UInt8.self)
                return Array(UnsafeBufferPointer(start: data, count: cg.width * cg.height * 4))
            }
            func expect(_ condition: Bool, _ line: UInt = #line) { precondition(condition, "line \\(line)") }

            let directory = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-image-\\(UUID().uuidString)")
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            defer { try? FileManager.default.removeItem(at: directory) }
            let png = UIImage(cgImage: source).pngData()!
            func path(_ name: String) -> String { directory.appendingPathComponent(name).path }
            func write(_ name: String) throws { try png.write(to: URL(fileURLWithPath: path(name))) }
            func loads(_ name: String, scale: CGFloat, _ line: UInt = #line) {
                let image = UIImage(contentsOfFile: path(name))
                expect(image?.scale == scale && image?.imageOrientation == .up, line)
                expect(image?.size == CGSize(width: 2 / scale, height: 1 / scale), line)
                expect(samples(image!) == [255, 0, 0, 255, 0, 0, 255, 255], line)
            }
            try write("a.png")
            loads("a.png", scale: 1); loads("a", scale: 1)
            try write("a@2x.png")
            loads("a.png", scale: 2); loads("a", scale: 2); loads("a@2x", scale: 2)
            try write("a@3x.png")
            loads("a.png", scale: 3); loads("a@2x.png", scale: 2)
            for (name, scale) in [("b@1x", 1.0), ("c@4x", 4), ("d@2X", 2)] {
                try write(name + ".png")
                loads(name + ".png", scale: scale); loads(name, scale: scale)
            }
            try write("e@2x.png")
            expect(UIImage(contentsOfFile: path("e@3x.png")) == nil)
            try write("f@2x.jpg")
            expect(UIImage(contentsOfFile: path("f")) == nil)
            loads("f.jpg", scale: 2)
            try write("g@2x")
            loads("g@2x", scale: 2)
            expect(UIImage(contentsOfFile: path("none.png")) == nil)
            expect(UIImage(contentsOfFile: directory.path) == nil && UIImage(contentsOfFile: "") == nil)
            let damaged = directory.appendingPathComponent("damaged.png")
            try Data("not an image".utf8).write(to: damaged)
            expect(UIImage(contentsOfFile: damaged.path) == nil)

            let turned = UIImage(cgImage: source, scale: 2, orientation: .right)
            let same = turned.preparingThumbnail(of: turned.size)!
            expect(same.size == turned.size && same.scale == 2 && same.imageOrientation == .right)
            expect(same.cgImage!.width == 2 && same.cgImage!.height == 1)
            expect(samples(same) == [255, 0, 0, 255, 0, 0, 255, 255])
            let larger = turned.preparingThumbnail(of: CGSize(width: 3, height: 5))!
            expect(larger.cgImage!.width == 10 && larger.cgImage!.height == 5)
            let smaller = UIImage(cgImage: source).preparingThumbnail(of: CGSize(width: 0, height: 0.5))!
            expect(smaller.cgImage!.width == 1 && smaller.cgImage!.height == 1)
            for size in [CGSize.zero, CGSize(width: -1, height: 1), CGSize(width: 1, height: -1),
                         CGSize(width: CGFloat.nan, height: 1), CGSize(width: 1, height: CGFloat.infinity)] {
                expect(turned.preparingThumbnail(of: size) == nil)
            }
            expect(UIImage().preparingThumbnail(of: CGSize(width: 1, height: 1)) == nil)
            expect(UIImage().preparingForDisplay() == nil)
            let prepared = turned.preparingForDisplay()!
            expect(prepared !== turned && prepared.cgImage === source)
            expect(prepared.scale == 2 && prepared.imageOrientation == .right)

            let flipped = turned.imageFlippedForRightToLeftLayoutDirection()
            expect(flipped.flipsForRightToLeftLayoutDirection && !turned.flipsForRightToLeftLayoutDirection)
            expect(flipped.cgImage === source && flipped.imageOrientation == .right && flipped.scale == 2)
            expect(flipped.withRenderingMode(.alwaysOriginal).flipsForRightToLeftLayoutDirection)
            expect(flipped.withHorizontallyFlippedOrientation().flipsForRightToLeftLayoutDirection)
            expect(flipped.preparingForDisplay()!.flipsForRightToLeftLayoutDirection)
            expect(flipped.preparingThumbnail(of: flipped.size)!.flipsForRightToLeftLayoutDirection)

            let done = DispatchSemaphore(value: 0)
            turned.prepareForDisplay { image in
                expect(!Thread.isMainThread && image!.cgImage === source)
                done.signal()
            }
            turned.prepareThumbnail(of: turned.size) { image in
                expect(!Thread.isMainThread && image!.size == turned.size)
                done.signal()
            }
            turned.prepareThumbnail(of: .zero) { image in
                expect(!Thread.isMainThread && image == nil)
                done.signal()
            }
            for _ in 0..<3 { expect(done.wait(timeout: .now() + 60) == .success) }
            Task.detached {
                let shown = await turned.byPreparingForDisplay()
                let small = await turned.byPreparingThumbnail(ofSize: turned.size)
                expect(shown!.cgImage === source && small!.size == turned.size)
                done.signal()
            }
            expect(done.wait(timeout: .now() + 60) == .success)
            """
        let compiled = try build.compile(source, name: "image-files-thumbnails", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImage.md U43-U48: what the encoders take and what their files say of scale and orientation.
    func testImageEncodingFormatsOrientationsAndDensity() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            func expect(_ condition: Bool, _ line: UInt = #line) { precondition(condition, "line \\(line)") }
            func image(_ bytes: [UInt8], bits: Int, space: CGColorSpace, info: UInt32 = 0) -> CGImage {
                CGImage(width: 8, height: 2, bitsPerComponent: bits, bitsPerPixel: bits, bytesPerRow: bits,
                        space: space, bitmapInfo: CGBitmapInfo(rawValue: info),
                        provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                        shouldInterpolate: false, intent: .defaultIntent)!
            }
            func chunk(_ name: String, _ data: Data) -> [UInt8]? {
                let bytes = [UInt8](data)
                var offset = 8
                while offset + 12 <= bytes.count {
                    let length = bytes[offset..<offset + 4].reduce(0) { $0 * 256 + Int($1) }
                    if Array(bytes[offset + 4..<offset + 8]) == Array(name.utf8) {
                        return Array(bytes[offset + 8..<offset + 8 + length])
                    }
                    offset += length + 12
                }
                return nil
            }
            func gray(_ image: UIImage) -> [UInt8] {
                let cg = image.cgImage!
                let context = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                        bytesPerRow: cg.width, space: CGColorSpaceCreateDeviceGray(),
                                        bitmapInfo: CGImageAlphaInfo.none.rawValue)!
                context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
                let data = context.data!.assumingMemoryBound(to: UInt8.self)
                return Array(UnsafeBufferPointer(start: data, count: cg.width * cg.height))
            }

            // One bit per pixel stays one bit.
            let oneBit = image([0b10101010, 0b01010101], bits: 1, space: CGColorSpaceCreateDeviceGray())
            let packed = UIImage(cgImage: oneBit).pngData()!
            expect(chunk("IHDR", packed)!.suffix(5) == [1, 0, 0, 0, 0])
            expect(gray(UIImage(data: packed)!) == (0..<16).map { ($0 + $0 / 8) % 2 == 0 ? 255 : 0 })

            // Float gray is clipped to 16-bit gray.
            let floats: [Float] = [-1, 0, 0.5, 1, 2, .nan, .infinity, -.infinity]
            let words = (floats + floats).flatMap { value in
                (0..<4).map { UInt8(truncatingIfNeeded: value.bitPattern >> (24 - 8 * $0)) }
            }
            let float = image(words, bits: 32, space: CGColorSpaceCreateDeviceGray(),
                              info: CGBitmapInfo.floatComponents.rawValue)
            let deep = UIImage(data: UIImage(cgImage: float).pngData()!)!
            expect(deep.cgImage!.bitsPerComponent == 16)
            expect(gray(deep) == gray(deep).indices.map { [0, 0, 128, 255, 255, 0, 255, 0][$0 % 8] })
            expect(UIImage(cgImage: float).jpegData(compressionQuality: 1) != nil)

            // Every orientation returns, and the density is 72 per inch at scale 1.
            let plain = image([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], bits: 8,
                              space: CGColorSpaceCreateDeviceGray())
            for raw in 0..<8 {
                let turned = UIImage(cgImage: plain, scale: 3, orientation: UIImage.Orientation(rawValue: raw)!)
                let png = turned.pngData()!
                expect(UIImage(data: png)!.imageOrientation.rawValue == raw)
                expect(UIImage(data: turned.jpegData(compressionQuality: 1)!)!.imageOrientation.rawValue == raw)
                expect(chunk("pHYs", png) == [0, 0, 33, 56, 0, 0, 33, 56, 1])
            }
            // A scale that is no density leaves none.
            for scale in [CGFloat.nan, .infinity, 1e308] {
                let odd = UIImage(cgImage: plain, scale: scale, orientation: .up)
                expect(chunk("pHYs", odd.pngData()!) == nil)
                expect(odd.jpegData(compressionQuality: 1) != nil)
            }

            // An alpha-only context made without a color space keeps none and gives a mask.
            let context = CGContext(data: nil, width: 4, height: 4, bitsPerComponent: 8, bytesPerRow: 4,
                                    space: nil, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.alphaOnly.rawValue))!
            expect(context.colorSpace == nil)
            context.setFillColor(gray: 1, alpha: 0.5)
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
            let mask = context.makeImage()!
            expect(mask.isMask)
            expect(chunk("IHDR", UIImage(cgImage: mask).pngData()!)!.suffix(5) == [8, 4, 0, 0, 0])
            """
        let compiled = try build.compile(source, name: "image-encoding", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImageView Q48, `cap_zero_center_outer_edge`: the stretched rows at y = 6.
    func testImageViewZeroCapCenterAtOuterEdge() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                var bytes: [UInt8] = []
                for y in 0..<6 {
                    for x in 0..<8 { bytes += [UInt8(15 + x * 30), UInt8(10 + y * 40), UInt8((x + y) % 2 * 200), 255] }
                }
                let image = CGImage(width: 8, height: 6, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 32, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                                    shouldInterpolate: false, intent: .defaultIntent)!
                func row(_ insets: UIEdgeInsets, _ mode: UIImage.ResizingMode) -> [[UInt8]] {
                    let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 16, height: 12))
                    view.image = UIImage(cgImage: image).resizableImage(withCapInsets: insets, resizingMode: mode)
                    let ctx = CGContext(data: nil, width: 16, height: 12, bitsPerComponent: 8,
                                        bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ctx.translateBy(x: 0, y: 12)
                    ctx.scaleBy(x: 1, y: -1)
                    view.layer.render(in: ctx)
                    let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                    return (0..<16).map { x in (0..<4).map { pixels[6 * 64 + x * 4 + $0] } }
                }
                let left = row(UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0), .stretch)
                for x in 0..<8 {
                    let expected = [15 + x * 30, 125, x % 2 == 0 ? 175 : 25, 255]
                    precondition(zip(left[x], expected).allSatisfy { abs(Int($0) - $1) <= 2 }, "\\(left)")
                }
                precondition(left[8...].allSatisfy { $0 == [0, 0, 0, 0] }, "\\(left)")
                let right = row(UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8), .stretch).map { $0[0] }
                let expected: [UInt8] = Array(repeating: 15, count: 9) + [45, 75, 105, 135, 165, 195, 225]
                precondition(right == expected, "\\(right)")
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "image-view-outer-cap", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    // UIImageView Q48, `cap_zero_center_outer_edge`: the tiled row at the middle
    // height, then the column at the middle width.
    func testImageViewTiledZeroCapCenterAtOuterEdge() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                var bytes: [UInt8] = []
                for y in 0..<6 {
                    for x in 0..<8 { bytes += [UInt8(15 + x * 30), UInt8(10 + y * 40), UInt8((x + y) % 2 * 200), 255] }
                }
                let image = CGImage(width: 8, height: 6, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 32, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                                    shouldInterpolate: false, intent: .defaultIntent)!
                // A pixel of the source, or between two of them.
                func color(_ x: Int, _ y: Int) -> [Int] { [15 + x * 30, 10 + y * 40, (x + y) % 2 * 200] }
                func check(_ insets: UIEdgeInsets, _ width: Int, _ height: Int,
                           row: [[Int]], column: [[Int]], _ line: UInt = #line) {
                    let view = UIImageView(frame: CGRect(x: 0, y: 0, width: width, height: height))
                    view.image = UIImage(cgImage: image).resizableImage(withCapInsets: insets, resizingMode: .tile)
                    let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ctx.translateBy(x: 0, y: CGFloat(height))
                    ctx.scaleBy(x: 1, y: -1)
                    view.layer.render(in: ctx)
                    let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                    func read(_ x: Int, _ y: Int) -> [Int] { (0..<3).map { Int(pixels[(y * width + x) * 4 + $0]) } }
                    let actual = (0..<width).map { read($0, height / 2) } + (0..<height).map { read(width / 2, $0) }
                    let close = zip(actual, row + column).allSatisfy { pair in
                        zip(pair.0, pair.1).allSatisfy { abs($0 - $1) <= 2 }
                    }
                    precondition(actual.count == row.count + column.count && close, "line \\(line): \\(actual)")
                }
                let left = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 0)
                let right = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 8)
                let top = UIEdgeInsets(top: 6, left: 0, bottom: 0, right: 0)
                let bottom = UIEdgeInsets(top: 0, left: 0, bottom: 6, right: 0)
                let firstRow = (0..<8).map { color($0, 0) }
                check(left, 16, 12, row: firstRow + Array(repeating: color(7, 0), count: 8),
                      column: (0..<12).map { color(7, $0 % 6) })
                check(right, 16, 12, row: Array(repeating: color(0, 0), count: 8) + firstRow,
                      column: (0..<12).map { color(0, $0 % 6) })
                check(top, 16, 12, row: (0..<16).map { color($0 % 8, 5) },
                      column: (0..<6).map { color(0, $0) } + Array(repeating: color(0, 5), count: 6))
                check(bottom, 16, 12, row: (0..<16).map { color($0 % 8, 0) },
                      column: Array(repeating: color(0, 0), count: 6) + (0..<6).map { color(0, $0) })
                let cut = (0..<5).map { color($0, 2) }
                let down = (0..<4).map { color(2, $0) }
                check(left, 5, 4, row: cut, column: down)
                check(top, 5, 4, row: cut, column: down)
                check(right, 5, 4, row: (0..<5).map { [30 + $0 * 30, 90, 100] },
                      column: (0..<4).map { [90, 10 + $0 * 40, 100] })
                check(bottom, 5, 4, row: (0..<5).map { [15 + $0 * 30, 110, 100] },
                      column: (0..<4).map { [75, 30 + $0 * 40, 100] })
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "image-view-tiled-outer-cap", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testImageViewZeroCapCenterStretchesBoundaryPixel() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                var bytes: [UInt8] = []
                for y in 0..<32 {
                    for x in 0..<32 {
                        bytes += [UInt8(x * 73 % 256), UInt8(y * 101 % 256), 64, 255]
                    }
                }
                let image = CGImage(width: 32, height: 32, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 128, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                                    shouldInterpolate: true, intent: .defaultIntent)!
                let caps = UIEdgeInsets(top: 16, left: 16, bottom: 16, right: 16)
                let view = UIImageView(frame: CGRect(x: 0, y: 0, width: 96, height: 80))
                view.image = UIImage(cgImage: image).resizableImage(withCapInsets: caps)
                let ctx = CGContext(data: nil, width: 96, height: 80, bitsPerComponent: 8,
                                    bytesPerRow: 384, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                ctx.translateBy(x: 0, y: 80)
                ctx.scaleBy(x: 1, y: -1)
                view.layer.render(in: ctx)
                let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                func expect(_ x: Int, _ y: Int, channel: Int, value: Int) {
                    precondition(abs(Int(pixels[y * ctx.bytesPerRow + x * 4 + channel]) - value) <= 2)
                }
                // LayerContents U21's zero-boundary trace stretches the centered source pixel.
                let horizontal = [(15, 71), (20, 76), (28, 81), (36, 90), (44, 108),
                                  (52, 125), (60, 134), (68, 139), (80, 144)]
                for (x, value) in horizontal { expect(x, 40, channel: 0, value: value) }
                let vertical = [(15, 235), (20, 226), (28, 216), (39, 158),
                                (40, 157), (48, 118), (56, 89), (64, 80)]
                for (y, value) in vertical { expect(48, y, channel: 1, value: value) }
                func expectOpaqueCoverage() {
                    for y in 0..<80 {
                        for x in 0..<96 { precondition(pixels[y * ctx.bytesPerRow + x * 4 + 3] == 255) }
                    }
                }
                expectOpaqueCoverage()
                ctx.clear(view.bounds)
                view.image = UIImage(cgImage: image).resizableImage(withCapInsets:
                    UIEdgeInsets(top: 8, left: 16, bottom: 8, right: 16))
                view.layer.render(in: ctx)
                for (x, value) in horizontal { expect(x, 40, channel: 0, value: value) }
                expectOpaqueCoverage()
                ctx.clear(view.bounds)
                view.image = UIImage(cgImage: image).resizableImage(withCapInsets:
                    UIEdgeInsets(top: 16, left: 8, bottom: 16, right: 8))
                view.layer.render(in: ctx)
                for (y, value) in vertical { expect(48, y, channel: 1, value: value) }
                expectOpaqueCoverage()
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "zero-cap-center", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testImageViewNarrowCapCentersAtNaturalHeight() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                func check(pixelHeight: Int, verticalCap: Int, horizontalCap: Int = 16,
                           scale: CGFloat = 3) {
                    let bytes = Data(Array(repeating: [UInt8(17), 41, 83, 255], count: 32 * pixelHeight).flatMap { $0 })
                    let image = CGImage(width: 32, height: pixelHeight, bitsPerComponent: 8, bitsPerPixel: 32,
                                        bytesPerRow: 128, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                        provider: CGDataProvider(data: bytes as CFData)!, decode: nil,
                                        shouldInterpolate: true, intent: .defaultIntent)!
                    let caps = UIEdgeInsets(top: CGFloat(verticalCap) / scale, left: CGFloat(horizontalCap) / scale,
                                            bottom: CGFloat(verticalCap) / scale, right: CGFloat(horizontalCap) / scale)
                    let view = UIImageView(image: UIImage(cgImage: image, scale: scale, orientation: .up)
                        .resizableImage(withCapInsets: caps))
                    view.frame = CGRect(x: 0, y: 0, width: 100, height: CGFloat(pixelHeight) / scale)
                    let width = Int(100 * scale)
                    let ctx = CGContext(data: nil, width: width, height: pixelHeight, bitsPerComponent: 8,
                                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ctx.translateBy(x: 0, y: CGFloat(pixelHeight))
                    ctx.scaleBy(x: scale, y: -scale)
                    view.layer.render(in: ctx)
                    let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                    for y in 0..<pixelHeight {
                        for x in 0..<width {
                            let offset = y * ctx.bytesPerRow + x * 4
                            precondition((0..<4).map { pixels[offset + $0] } == [17, 41, 83, 255])
                        }
                    }
                }
                // Both axes have zero centers, or only the horizontal one does.
                check(pixelHeight: 32, verticalCap: 16)
                check(pixelHeight: 60, verticalCap: 30)
                check(pixelHeight: 96, verticalCap: 48)
                check(pixelHeight: 12, verticalCap: 5)
                // Nonempty one- and two-pixel centers at a natural device height.
                check(pixelHeight: 33, verticalCap: 16, horizontalCap: 8, scale: 1)
                check(pixelHeight: 12, verticalCap: 5, horizontalCap: 8, scale: 1)
                check(pixelHeight: 3, verticalCap: 1, horizontalCap: 8, scale: 1)
                check(pixelHeight: 33, verticalCap: 16, horizontalCap: 8)
                check(pixelHeight: 12, verticalCap: 5, horizontalCap: 8)
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "natural-height-cap-centers", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testImageViewCapsKeepOpaqueCoverageAtFractionalBoundaries() throws {
        let build = try ModuleBuild.made()
        let source = """
            import Foundation
            import UIKit
            @MainActor func verify() {
                var bytes: [UInt8] = []
                for y in 0..<32 {
                    for x in 0..<32 {
                        bytes += [UInt8(x * 73 % 256), UInt8(y * 101 % 256), 64, 255]
                    }
                }
                let image = CGImage(width: 32, height: 32, bitsPerComponent: 8, bitsPerPixel: 32,
                                    bytesPerRow: 128, space: CGColorSpaceCreateDeviceRGB(),
                                    bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                                    provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                                    shouldInterpolate: true, intent: .defaultIntent)!
                let view = UIImageView(image: UIImage(cgImage: image).resizableImage(withCapInsets:
                    UIEdgeInsets(top: 8, left: 8, bottom: 8, right: 8)))
                func check(size: CGSize, mode: UIView.ContentMode, width: Int, height: Int,
                           interiorX: Range<Int>, interiorY: Range<Int>) {
                    view.frame = CGRect(origin: .zero, size: size)
                    view.contentMode = mode
                    let ctx = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                    ctx.translateBy(x: 0, y: CGFloat(height))
                    ctx.scaleBy(x: 1, y: -1)
                    view.layer.render(in: ctx)
                    let pixels = ctx.data!.assumingMemoryBound(to: UInt8.self)
                    for y in interiorY {
                        for x in interiorX { precondition(pixels[y * ctx.bytesPerRow + x * 4 + 3] == 255) }
                    }
                }
                check(size: CGSize(width: 33, height: 33), mode: .center,
                      width: 33, height: 33, interiorX: 1..<32, interiorY: 1..<32)
                check(size: CGSize(width: 96.5, height: 80.5), mode: .scaleToFill,
                      width: 97, height: 81, interiorX: 0..<96, interiorY: 0..<80)
                check(size: CGSize(width: 24.5, height: 25.5), mode: .scaleToFill,
                      width: 25, height: 26, interiorX: 0..<24, interiorY: 0..<25)
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "fractional-cap-coverage", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testTransparencyLayerSharesGraphicsStateStack() throws {
        let build = try ModuleBuild.made()
        let source = """
            import CoreGraphics
            func bitmap() -> CGContext {
                CGContext(data: nil, width: 16, height: 16, bitsPerComponent: 8,
                          bytesPerRow: 64, space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func expectAlpha(_ ctx: CGContext, _ expected: Int) {
                let bytes = ctx.data!.assumingMemoryBound(to: UInt8.self)
                precondition(abs(Int(bytes[8 * ctx.bytesPerRow + 8 * 4 + 3]) - expected) <= 1)
            }
            let rect = CGRect(x: 0, y: 0, width: 16, height: 16)
            let saved = bitmap()
            saved.setAlpha(0.5)
            saved.translateBy(x: 0, y: 1)
            saved.beginTransparencyLayer(auxiliaryInfo: nil)
            saved.setAlpha(0.25)
            saved.translateBy(x: 0, y: 2)
            saved.saveGState()
            saved.setAlpha(0.75)
            saved.translateBy(x: 0, y: 3)
            saved.fill(rect)
            saved.endTransparencyLayer()
            precondition(saved.ctm.ty == 3)
            expectAlpha(saved, 48)
            saved.restoreGState()
            precondition(saved.ctm.ty == 1)

            let restored = bitmap()
            restored.setAlpha(0.8)
            restored.translateBy(x: 0, y: 1)
            restored.saveGState()
            restored.setAlpha(0.5)
            restored.translateBy(x: 0, y: 2)
            restored.beginTransparencyLayer(auxiliaryInfo: nil)
            restored.translateBy(x: 0, y: 3)
            restored.restoreGState()
            precondition(restored.ctm.ty == 3)
            restored.fill(rect)
            restored.endTransparencyLayer()
            precondition(restored.ctm.ty == 1)
            expectAlpha(restored, 102)
            restored.restoreGState()
            precondition(restored.ctm.ty == 1)
            """
        let compiled = try build.compile(source, name: "transparency-state", with: build.below)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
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
    /// Re-exported modules contribute their own symbols to UIKit's graphs. Source locations
    /// identify the declarations and extensions that originate in UIKit itself.
    func testTheModuleDeclaresOnlyDocumentedPublicSymbols() throws {
        let build = try ModuleBuild.made()
        let (_, graph) = try SymbolGraph.read(build.module)
        XCTAssertEqual(graph.module.name, "UIKit")
        XCTAssertTrue(graph.symbols.contains { $0.names.title == "CATransform3D" })
        XCTAssertEqual(try undocumentedSymbols(in: build.module, sources: repository.appendingPathComponent("Sources/UIKit")), [])
    }

    func testTheModuleDeclaresExactlyTheDocumentedUIColorSymbols() throws {
        let build = try ModuleBuild.made()
        let docs = try apiDocs()
        let expected = docs.symbols.filter { $0.area == "UIKit/UIColor" && $0.kind != "conformance" }
            .map(\.name).sorted()
        XCTAssertFalse(expected.isEmpty)
        XCTAssertEqual(Set(expected).count, expected.count)
        let declared = try declaredSymbols(in: build.module, sources: repository.appendingPathComponent("Sources/UIKit"))
        let otherAreas = Set(docs.symbols.filter { $0.area != "UIKit/UIColor" }.map(\.name))
        XCTAssertEqual(declared.filter { !otherAreas.contains($0) }, expected)
    }

    private struct APIDocs: Decodable {
        struct Entry: Decodable {
            var name: String
            var kind: String
            var area: String
        }

        var module: String
        var symbols: [Entry]
    }

    private func apiDocs() throws -> APIDocs {
        let inventory = repository.appendingPathComponent("api-docs/UIKit.json")
        guard try inventory.resourceValues(forKeys: [.isRegularFileKey]).isRegularFile == true else {
            throw TestFailure(description: "\(inventory.path) is not a regular file")
        }
        let docs = try JSONDecoder().decode(APIDocs.self, from: Data(contentsOf: inventory))
        guard docs.module == "UIKit" else {
            throw TestFailure(description: "\(inventory.path) describes \(docs.module), expected UIKit")
        }
        return docs
    }

    private func undocumentedSymbols(in output: URL, sources: URL) throws -> [String] {
        let documented = Set(try apiDocs().symbols.map(\.name))
        return try declaredSymbols(in: output, sources: sources).filter { !documented.contains($0) }
    }

    private func declaredSymbols(in output: URL, sources: URL) throws -> [String] {
        let (files, _) = try SymbolGraph.read(output)
        let prefix = sources.standardizedFileURL.path + "/"
        var names: [String] = []
        for file in files {
            let path = output.appendingPathComponent("symbols").appendingPathComponent(file)
            let graph = try JSONDecoder().decode(SymbolGraph.self, from: Data(contentsOf: path))
            for symbol in graph.symbols {
                if let uri = symbol.location?.uri, let location = URL(string: uri), location.isFileURL,
                   location.standardizedFileURL.path.hasPrefix(prefix) {
                    names.append(symbol.pathComponents.joined(separator: "."))
                }
            }
        }
        return names.sorted()
    }

    /// The graph does show a public declaration when there is one, and an extension of a type of
    /// another module as a second file. Both undocumented declarations fail the inventory check.
    func testTheSymbolGraphShowsPublicDeclarations() throws {
        let build = try ModuleBuild.made()
        let declared = try build.build(["One.swift": "public func nashiDeclared() {}\nfunc notPublic() {}\n"], name: "declared")
        XCTAssertTrue(declared.ended.silentSuccess, declared.ended.everything)
        let one = try SymbolGraph.read(declared.out)
        XCTAssertEqual(one.files, ["UIKit.symbols.json"])
        XCTAssertEqual(one.graph.symbols.map(\.names.title), ["nashiDeclared()"])
        let declaredSources = declared.out.deletingLastPathComponent().appendingPathComponent("sources")
        XCTAssertEqual(try declaredSymbols(in: declared.out, sources: declaredSources), ["nashiDeclared()"])
        XCTAssertEqual(try undocumentedSymbols(in: declared.out, sources: declaredSources), ["nashiDeclared()"])

        let extended = try build.build(["Two.swift": "extension Int { public func nashiExtended() {} }\n"], name: "extended")
        XCTAssertTrue(extended.ended.silentSuccess, extended.ended.everything)
        let two = try SymbolGraph.read(extended.out)
        XCTAssertEqual(two.files, ["UIKit.symbols.json", "UIKit@Swift.symbols.json"])
        XCTAssertEqual(two.graph.symbols.map(\.names.title), [])
        let extendedSources = extended.out.deletingLastPathComponent().appendingPathComponent("sources")
        XCTAssertEqual(try declaredSymbols(in: extended.out, sources: extendedSources), ["Int.nashiExtended()"])
        XCTAssertEqual(try undocumentedSymbols(in: extended.out, sources: extendedSources), ["Int.nashiExtended()"])
    }

    func testDocumentedPublicDeclarationPassesTheInventoryCheck() throws {
        let build = try ModuleBuild.made()
        let documented = try build.build(["One.swift": "public class UIView {}\n"], name: "documented")
        XCTAssertTrue(documented.ended.silentSuccess, documented.ended.everything)
        let sources = documented.out.deletingLastPathComponent().appendingPathComponent("sources")
        XCTAssertEqual(try declaredSymbols(in: documented.out, sources: sources), ["UIView"])
        XCTAssertEqual(try undocumentedSymbols(in: documented.out, sources: sources), [])
    }

    func testTheSymbolGraphOmitsUnderscoredAndUnavailableDeclarations() throws {
        let build = try ModuleBuild.made()
        let fixture = try build.build(["One.swift": """
            open class Base {
                public required init?(coder: Int) {}
                open func f() {}
                open func g() {}
            }
            public class Sub: Base {
                @available(*, unavailable, message: "fixture")
                public required init?(coder: Int) { fatalError() }
                @available(iOS, unavailable) public override func f() {}
                public override func g() {}
                public func _hidden() {}
                public func label(_hidden x: Int) {}
                public func internalName(_ _hidden: Int) {}
                public func visible(_ x: Int) {}
            }
            public struct Key: Error {
                public var _domain: String { String(0) }
            }
            @available(*, unavailable) public struct Unavailable {
                public func member() {}
            }
            @available(macOS, unavailable) public func macUnavailable() {}
            """], name: "graph-visibility")
        XCTAssertTrue(fixture.ended.silentSuccess, fixture.ended.everything)
        let sources = fixture.out.deletingLastPathComponent().appendingPathComponent("sources")
        XCTAssertEqual(try declaredSymbols(in: fixture.out, sources: sources), [
            "Base", "Base.f()", "Base.g()", "Base.init(coder:)", "Key", "Sub", "Sub.g()",
            "Sub.visible(_:)", "macUnavailable()"
        ])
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
        let command = [moduleTool, "--frameworks", build.frameworks.path, "--out", out.path, "--sources", sources.path,
                       "--timeout", String(hungBuildSeconds)]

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

final class UIKitAppLaunchTests: XCTestCase {
    // Check the documented launch sequence (AppLaunch D6–D12, D28) and the resulting root hierarchy.
    // The relative order of activation and appearance is unspecified in the documentation.
    func testBothApplicationEntryPoints() throws {
        let build = try ModuleBuild.made()
        let trace = """
            import UIKit
            import Glibc

            @MainActor
            final class Trace {
                static let shared = Trace()
                var launch: [String] = []
                var appearance: [String] = []

                func finishIfReady() {
                    guard launch.last == "activeNote", appearance.last == "didAppear" else { return }
                    precondition(launch == ["will", "did", "finishNote", "active", "activeNote"])
                    precondition(appearance == ["load", "didLoad", "willAppear", "isAppearing",
                                                "willLayout", "didLayout", "didAppear"])
                    print("launch verified")
                    exit(0)
                }
            }

            final class Controller: UIViewController {
                override func loadView() {
                    Trace.shared.appearance.append("load")
                    super.loadView()
                }
                override func viewDidLoad() { Trace.shared.appearance.append("didLoad") }
                override func viewWillAppear(_ animated: Bool) { Trace.shared.appearance.append("willAppear") }
                override func viewIsAppearing(_ animated: Bool) { Trace.shared.appearance.append("isAppearing") }
                override func viewWillLayoutSubviews() { Trace.shared.appearance.append("willLayout") }
                override func viewDidLayoutSubviews() { Trace.shared.appearance.append("didLayout") }
                override func viewDidAppear(_ animated: Bool) {
                    Trace.shared.appearance.append("didAppear")
                    precondition(view.window?.rootViewController === self)
                    Trace.shared.finishIfReady()
                }
            }
            """
        let delegate = """
            final class LaunchDelegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?

                override init() {
                    super.init()
                    precondition(UIApplication.shared.applicationState == .background)
                    precondition(UIApplication.shared.connectedScenes.isEmpty)
                    NotificationCenter.default.addObserver(self, selector: #selector(finished(_:)),
                        name: UIApplication.didFinishLaunchingNotification, object: nil)
                    NotificationCenter.default.addObserver(self, selector: #selector(active(_:)),
                        name: UIApplication.didBecomeActiveNotification, object: nil)
                }

                func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(app === UIApplication.shared && app.delegate === self)
                    precondition(app.applicationState == .inactive)
                    precondition(app.connectedScenes.first?.activationState == .foregroundInactive)
                    precondition(options == nil)
                    Trace.shared.launch.append("will")
                    return true
                }

                func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(app === UIApplication.shared && app.delegate === self)
                    precondition(app.applicationState == .inactive)
                    precondition(app.connectedScenes.first?.activationState == .foregroundInactive)
                    precondition(options == nil)
                    Trace.shared.launch.append("did")
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let controller = Controller()
                    self.window = window
                    window.rootViewController = controller
                    window.makeKeyAndVisible()
                    precondition(window.isKeyWindow && !window.isHidden)
                    precondition(controller.view.window === window && controller.view.frame == window.bounds)
                    return true
                }

                @objc private func finished(_ note: Notification) {
                    precondition(note.object as? UIApplication === UIApplication.shared)
                    precondition(note.userInfo == nil)
                    Trace.shared.launch.append("finishNote")
                }

                func applicationDidBecomeActive(_ application: UIApplication) {
                    precondition(application === UIApplication.shared && application.applicationState == .active)
                    Trace.shared.launch.append("active")
                }

                @objc private func active(_ note: Notification) {
                    Trace.shared.launch.append("activeNote")
                    Trace.shared.finishIfReady()
                }
            }
            """
        for useMain in [false, true] {
            let source = useMain
                ? trace + "\n@main\n" + delegate
                : trace + "\n" + delegate + "\n_ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(LaunchDelegate.self))"
            let compiled = try build.compile(source, name: "launch-\(useMain)", with: build.flags, parseAsLibrary: useMain)
            XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
            let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, ran.everything)
            XCTAssertFalse(ran.signalled, ran.everything)
            XCTAssertEqual(ran.output, "launch verified\n")
        }
    }

    // docs/spec/UIKit/UIApplication.md D2–D5 and D8: the transitions the host asks of an app without scenes.
    func testLifeCycleTransitionsOfASceneLessApp() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import UIKit
            import Glibc

            @main final class AppDelegate: UIResponder, UIApplicationDelegate {
                var events: [String] = []
                var returnsAtOnce = false

                func note(_ name: String) {
                    let app = UIApplication.shared
                    events.append("\\(name) \\(app.applicationState.rawValue) \\(app.connectedScenes.first!.activationState.rawValue)")
                }

                func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    for name in [UIApplication.willResignActiveNotification, UIApplication.didEnterBackgroundNotification,
                                 UIApplication.willEnterForegroundNotification, UIApplication.didBecomeActiveNotification,
                                 UIApplication.willTerminateNotification] {
                        NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notification in
                            precondition(notification.userInfo == nil)
                            let posted = notification.name.rawValue
                            let fromApplication = notification.object as AnyObject? === app
                            MainActor.assumeIsolated {
                                precondition(fromApplication)
                                self.note(posted)
                            }
                        }
                    }
                    return true
                }

                func applicationDidBecomeActive(_ app: UIApplication) {
                    note("active")
                    guard events.count == 1 else { return }
                    RunLoop.main.perform { MainActor.assumeIsolated { self.run() } }
                }

                func run() {
                    let app = UIApplication.shared
                    events = []
                    app.enterForeground()
                    precondition(events.isEmpty)
                    app.enterBackground()
                    app.enterBackground()
                    app.enterForeground()
                    app.terminate()
                    precondition(events == [
                        "resign 0 1", "UIApplicationWillResignActiveNotification 0 1",
                        "background 2 2", "UIApplicationDidEnterBackgroundNotification 2 2",
                        "UIApplicationWillEnterForegroundNotification 2 2", "foreground 2 2",
                        "active 0 0", "UIApplicationDidBecomeActiveNotification 0 0",
                        "terminate 0 0", "UIApplicationWillTerminateNotification 0 0"
                    ], "\\(events)")
                    // A callback that comes back ends the way out.
                    events = []
                    returnsAtOnce = true
                    app.enterBackground()
                    precondition(events == [
                        "resign 0 1", "UIApplicationWillEnterForegroundNotification 0 1", "foreground 0 1",
                        "active 0 0", "UIApplicationDidBecomeActiveNotification 0 0",
                        "UIApplicationWillResignActiveNotification 0 0"
                    ], "\\(events)")
                    print("transitions verified")
                    exit(0)
                }

                func applicationWillResignActive(_ app: UIApplication) {
                    note("resign")
                    if returnsAtOnce { app.enterForeground() }
                }
                func applicationDidEnterBackground(_ app: UIApplication) { note("background") }
                func applicationWillEnterForeground(_ app: UIApplication) { note("foreground") }
                func applicationWillTerminate(_ app: UIApplication) { note("terminate") }
            }
            """
        let compiled = try build.compile(source, name: "life-cycle", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "transitions verified\n")
    }

    // With scenes the application posts its notifications and hears only of its end (D1, D5, D8).
    func testLifeCycleTransitionsOfAnAppWithScenes() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI", "-module-name", "SceneLifeCycle"]
        let source = """
            import UIKit
            import Glibc

            @MainActor enum Trace { static var events: [String] = [] }

            @MainActor func note(_ name: String) {
                let app = UIApplication.shared
                Trace.events.append("\\(name) \\(app.applicationState.rawValue) \\(app.connectedScenes.first!.activationState.rawValue)")
            }

            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                func sceneWillEnterForeground(_ scene: UIScene) { note("sceneForeground") }
                func sceneDidBecomeActive(_ scene: UIScene) { note("sceneActive") }
                func sceneWillResignActive(_ scene: UIScene) { note("sceneResign") }
            }

            @main final class AppDelegate: UIResponder, UIApplicationDelegate {
                var started = false

                func application(_ app: UIApplication, configurationForConnecting session: UISceneSession,
                                 options: UIScene.ConnectionOptions) -> UISceneConfiguration {
                    let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
                    configuration.delegateClass = SceneDelegate.self
                    for name in [UIApplication.willResignActiveNotification, UIApplication.didEnterBackgroundNotification,
                                 UIApplication.willEnterForegroundNotification, UIApplication.didBecomeActiveNotification,
                                 UIApplication.willTerminateNotification] {
                        NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notification in
                            let posted = notification.name.rawValue
                            MainActor.assumeIsolated {
                                note(posted)
                                if posted == "UIApplicationDidBecomeActiveNotification" && !self.started {
                                    self.started = true
                                    RunLoop.main.perform { MainActor.assumeIsolated { self.run() } }
                                }
                            }
                        }
                    }
                    return configuration
                }

                func applicationWillResignActive(_ app: UIApplication) { preconditionFailure("resign") }
                func applicationDidEnterBackground(_ app: UIApplication) { preconditionFailure("background") }
                func applicationWillEnterForeground(_ app: UIApplication) { preconditionFailure("foreground") }
                func applicationDidBecomeActive(_ app: UIApplication) { preconditionFailure("active") }
                func applicationWillTerminate(_ app: UIApplication) { note("terminate") }

                func run() {
                    let app = UIApplication.shared
                    Trace.events = []
                    app.enterBackground()
                    app.enterForeground()
                    app.terminate()
                    precondition(Trace.events == [
                        "sceneResign 0 0", "UIApplicationWillResignActiveNotification 0 1",
                        "UIApplicationDidEnterBackgroundNotification 2 2",
                        "sceneForeground 2 2", "UIApplicationWillEnterForegroundNotification 2 2",
                        "sceneActive 1 0", "UIApplicationDidBecomeActiveNotification 0 0",
                        "terminate 0 0", "UIApplicationWillTerminateNotification 0 0"
                    ], "\\(Trace.events)")
                    // Settings leaves an app with scenes resigned; the host brings it back.
                    Trace.events = []
                    app.open(URL(string: UIApplication.openSettingsURLString)!, options: [:]) { opened in
                        precondition(opened)
                        note("opened")
                        app.enterForeground()
                        precondition(Trace.events == [
                            "sceneResign 0 0", "UIApplicationWillResignActiveNotification 0 1", "opened 1 1",
                            "sceneActive 1 0", "UIApplicationDidBecomeActiveNotification 0 0"
                        ], "\\(Trace.events)")
                        print("scene transitions verified")
                        exit(0)
                    }
                }
            }
            """
        let compiled = try build.compile(source, name: "scene-life-cycle", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "scene transitions verified\n")
    }

    // Retained scroll-view insets must be determined by hierarchy and geometry,
    // independent of whether a client has read the safe-area property.
    func testSafeAreaRetentionDoesNotDependOnReading() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit

            @main
            struct SafeAreaTest {
                @MainActor static func main() {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    window.isHidden = false
                    let parent = UIView(frame: window.bounds)
                    window.addSubview(parent)

                    let readPlain = UIView(frame: parent.bounds)
                    let unreadPlain = UIView(frame: parent.bounds)
                    parent.addSubview(readPlain)
                    parent.addSubview(unreadPlain)
                    let plainInset = readPlain.safeAreaInsets
                    precondition(plainInset != .zero)
                    readPlain.removeFromSuperview()
                    unreadPlain.removeFromSuperview()
                    precondition(readPlain.safeAreaInsets == plainInset)
                    precondition(unreadPlain.safeAreaInsets == plainInset)

                    let readScroll = UIScrollView(frame: parent.bounds)
                    let unreadScroll = UIScrollView(frame: parent.bounds)
                    for scroll in [readScroll, unreadScroll] {
                        scroll.contentSize = CGSize(width: 600, height: 900)
                        parent.addSubview(scroll)
                    }
                    let original = readScroll.safeAreaInsets
                    precondition(original != .zero)
                    parent.frame.origin.y += 20
                    window.layoutIfNeeded()
                    let moved = readScroll.safeAreaInsets
                    precondition(moved != original)
                    parent.frame.origin.y = 0
                    precondition(readScroll.safeAreaInsets == moved)
                    precondition(unreadScroll.safeAreaInsets == moved)

                    readScroll.removeFromSuperview()
                    unreadScroll.removeFromSuperview()
                    precondition(readScroll.safeAreaInsets == moved)
                    precondition(unreadScroll.safeAreaInsets == moved)
                    precondition(readScroll.adjustedContentInset == unreadScroll.adjustedContentInset)
                }
            }
            """
        let compiled = try build.compile(source, name: "safe-area-retention", with: build.flags, parseAsLibrary: true)
        guard compiled.ended.silentSuccess else {
            XCTFail(compiled.ended.everything)
            return
        }
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testAdjustedInsetCallbackForTransformAndAnchorChanges() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit

            @MainActor
            final class InsetObserver: UIScrollView {
                var events: [(UIEdgeInsets, CGPoint)] = []
                override func adjustedContentInsetDidChange() {
                    events.append((adjustedContentInset, contentOffset))
                }
            }

            @main
            struct InsetCallbackTest {
                @MainActor static func main() {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    window.isHidden = false
                    let observer = InsetObserver(frame: CGRect(x: 0, y: 0,
                        width: window.bounds.width, height: 360))
                    observer.contentSize = CGSize(width: 600, height: 900)
                    window.addSubview(observer)
                    window.layoutIfNeeded()

                    func verifyChange(_ change: () -> Void) {
                        let previous = observer.adjustedContentInset
                        observer.events.removeAll()
                        change()
                        let current = observer.adjustedContentInset
                        precondition(current != previous)
                        precondition(observer.events.count == 1)
                        precondition(observer.events[0].0 == current)
                        precondition(observer.events[0].1 == observer.contentOffset)
                        precondition(observer.contentOffset.y == -current.top)
                        window.layoutIfNeeded()
                        precondition(observer.events.count == 1)
                    }
                    verifyChange { observer.transform = CGAffineTransform(translationX: 0, y: 100) }
                    verifyChange { observer.transform = .identity }
                    verifyChange { observer.anchorPoint = CGPoint(x: 0.5, y: 0.2) }
                    verifyChange { observer.anchorPoint = CGPoint(x: 0.5, y: 0.5) }
                }
            }
            """
        let compiled = try build.compile(source, name: "inset-callback-geometry", with: build.flags, parseAsLibrary: true)
        guard compiled.ended.silentSuccess else {
            XCTFail(compiled.ended.everything)
            return
        }
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testReentrantRootReplacementStopsStalePresentation() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit

            final class MovingView: UIView {
                var onWillMove: (() -> Void)?
                var onDidMove: (() -> Void)?
                override func willMove(toSuperview newSuperview: UIView?) {
                    if newSuperview != nil {
                        let action = onWillMove
                        onWillMove = nil
                        action?()
                    }
                }
                override func didMoveToSuperview() {
                    if superview != nil {
                        let action = onDidMove
                        onDidMove = nil
                        action?()
                    }
                }
            }

            final class KeyWindow: UIWindow {
                var onResign: (() -> Void)?
                var events: [String] = []
                var becomeKeyStates: [Bool] = []
                override func resignKey() {
                    events.append("resign")
                    let action = onResign
                    onResign = nil
                    action?()
                }
                override func becomeKey() {
                    becomeKeyStates.append(isKeyWindow)
                    events.append("become")
                }
            }

            final class Controller: UIViewController {
                var hook: ((String) -> Void)?
                var movingView: MovingView?
                var events: [String] = []
                func observe(_ name: String) {
                    events.append(name)
                    hook?(name)
                }
                override func loadView() {
                    if let movingView { view = movingView } else { super.loadView() }
                    observe("load")
                }
                override func viewDidLoad() { observe("didLoad") }
                override func viewWillAppear(_ animated: Bool) { observe("willAppear") }
                override func viewIsAppearing(_ animated: Bool) { observe("isAppearing") }
                override func viewWillLayoutSubviews() { observe("willLayout") }
                override func viewDidLayoutSubviews() { observe("didLayout") }
                override func viewDidAppear(_ animated: Bool) { observe("didAppear") }
            }

            @MainActor func verify() {
                let events = ["load", "didLoad", "willAppear", "isAppearing", "willLayout", "didLayout", "didAppear"]
                for stage in ["load", "didLoad", "willAppear", "isAppearing", "willLayout", "didLayout"] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let old = Controller()
                    let replacement = Controller()
                    old.hook = { name in
                        if name == stage { window.rootViewController = replacement }
                    }
                    window.rootViewController = old
                    window.makeKeyAndVisible()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    let last: String
                    switch stage {
                    case "load", "didLoad": last = "didLoad"
                    case "willAppear": last = "didAppear"
                    default: last = "didLayout"
                    }
                    precondition(old.events == Array(events.prefix(through: events.firstIndex(of: last)!)), "stage: \\(stage), events: \\(old.events)")
                    if stage == "willAppear" {
                        precondition(old.viewIfLoaded?.window === window && window.subviews.count == 2)
                    } else {
                        precondition(old.viewIfLoaded?.superview == nil)
                    }
                    precondition(window.rootViewController === replacement)
                    precondition(replacement.view.window === window)
                    precondition(replacement.events == events)
                    old.hook = nil
                    window.isHidden = true
                    window.rootViewController = nil
                }

                // D8: a late attachment still has a single ordered appearance of its own.
                for stage in ["isAppearing", "willLayout", "didLayout", "didAppear"] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let parent = Controller()
                    let child = Controller()
                    parent.hook = { name in
                        guard name == stage else { return }
                        parent.hook = nil
                        parent.addChild(child)
                        parent.view.addSubview(child.view)
                        child.didMove(toParent: parent)
                    }
                    window.rootViewController = parent
                    window.makeKeyAndVisible()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    precondition(child.view.window === window)
                    let appearanceEvents = child.events.filter { ["willAppear", "isAppearing", "didAppear"].contains($0) }
                    precondition(appearanceEvents == ["willAppear", "isAppearing", "didAppear"])
                    let start = child.events.firstIndex(of: "isAppearing")!
                    let end = child.events.firstIndex(of: "didAppear")!
                    let layout = stage == "didAppear" ? child.events[end...] : child.events[start..<end]
                    precondition(layout.contains("willLayout"))
                    precondition(layout.contains("didLayout"))
                    window.isHidden = true
                    window.rootViewController = nil
                }

                // Reentrant loading must leave the presentation relationship consistent.
                for style in [UIModalPresentationStyle.fullScreen, .overFullScreen] {
                    for replacingRoot in [false, true] {
                        let window = UIWindow(frame: UIScreen.main.bounds)
                        let presenter = Controller()
                        let destination = Controller()
                        let other = Controller()
                        window.rootViewController = presenter
                        window.makeKeyAndVisible()
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        destination.modalPresentationStyle = style
                        other.modalPresentationStyle = .overFullScreen
                        destination.hook = { name in
                            guard name == "didLoad" else { return }
                            destination.hook = nil
                            if replacingRoot { window.rootViewController = other }
                            else { presenter.present(other, animated: false) }
                        }
                        presenter.present(destination, animated: false)
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        precondition(destination.presentingViewController == nil && !destination.isBeingPresented)
                        if replacingRoot {
                            precondition(window.rootViewController === other && presenter.presentedViewController == nil)
                        } else {
                            precondition(presenter.presentedViewController === other && other.presentingViewController === presenter)
                            presenter.dismiss(animated: false)
                            RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        }
                        let source = replacingRoot ? other : presenter
                        var completed = false
                        source.present(destination, animated: false) { completed = true }
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        precondition(completed && destination.presentingViewController === source)
                        source.dismiss(animated: false)
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        window.isHidden = true
                        window.rootViewController = nil
                    }
                }

                // P24: a queued presentation survives detachment of the root view.
                for style in [UIModalPresentationStyle.fullScreen, .overFullScreen] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let presenter = Controller()
                    let destination = Controller()
                    destination.modalPresentationStyle = style
                    window.rootViewController = presenter
                    window.makeKeyAndVisible()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    var completed = false
                    presenter.present(destination, animated: false) { completed = true }
                    presenter.view.removeFromSuperview()
                    precondition(presenter.view.window == nil && destination.isBeingPresented)
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    precondition(window.rootViewController === presenter)
                    precondition(presenter.presentedViewController === destination)
                    precondition(destination.presentingViewController === presenter && !destination.isBeingPresented)
                    precondition(completed && destination.view.window === window && presenter.view.window == nil)
                    window.isHidden = true
                    window.rootViewController = nil
                }

                let window = UIWindow(frame: UIScreen.main.bounds)
                let controller = Controller()
                controller.hook = { name in
                    if name == "isAppearing" { window.isHidden = true }
                }
                window.rootViewController = controller
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                precondition(window.isHidden)
                precondition(controller.events == events)
                precondition(controller.view.window === window)
                controller.hook = nil
                window.isHidden = false
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                precondition(controller.view.window === window)
                precondition(controller.events == events)
                window.isHidden = true
                window.rootViewController = nil

                // The first appearance finishes while hidden and is not repeated.
                for hideDuringWillAppear in [true, false] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let controller = Controller()
                    if hideDuringWillAppear {
                        controller.hook = { name in
                            if name == "willAppear" { window.isHidden = true }
                        }
                    }
                    window.rootViewController = controller
                    window.makeKeyAndVisible()
                    if !hideDuringWillAppear { window.isHidden = true }
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    precondition(window.isHidden)
                    precondition(window.isKeyWindow == hideDuringWillAppear)
                    precondition(controller.events == events)
                    precondition(controller.view.window === window)
                    controller.hook = nil
                    window.isHidden = false
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    precondition(controller.view.window === window)
                    precondition(controller.view.frame == window.bounds)
                    precondition(controller.events == events)
                    window.isHidden = true
                    window.rootViewController = nil
                }

                for duringWillMove in [true, false] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let old = Controller()
                    let replacement = Controller()
                    let view = MovingView(frame: .zero)
                    old.movingView = view
                    let replace = { window.rootViewController = replacement }
                    if duringWillMove { view.onWillMove = replace } else { view.onDidMove = replace }
                    window.rootViewController = old
                    window.makeKeyAndVisible()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    precondition(old.events == events)
                    precondition(view.window === window && view.superview != nil)
                    precondition(window.subviews.count == 2)
                    precondition(window.rootViewController === replacement)
                    precondition(replacement.view.window === window)
                    precondition(replacement.events == events)
                    window.isHidden = true
                    window.rootViewController = nil
                }

                for hide in [true, false] {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let controller = Controller()
                    let view = MovingView(frame: .zero)
                    controller.movingView = view
                    view.onDidMove = {
                        if hide { window.isHidden = true } else { window.rootViewController = nil }
                    }
                    window.rootViewController = controller
                    window.makeKeyAndVisible()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                    if hide {
                        precondition(window.isHidden && window.isKeyWindow)
                        precondition(controller.events == events)
                        precondition(view.window === window)
                        window.isHidden = false
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.1))
                        precondition(controller.events == events)
                        precondition(view.window === window)
                    } else {
                        precondition(controller.events == events)
                        precondition(window.rootViewController == nil && view.window === window && view.superview != nil)
                        precondition(window.subviews.count == 2)
                    }
                    window.isHidden = true
                    window.rootViewController = nil
                }

                let first = KeyWindow()
                let second = KeyWindow()
                let third = KeyWindow()
                first.makeKey()
                first.onResign = { third.makeKey() }
                second.makeKey()
                precondition(!first.isKeyWindow && !second.isKeyWindow && third.isKeyWindow)
                precondition(first.events == ["become", "resign"])
                precondition(second.events == ["resign", "become"])
                precondition(third.events == ["become"])
                precondition(first.becomeKeyStates == [true])
                precondition(second.becomeKeyStates == [false])
                precondition(third.becomeKeyStates == [true])
                print("reentrancy verified")
            }
            MainActor.assumeIsolated { verify() }
            """
        let compiled = try build.compile(source, name: "root-reentrancy", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "reentrancy verified\n")
    }
}

// Target-only documented sequence from SceneLifecycle.md D7–D17.
final class SwiftUIAppSceneTests: XCTestCase {
    // A count of the paintings, not a time: docs/spec/SwiftUI/TextContents.md, "Painted texts".
    func testUnchangedTextIsPaintedOnce() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            struct Root: View {
                var title = "title"
                var color = Color.black
                var beside = Color.red
                var width: CGFloat = 200
                var body: some View {
                    VStack {
                        Text(title).foregroundStyle(color).frame(width: width)
                        Text("still")
                        Text("lined").underline()
                        Text("two ") + Text("styles").bold()
                        beside.frame(width: 10, height: 10)
                    }
                }
            }
            @MainActor func verify() {
                let host = UIHostingController(rootView: Root())
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                func painted() -> Int {
                    window.layoutIfNeeded()
                    let context = CGContext(data: nil, width: Int(window.bounds.width), height: Int(window.bounds.height),
                                            bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    host.view.layer.render(in: context)
                    return nashiTextPaintings
                }
                precondition(painted() == 4, "first \\(nashiTextPaintings)")
                precondition(painted() == 4, "again \\(nashiTextPaintings)")
                host.rootView = Root(beside: .blue)
                precondition(painted() == 4, "beside \\(nashiTextPaintings)")
                host.rootView = Root(title: "other", beside: .blue)
                precondition(painted() == 5, "text \\(nashiTextPaintings)")
                host.rootView = Root(title: "other", color: .red, beside: .blue)
                precondition(painted() == 6, "color \\(nashiTextPaintings)")
                host.rootView = Root(title: "other", color: .red, beside: .blue, width: 101)
                precondition(painted() == 6, "width of the same lines \\(nashiTextPaintings)")
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-text-painted-once", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts").path
        let ran = try execute(["/usr/bin/env", "NASHI_SYSTEM_FONT_REGULAR=\(fonts)/LiberationSans-Regular.ttf",
                               "NASHI_SYSTEM_FONT_BOLD=\(fonts)/LiberationSans-Bold.ttf", program.path])
        XCTAssertTrue(ran.silentSuccess, ran.everything)
    }

    func testBlurRasterizationRendersPositiveRadius() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            // An opaque blur of a solid square leaves it as it is (ViewBlur `shape_radii_opaque`), so
            // the opaque case blurs squares of two colors.
            @MainActor func square(_ color: UIColor, _ other: UIColor, twoColors: Bool) -> some View {
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                let image = UIGraphicsImageRenderer(size: CGSize(width: 20, height: 20), format: format).image { context in
                    color.setFill()
                    context.fill(CGRect(x: 0, y: 0, width: 20, height: 20))
                    other.setFill()
                    context.fill(CGRect(x: 10, y: 0, width: 10, height: 20))
                }
                return Group {
                    if twoColors { Image(uiImage: image) } else { Color(color).frame(width: 20, height: 20) }
                }
            }
            @MainActor func verify() {
                let radius = CGFloat(Double(CommandLine.arguments[1])!)
                let opaque = CommandLine.arguments[2] == "opaque"
                let host = UIHostingController(rootView: HStack {
                    Group {
                        square(.blue, .green, twoColors: opaque)
                        square(.green, .blue, twoColors: opaque)
                    }.blur(radius: radius, opaque: opaque)
                })
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                if CommandLine.arguments[3] == "render" {
                    let context = CGContext(data: nil, width: Int(UIScreen.main.bounds.width), height: Int(UIScreen.main.bounds.height), bitsPerComponent: 8,
                                            bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    host.view.layer.render(in: context)
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    var hasColor = false
                    var hasIntermediate = false
                    var mixed = 0
                    for y in 0..<context.height {
                        for x in 0..<context.width {
                            let index = y * context.bytesPerRow + x * 4
                            let red = bytes[index], green = bytes[index + 1], blue = bytes[index + 2]
                            hasColor = hasColor || red != green || green != blue
                            hasIntermediate = hasIntermediate || [red, green, blue].contains { $0 > 0 && $0 < 255 }
                            if [red, green, blue].contains(where: { $0 > 0 && $0 < 255 }) { mixed += 1 }
                        }
                    }
                    precondition(hasColor)
                    if radius > 0 { precondition(hasIntermediate) }
                    // The blur mixes the colors across both squares, not only where they meet.
                    if radius > 0 && opaque { precondition(mixed > 600, "\\(mixed)") }
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-blur-rasterization", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        for opacity in ["transparent", "opaque"] {
            let zero = try execute([program.path, "0", opacity, "render"])
            XCTAssertTrue(zero.silentSuccess, zero.everything)
            let layout = try execute([program.path, "20", opacity, "layout"])
            XCTAssertTrue(layout.silentSuccess, layout.everything)
            let render = try execute([program.path, "20", opacity, "render"])
            XCTAssertTrue(render.silentSuccess, render.everything)
        }
    }

    // The program prints, of what each half of the screen's columns shows, the box of the pixels
    // that are not clear.
    func testBlurRasterizationDrawsViewContentBlurred() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            @MainActor func content(_ kind: String) -> AnyView {
                let square = Color(UIColor.blue).frame(width: 20, height: 20)
                switch kind {
                case "toggle": return AnyView(Toggle(isOn: .constant(true)) { square }.padding(40))
                case "field": return AnyView(TextField("Name", text: .constant("Words")).textFieldStyle(.roundedBorder).padding(40))
                case "scroll": return AnyView(ScrollView { square }.frame(width: 200, height: 100))
                case "effect": return AnyView(square.scaleEffect(2).shadow(radius: 2))
                case "navigation": return AnyView(NavigationStack { square.navigationTitle("Title") })
                case "tabs": return AnyView(TabView { square.tabItem { Text("One") } })
                default: return AnyView(List { Text("Row") })
                }
            }
            @MainActor func verify() {
                let radius = CGFloat(Double(CommandLine.arguments[3])!)
                let host = UIHostingController(rootView: content(CommandLine.arguments[2]).blur(radius: radius))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                host.view.backgroundColor = .clear
                window.layoutIfNeeded()
                if CommandLine.arguments[1] == "render" {
                    let width = Int(UIScreen.main.bounds.width), height = Int(UIScreen.main.bounds.height)
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                            bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    host.view.layer.render(in: context)
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    var partial = 0, drawn = 0
                    var box = [width, height, -1, -1]
                    for y in 0..<height {
                        for x in 0..<width {
                            let alpha = bytes[y * context.bytesPerRow + x * 4 + 3]
                            if alpha == 0 { continue }
                            drawn += 1
                            if alpha < 255 { partial += 1 }
                            box = [min(box[0], x), min(box[1], y), max(box[2], x), max(box[3], y)]
                        }
                    }
                    print(box[0], box[1], box[2], box[3], partial, drawn)
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-blur-view-content", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let fonted = ["/usr/bin/env",
                      "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                      "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                      program.path]
        for kind in ["toggle", "field", "scroll", "effect", "navigation", "tabs", "list"] {
            let layout = try execute(fonted + ["layout", kind, "4"])
            XCTAssertTrue(layout.silentSuccess, "\(kind): \(layout.everything)")
            let sharp = try execute(fonted + ["render", kind, "0"])
            let blurred = try execute(fonted + ["render", kind, "4"])
            for result in [sharp, blurred] {
                XCTAssertEqual(result.status, 0, "\(kind): \(result.everything)")
                XCTAssertFalse(result.signalled, "\(kind): \(result.everything)")
                XCTAssertEqual(result.errors, "", kind)
            }
            let before = sharp.output.split(whereSeparator: \.isWhitespace).compactMap { Int($0) }
            let after = blurred.output.split(whereSeparator: \.isWhitespace).compactMap { Int($0) }
            XCTAssertEqual(before.count, 6, "\(kind): \(sharp.everything)")
            XCTAssertEqual(after.count, 6, "\(kind): \(blurred.everything)")
            guard before.count == 6, after.count == 6 else { continue }
            // Content that fills the screen has no room to spread, only an edge to fade.
            XCTAssertGreaterThan(after[4], before[4], "\(kind): \(before) \(after)")
            if kind == "toggle" || kind == "field" || kind == "effect" {
                XCTAssertLessThan(after[0], before[0], "\(kind): \(before) \(after)")
                XCTAssertLessThan(after[1], before[1], "\(kind): \(before) \(after)")
                XCTAssertGreaterThan(after[2], before[2], "\(kind): \(before) \(after)")
                XCTAssertGreaterThan(after[3], before[3], "\(kind): \(before) \(after)")
            }
        }
    }

    // SwiftUI/ViewBlur O3, O4, O6: the alpha of one row through the middle of a translucent square.
    func testBlurRadiusAnimatesAndABlurredViewLeavesByAScaleTransition() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            @_silgen_name("_NashiHoldAnimationClock") @MainActor func holdClock(_ held: Bool)
            @_silgen_name("_NashiAdvanceAnimationClock") @MainActor func advanceClock(_ seconds: TimeInterval)
            @MainActor final class Driver { var change = {} }
            struct Root: View {
                let driver: Driver
                let leaves: Bool
                let opaque: Bool
                @State private var changed = false
                var square: some View { Color(UIColor.blue).frame(width: 40, height: 40) }
                var body: some View {
                    driver.change = { withAnimation(.linear(duration: 1)) { changed = true } }
                    return ZStack {
                        if !leaves {
                            square.blur(radius: changed ? 20 : 0)
                        } else if !changed {
                            square.blur(radius: 4, opaque: opaque).transition(.scale)
                        }
                    }
                    .frame(width: 200, height: 200).ignoresSafeArea()
                }
            }
            @MainActor func verify() {
                holdClock(true)
                for (leaves, opaque) in [(false, false), (true, false), (true, true)] {
                    let driver = Driver()
                    let host = UIHostingController(rootView: Root(driver: driver, leaves: leaves, opaque: opaque))
                    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
                    window.rootViewController = host
                    window.makeKeyAndVisible()
                    host.view.backgroundColor = .clear
                    window.layoutIfNeeded()
                    // The alpha of the middle row, 100, at these columns. The square covers 80 to 120.
                    func alphas() -> String {
                        window.layoutIfNeeded()
                        let context = CGContext(data: nil, width: 200, height: 200, bitsPerComponent: 8,
                                                bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                        host.view.layer.render(in: context)
                        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                        return [100, 85, 135].map { String(bytes[100 * context.bytesPerRow + $0 * 4 + 3]) }
                            .joined(separator: " ")
                    }
                    let start = alphas()
                    driver.change()
                    window.layoutIfNeeded()
                    advanceClock(0.5)
                    let half = alphas()
                    advanceClock(1)
                    print(start, half, alphas())
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-blur-animated", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ran = try execute([program.path])
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertEqual(ran.errors, "")
        let lines = ran.output.split(separator: "\n").map { $0.split(separator: " ").compactMap { Int($0) } }
        XCTAssertEqual(lines.map(\.count), [9, 9, 9], ran.output)
        guard lines.map(\.count) == [9, 9, 9] else { return }
        // Columns 100, 85 and 135 at the start, half way and at the end. At column 135 a deviation of 10
        // leaves about 15 of 255, and one of 20 about 38.
        let radius = lines[0]
        XCTAssertEqual([radius[0], radius[1], radius[2]], [255, 255, 0], ran.output)
        XCTAssertTrue((12...18).contains(radius[5]), ran.output)
        XCTAssertTrue((34...42).contains(radius[8]), ran.output)
        // Half way the square is half as large, so column 85 is outside it.
        for leaving in [lines[1], lines[2]] {
            XCTAssertTrue(leaving[0] > 240 && leaving[1] > 180, ran.output)
            XCTAssertTrue(leaving[3] > 240 && leaving[4] < 30, ran.output)
            XCTAssertEqual(Array(leaving[6...8]), [0, 0, 0], ran.output)
        }
    }

    func testBlurOpaqueAndInfiniteRadiusFollowTheRecordings() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            @MainActor func verify() {
                let square = Color(UIColor.blue.withAlphaComponent(0.5)).frame(width: 40, height: 40)
                let radius = CGFloat(Double(CommandLine.arguments[1])!)
                let content: AnyView = switch CommandLine.arguments[2] {
                case "clipped": AnyView(square.clipped().blur(radius: 3).blur(radius: radius, opaque: true))
                case "turned": AnyView(square.rotationEffect(.degrees(45)).blur(radius: radius, opaque: true))
                case let mode: AnyView(square.blur(radius: radius, opaque: mode == "opaque"))
                }
                let host = UIHostingController(rootView: content.frame(width: 100, height: 100).ignoresSafeArea())
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.rootViewController = host
                window.makeKeyAndVisible()
                host.view.backgroundColor = .clear
                window.layoutIfNeeded()
                let context = CGContext(data: nil, width: 100, height: 100, bitsPerComponent: 8,
                                        bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                host.view.layer.render(in: context)
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                // The square covers the columns from 30 to 70.
                print([20, 28, 29, 30, 50, 69, 70, 71, 80].map { bytes[50 * context.bytesPerRow + $0 * 4 + 3] }.map(String.init).joined(separator: " "))
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-blur-recorded", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        func alphas(_ radius: String, _ mode: String) throws -> [Int] {
            let ran = try execute([program.path, radius, mode])
            XCTAssertEqual(ran.status, 0, ran.everything)
            XCTAssertEqual(ran.errors, "")
            return ran.output.split(whereSeparator: \.isWhitespace).compactMap { Int($0) }
        }
        let opaque = try alphas("10", "opaque")
        XCTAssertEqual(opaque.count, 9)
        guard opaque.count == 9 else { return }
        XCTAssertEqual(Array(opaque[3...5]), [255, 255, 255], "\(opaque)")
        XCTAssertEqual([opaque[0], opaque[1], opaque[7], opaque[8]], [0, 0, 0, 0], "\(opaque)")
        XCTAssertEqual([opaque[2], opaque[6]], [0, 0], "an opaque blur ends at its bounds: \(opaque)")
        // Around a group that clips, turns or blurs, the cut is still where the square lies.
        for mode in ["clipped", "turned"] {
            XCTAssertEqual(try alphas("10", mode), [0, 0, 0, 255, 255, 255, 0, 0, 0], mode)
        }
        let clear = try alphas("10", "clear")
        XCTAssertTrue(clear.count == 9 && clear[0] > 0 && clear[4] > clear[0] && clear[4] < 128, "\(clear)")
        XCTAssertEqual(try alphas("inf", "clear"), Array(repeating: 0, count: 9))
        let unblurred = [0, 0, 0, 128, 128, 128, 0, 0, 0]
        for radius in ["-10", "-inf", "nan", "0"] { XCTAssertEqual(try alphas(radius, "clear"), unblurred, radius) }
        XCTAssertEqual(try alphas("-inf", "opaque"), unblurred)
        XCTAssertEqual(try alphas("inf", "opaque"), Array(repeating: 0, count: 9))
    }

    func testDefaultRendererFormatPaintsWhatIsDrawn() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            @MainActor func verify() {
                for opaque in [false, true] {
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 1
                    format.opaque = opaque
                    let image = UIGraphicsImageRenderer(size: CGSize(width: 16, height: 4), format: format).image { c in
                        UIColor(red: 1, green: 0, blue: 0, alpha: 1).setFill()
                        c.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
                        c.cgContext.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
                        c.cgContext.fill(CGRect(x: 4, y: 0, width: 4, height: 4))
                        c.cgContext.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
                        c.cgContext.addRect(CGRect(x: 8, y: 0, width: 4, height: 4))
                        c.cgContext.fillPath()
                    }
                    let cg = image.cgImage!
                    let read = CGContext(data: nil, width: 16, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
                                         space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    read.draw(cg, in: CGRect(x: 0, y: 0, width: 16, height: 4))
                    let bytes = read.data!.assumingMemoryBound(to: UInt8.self)
                    let untouched: [UInt8] = [0, 0, 0, opaque ? 255 : 0]
                    let expected: [[UInt8]] = [[255, 0, 0, 255], [0, 255, 0, 255], [0, 0, 255, 255], untouched]
                    for (column, rgba) in expected.enumerated() {
                        let offset = 2 * read.bytesPerRow + (column * 4 + 2) * 4
                        precondition((0..<4).map { bytes[offset + $0] } == rgba, "column \\(column), opaque \\(opaque)")
                    }
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "default-renderer-paints", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.silentSuccess, result.everything)
    }

    func testExtendedRangePNGKeepsDisplayP3In16Bits() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            @MainActor func verify() {
                for opaque in [false, true] {
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 1
                    format.opaque = opaque
                    format.preferredRange = .extended
                    let data = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 4), format: format).pngData { c in
                        let p3 = CGColorSpace(name: CGColorSpace.displayP3)!
                        c.cgContext.setFillColor(CGColor(colorSpace: p3, components: [1, 0, 0, 1])!)
                        c.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
                    }
                    let bytes = [UInt8](data)
                    precondition(bytes[24] == 16 && bytes[25] == (opaque ? 2 : 6), "depth \\(bytes[24]), type \\(bytes[25])")
                    let cg = UIImage(data: data)!.cgImage!
                    precondition(cg.bitsPerComponent == 16 && cg.colorSpace?.name == CGColorSpace.displayP3, "space")
                    precondition(cg.alphaInfo == (opaque ? .none : .last), "alpha \\(cg.alphaInfo.rawValue)")
                    let read = CGContext(data: nil, width: 8, height: 4, bitsPerComponent: 8, bytesPerRow: 0,
                                         space: CGColorSpace(name: CGColorSpace.displayP3)!,
                                         bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    read.draw(cg, in: CGRect(x: 0, y: 0, width: 8, height: 4))
                    let samples = read.data!.assumingMemoryBound(to: UInt8.self)
                    let red = (0..<4).map { samples[read.bytesPerRow + 4 + $0] }
                    let untouched = (0..<4).map { samples[read.bytesPerRow + 24 + $0] }
                    precondition(red == [255, 0, 0, 255], "red \\(red)")
                    precondition(untouched == [0, 0, 0, opaque ? 255 : 0], "untouched \\(untouched)")
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "extended-png", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.silentSuccess, result.everything)
    }

    // docs/spec/CoreGraphics/Shadows.md: what the area's probes do not reach.
    func testShadowsOfFarAndOffBitmapObjectsAndTheirTraps() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            func context() -> CGContext {
                CGContext(data: nil, width: 32, height: 32, bitsPerComponent: 8, bytesPerRow: 128,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func alpha(_ c: CGContext, _ x: Int, _ y: Int) -> UInt8 {
                c.data!.assumingMemoryBound(to: UInt8.self)[(31 - y) * 128 + x * 4 + 3]
            }
            @MainActor func verify() {
                let square = CGRect(x: 4, y: 4, width: 8, height: 8)
                let black = CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [0, 0, 0, 1])!
                let source = context()
                source.fill(square)
                let image = source.makeImage()!
                for offset in [CGFloat(1e300), -1e300, CGFloat.greatestFiniteMagnitude] {
                    let c = context()
                    c.setShadow(offset: CGSize(width: offset, height: offset), blur: 4, color: black)
                    c.fill(square)
                    c.draw(image, in: CGRect(x: 0, y: 0, width: 32, height: 32))
                    c.beginTransparencyLayer(auxiliaryInfo: nil)
                    c.fill(square)
                    c.endTransparencyLayer()
                    precondition(alpha(c, 6, 6) == 255 && alpha(c, 24, 24) == 0, "far \\(offset)")
                    c.fill(CGRect.infinite)
                    precondition(alpha(c, 24, 24) == 255, "infinite \\(offset)")
                }
                // Objects wholly off the bitmap cast into it, by every way of drawing.
                for way in 0..<5 {
                    let c = context()
                    c.setShadow(offset: CGSize(width: 40, height: 0), blur: 0, color: black)
                    let outside = CGRect(x: -36, y: 4, width: 8, height: 8)
                    switch way {
                    case 0: c.fill(outside)
                    case 1: c.addRect(outside); c.fillPath()
                    case 2: c.setLineWidth(8); c.stroke(outside)
                    case 3: c.draw(image, in: CGRect(x: -40, y: 0, width: 32, height: 32))
                    default: c.fill([outside, outside.offsetBy(dx: 0, dy: 16)])
                    }
                    precondition(alpha(c, 8, 8) == 255, "outside \\(way)")
                }
                // A blurred layer and a blurred image have the profile of a blurred fill.
                var rows: [[UInt8]] = []
                for way in 0..<3 {
                    let c = context()
                    c.setShadow(offset: CGSize(width: 16, height: 0), blur: 4, color: black)
                    if way == 0 { c.fill(square) }
                    if way == 1 { c.draw(image, in: CGRect(x: 0, y: 0, width: 32, height: 32)) }
                    if way == 2 {
                        c.beginTransparencyLayer(auxiliaryInfo: nil)
                        c.fill(square)
                        c.endTransparencyLayer()
                    }
                    rows.append((14..<32).map { alpha(c, $0, 8) })
                }
                precondition(rows[0] == rows[1] && rows[0] == rows[2], "rows \\(rows)")
                precondition(rows[0].first == 0 && rows[0].contains { $0 > 0 && $0 < 128 }, "blur \\(rows[0])")
                final class Shadowing: CALayer {
                    override func draw(in ctx: CGContext) { ctx.setShadow(offset: .zero, blur: 0) }
                }
                switch CommandLine.arguments[1] {
                case "renderer":
                    _ = UIGraphicsImageRenderer(size: square.size).image { c in
                        c.cgContext.setShadow(offset: .zero, blur: 0)
                    }
                case "image-context":
                    UIGraphicsBeginImageContextWithOptions(square.size, false, 2)
                    // Turning shadows off asks nothing of the base space.
                    UIGraphicsGetCurrentContext()!.setShadow(offset: .zero, blur: 0, color: nil)
                    print("off")
                    fflush(stdout)
                    UIGraphicsGetCurrentContext()!.setShadow(offset: CGSize(width: 0, height: 4), blur: 0)
                case "layer":
                    let layer = Shadowing()
                    layer.bounds = square
                    layer.display()
                default:
                    context().setShadow(offset: .zero, blur: 1000)
                    print("off")
                    fflush(stdout)
                    context().setShadow(offset: .zero, blur: 1001)
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "shadows", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        for mode in ["large-blur", "renderer", "image-context", "layer"] {
            let result = try execute([program.path, mode])
            XCTAssertTrue(result.signalled, result.everything)
            if mode == "large-blur" || mode == "image-context" {
                XCTAssertTrue(result.everything.contains("off"), result.everything)
            }
            XCTAssertTrue(result.everything.contains("nashi: unimplemented API reached: CGContext.setShadow(offset:blur:color:) (declared at "), result.everything)
        }
    }

    func testFeedbackThatDoesNotRestGivesUpTheTurnAndGoesOn() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            import SwiftUI
            import Foundation
            struct Count: PreferenceKey {
                static let defaultValue = 0
                static func reduce(value: inout Int, nextValue: () -> Int) { value += nextValue() }
            }
            @MainActor final class Journal { var writes = 0 }
            struct Endless: View {
                let journal: Journal
                @State private var value = 1
                var body: some View {
                    SwiftUI.Color.clear.preference(key: Count.self, value: value)
                        .onPreferenceChange(Count.self) { next in
                            journal.writes += 1
                            value = next + 1
                        }
                }
            }
            @MainActor func verify() {
                let journal = Journal()
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: Endless(journal: journal))
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                precondition(journal.writes == 1 << 16, "\\(journal.writes)")
                RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                precondition(journal.writes > 1 << 16 && journal.writes % (1 << 16) == 0, "\\(journal.writes)")
                print("yielded")
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "endless-feedback", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.status == 0 && !result.signalled, result.everything)
        XCTAssertTrue(result.everything.contains("yielded"), result.everything)
    }

    func testForcedRightToLeftIsKeptByTheHostingViewOnly() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            import SwiftUI
            @MainActor func verify() {
                let view = UIView(frame: .zero)
                precondition(view.semanticContentAttribute == .unspecified)
                view.semanticContentAttribute = .forceLeftToRight
                precondition(view.semanticContentAttribute == .forceLeftToRight)
                let host = UIHostingController(rootView: EmptyView())
                host.view.semanticContentAttribute = .forceRightToLeft
                precondition(host.view.semanticContentAttribute == .forceRightToLeft)
                print("kept")
                fflush(stdout)
                view.semanticContentAttribute = .forceRightToLeft
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "semantic-content", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let result = try execute([program.path])
        XCTAssertTrue(result.signalled, result.everything)
        XCTAssertTrue(result.everything.contains("kept"), result.everything)
        XCTAssertTrue(result.everything.contains("nashi: unimplemented API reached: UIView.semanticContentAttribute (declared at "), result.everything)
    }

    func testDrawHierarchyReportsUnsupportedContextAndBounds() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            @MainActor func verify() {
                let rect = CGRect(x: 0, y: 0, width: 16, height: 16)
                if CommandLine.arguments[1] == "no-context" {
                    let view = UIView(frame: rect)
                    _ = view.drawHierarchy(in: rect, afterScreenUpdates: true)
                } else {
                    let view = UIView(frame: .zero)
                    _ = UIGraphicsImageRenderer(size: rect.size).image { _ in
                        _ = view.drawHierarchy(in: rect, afterScreenUpdates: true)
                    }
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "draw-hierarchy-unsupported", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        for mode in ["no-context", "empty-bounds"] {
            let result = try execute([program.path, mode])
            XCTAssertTrue(result.signalled, result.everything)
            XCTAssertTrue(result.everything.contains("nashi: unimplemented API reached: UIView.drawHierarchy(in:afterScreenUpdates:) (declared at "), result.everything)
        }
    }

    // A sheet is at the elevated level in landscape too (docs/spec/UIKit/ElevatedLevel.md, U8).
    func testListBackgroundReachesEveryEdgeOfTheScreenInLandscape() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            import SwiftUI
            import Foundation
            @MainActor var rowFrame = CGRect.null
            struct Rows: View {
                var body: some View {
                    List {
                        GeometryReader { proxy in
                            rowFrame = proxy.frame(in: .global)
                            return SwiftUI.Color.clear
                        }.frame(height: 20)
                    }
                }
            }
            struct Root: View {
                let screen: String
                var body: some View {
                    switch screen {
                    case "list": Rows()
                    case "stack": NavigationStack { Rows().navigationTitle("Title") }
                    case "pushed":
                        NavigationStack(path: .constant([1])) {
                            Text("root").navigationDestination(for: Int.self) { _ in Rows().navigationTitle("Pushed") }
                        }
                    case "tab": TabView { NavigationStack { Rows() }.tabItem { Text("tab") } }
                    case "sheet": Text("under").sheet(isPresented: .constant(true)) { Rows() }
                    default: preconditionFailure("unknown screen")
                    }
                }
            }
            @MainActor func verify() {
                let screen = CommandLine.arguments[1], dark = CommandLine.arguments[2] == "dark"
                let side: UIInterfaceOrientationMask = CommandLine.arguments[3] == "left" ? .landscapeLeft : .landscapeRight
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.overrideUserInterfaceStyle = dark ? .dark : .light
                let host = UIHostingController(rootView: Root(screen: screen))
                window.rootViewController = host
                window.makeKeyAndVisible()
                // Whatever the list leaves bare shows red, in either style.
                host.view.backgroundColor = .red
                func settle() {
                    for _ in 0..<30 {
                        window.layoutIfNeeded()
                        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                    }
                }
                settle()
                window.windowScene!.requestGeometryUpdate(.iOS(interfaceOrientations: side))
                settle()
                precondition(window.windowScene!.effectiveGeometry.interfaceOrientation == (side == .landscapeLeft ? .landscapeLeft : .landscapeRight))
                let width = Int(window.bounds.width), height = Int(window.bounds.height)
                let safe = window.safeAreaInsets
                precondition(width > height && safe.left > 0 && safe.right > 0)
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: CGFloat(height))
                context.scaleBy(x: 1, y: -1)
                window.layer.render(in: context)
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                func pixel(_ x: Int, _ y: Int) -> [Int] {
                    (0..<3).map { Int(bytes[y * context.bytesPerRow + x * 4 + $0]) }
                }
                let elevated = dark && screen == "sheet"
                let ground = elevated ? [28, 28, 30] : dark ? [0, 0, 0] : [242, 242, 247]
                let row = elevated ? [44, 44, 46] : dark ? [28, 28, 30] : [255, 255, 255]
                for quarter in 1...3 {
                    for x in [0, width - 1] {
                        let found = pixel(x, height * quarter / 4)
                        precondition(found == ground, "column \\(x): \\(found)")
                    }
                    for y in [0, height - 1] {
                        let found = pixel(width * quarter / 4, y)
                        // The tab bar's shadow darkens the ground below its middle.
                        let shaded = screen == "tab" && quarter == 2 && y == height - 1
                            && found[0] == found[1] && found[2] >= found[1]
                            && (max(0, ground[0] - 20)...ground[0]).contains(found[0])
                        precondition(found == ground || shaded, "row \\(y): \\(found)")
                    }
                }
                // The row keeps the frame it has between the sides' insets, its margin and its padding.
                precondition(rowFrame.minX == safe.left + 32 && rowFrame.maxX == CGFloat(width) - safe.right - 32, "\\(rowFrame)")
                precondition(pixel(Int(rowFrame.minX) + 1, Int(rowFrame.midY)) == row
                    && pixel(Int(rowFrame.maxX) - 2, Int(rowFrame.midY)) == row, "row \\(pixel(Int(rowFrame.midX), Int(rowFrame.midY)))")
                precondition(pixel(Int(safe.left) + 2, Int(rowFrame.midY)) == ground)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "landscape-backgrounds", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for screen in ["list", "stack", "pushed", "tab", "sheet"] {
            for style in ["light", "dark"] {
                for side in ["left", "right"] {
                    let ended = try execute(["/usr/bin/env",
                                             "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                             "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                             program.path, screen, style, side])
                    XCTAssertTrue(ended.silentSuccess, "\(screen) \(style) \(side): \(ended.everything)")
                }
            }
        }
    }

    func testSheetDrawsDimmingAndCutTopCornersWhileItIsUp() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            import SwiftUI
            import Foundation
            struct Scheme: View {
                let read: (ColorScheme) -> Void
                @Environment(\\.colorScheme) private var scheme
                var body: some View {
                    read(scheme)
                    return SwiftUI.Color(UIColor.green)
                }
            }
            @MainActor func verify() {
                func wait(_ done: () -> Bool) {
                    for _ in 0..<200 where !done() { RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01)) }
                    precondition(done())
                }
                let window = UIWindow(frame: UIScreen.main.bounds)
                let presenter = UIViewController()
                presenter.view.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
                window.rootViewController = presenter
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let width = Int(window.bounds.width), height = Int(window.bounds.height)
                func pixel(_ x: Int, _ y: Int) -> [Int] {
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                            bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.translateBy(x: 0, y: CGFloat(height))
                    context.scaleBy(x: 1, y: -1)
                    window.layer.render(in: context)
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    return (0..<3).map { Int(bytes[y * context.bytesPerRow + x * 4 + $0]) }
                }
                let green = [0, 255, 0], light = [0, 204, 0], dark = [0, 133, 0], blue = [0, 0, 255]
                precondition(pixel(5, 5) == green)
                // A white sheet under a blue child: two drawings meet at the cut.
                let sheet = UIViewController()
                sheet.modalPresentationStyle = .pageSheet
                sheet.view.backgroundColor = .white
                let child = UIView(frame: UIScreen.main.bounds)
                child.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
                sheet.view.addSubview(child)
                var presented = false
                presenter.present(sheet, animated: false) { presented = true }
                wait { presented }
                window.layoutIfNeeded()
                let top = Int(sheet.view.convert(sheet.view.bounds, to: window).minY)
                precondition(top > 0)
                precondition(pixel(5, 5) == light && pixel(width / 2, top - 1) == light, "\\(pixel(5, 5))")
                for x in [0, width - 1] {
                    precondition(pixel(x, top) == light, "top corner \\(pixel(x, top))")
                    precondition(pixel(x, height - 1) == blue, "bottom corner \\(pixel(x, height - 1))")
                }
                precondition(pixel(width / 2, top) == blue && pixel(0, top + 60) == blue)
                // Along the second row the cut ends between 20 and 40 points from the side.
                precondition(pixel(19, top + 1) == light && pixel(40, top + 1) == blue)
                let edge = (19...40).map { pixel($0, top + 1) }
                precondition(edge.contains { $0 != light && $0 != blue }, "no partly covered pixel")
                precondition(edge.allSatisfy { $0[0] == 0 }, "the white below shows at the edge: \\(edge)")

                window.overrideUserInterfaceStyle = .dark
                window.layoutIfNeeded()
                precondition(pixel(5, 5) == dark && pixel(0, top) == dark, "\\(pixel(5, 5))")
                window.overrideUserInterfaceStyle = .unspecified
                precondition(pixel(5, 5) == light)
                var dismissed = false
                sheet.dismiss(animated: false) { dismissed = true }
                wait { dismissed }
                window.layoutIfNeeded()
                precondition(pixel(5, 5) == green && pixel(0, top) == green)

                // A dynamic background and SwiftUI's color scheme follow the override.
                let panel = UIView()
                panel.backgroundColor = .systemBackground
                presenter.view.addSubview(panel)
                precondition(panel.backgroundColor?.cgColor == UIColor.white.cgColor)
                var schemes: [ColorScheme] = []
                let host = UIHostingController(rootView: Scheme { schemes.append($0) })
                host.view.frame = window.bounds
                presenter.view.addSubview(host.view)
                window.layoutIfNeeded()
                precondition(schemes.last == .light)
                window.overrideUserInterfaceStyle = .dark
                window.layoutIfNeeded()
                precondition(panel.backgroundColor?.cgColor == UIColor.black.cgColor)
                precondition(schemes.last == .dark, "\\(schemes)")
                panel.removeFromSuperview()
                precondition(panel.backgroundColor?.cgColor == UIColor.white.cgColor)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "sheet-drawing", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testSessionConnectionWaitsForTheServerToOpenAndFailsAtOnceOtherwise() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import Foundation
            import Glibc
            \(sessionConnection)
            let descriptor = open(CommandLine.arguments[2], O_RDONLY | O_DIRECTORY)
            precondition(descriptor >= 0)
            switch CommandLine.arguments[1] {
            case "late":
                let listener = socket(AF_UNIX, Int32(SOCK_STREAM.rawValue), 0)
                precondition(listener >= 0)
                var address = sockaddr_un()
                address.sun_family = sa_family_t(AF_UNIX)
                withUnsafeMutableBytes(of: &address.sun_path) {
                    $0.copyBytes(from: "/proc/self/fd/\\(descriptor)/requests.sock".utf8)
                }
                // The server opens a step each time the client has found it not open yet.
                var found: [Int32] = []
                let client = connectSession(descriptor) { error in
                    found.append(error)
                    if found.count == 1 {
                        let bound = withUnsafePointer(to: &address) {
                            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
                                bind(listener, $0, socklen_t(MemoryLayout<sockaddr_un>.size))
                            }
                        }
                        precondition(bound == 0)
                    } else {
                        precondition(listen(listener, 1) == 0)
                    }
                }
                precondition(found == [ENOENT, ECONNREFUSED], "\\(found)")
                let accepted = accept(listener, nil, nil)
                var sent: UInt8 = 2, received: UInt8 = 0
                precondition(accepted >= 0 && send(client, &sent, 1, 0) == 1)
                precondition(recv(accepted, &received, 1, 0) == 1 && received == 2)
            case "never":
                _ = connectSession(descriptor, seconds: 1)
            case "loop":
                precondition(symlinkat("requests.sock", descriptor, "requests.sock") == 0)
                _ = connectSession(descriptor) { _ in
                    print("tried again")
                    exit(0)
                }
            default:
                preconditionFailure("unknown case")
            }
            """
        let (compiled, program) = try build.compile(source, name: "session-connection", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        // One directory for each case, which finds no socket in it.
        let directories = FileManager.default.temporaryDirectory.appendingPathComponent("nashi-connect-\(UUID().uuidString)")
        defer { try? FileManager.default.removeItem(at: directories) }
        func run(_ name: String) throws -> Ended {
            let directory = directories.appendingPathComponent(name)
            try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
            return try execute([program.path, name, directory.path])
        }
        let late = try run("late")
        XCTAssertTrue(late.silentSuccess, late.everything)
        let never = try run("never")
        XCTAssertTrue(never.signalled, never.everything)
        XCTAssertTrue(never.everything.contains("no request server: errno \(ENOENT)"), never.everything)
        // A link to itself is neither absent nor refusing.
        let loop = try run("loop")
        XCTAssertTrue(loop.signalled, loop.everything)
        XCTAssertTrue(loop.everything.contains("connect: errno \(ELOOP)"), loop.everything)
        XCTAssertFalse(loop.everything.contains("tried again"), loop.everything)
    }

    func testSessionScreenshotDrawsTheSystemStripsWithTheClocksTime() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import UIKit
            import ImageIO
            import Foundation
            import Glibc
            \(sessionConnection)
            func request(_ directory: String) -> [UInt8] {
                let descriptor = open(directory, O_RDONLY | O_DIRECTORY)
                precondition(descriptor >= 0)
                let client = connectSession(descriptor)
                var screenshot: UInt8 = 2
                precondition(send(client, &screenshot, 1, 0) == 1)
                var response: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 65536)
                while true {
                    let count = recv(client, &chunk, chunk.count, 0)
                    precondition(count >= 0)
                    if count == 0 { break }
                    response += chunk[0..<count]
                }
                close(client)
                close(descriptor)
                precondition(response.count > 9 && response[0] == 0, "no screenshot")
                return Array(response[9...])
            }
            func bitmap(_ width: Int, _ height: Int) -> CGContext {
                CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func pixel(_ context: CGContext, _ x: Int, _ y: Int) -> [Int] {
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                return (0..<3).map { Int(bytes[y * context.bytesPerRow + x * 4 + $0]) }
            }
            typealias Picture = [[Int]]
            let width = 1206, height = 2622
            func decode(_ png: [UInt8]) -> Picture {
                let source = CGImageSourceCreateWithData(Data(png) as CFData, nil)!
                let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
                precondition(image.width == width && image.height == height)
                let context = bitmap(width, height)
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                return (0..<height).map { y in (0..<width).map { x in
                    let c = pixel(context, x, y)
                    return c[0] << 16 | c[1] << 8 | c[2]
                } }
            }
            let white = 0xffffff, black = 0
            // In pixels: the time, the three marks, the pill and the home indicator.
            let time = (x: 130..<320, y: 60..<135)
            let marks = [(x: 864..<924, y: 66..<130), (x: 942..<1002, y: 66..<130), (x: 1026..<1086, y: 66..<130)]
            let pill = (x: 415..<791, y: 42..<152)
            let indicator = (x: 393..<813, y: 2583..<2598)
            func differences(_ a: Picture, _ b: Picture) -> [(Int, Int)] {
                var found: [(Int, Int)] = []
                for y in 0..<height where a[y] != b[y] {
                    for x in 0..<width where a[y][x] != b[y][x] { found.append((x, y)) }
                }
                return found
            }
            func checkStrips(_ picture: Picture, ground: Int, ink: Int) {
                for (x, y) in [(603, 96), (417, 96), (788, 96), (603, 43), (603, 150)] {
                    precondition(picture[y][x] == black, "pill at \\(x), \\(y): \\(picture[y][x])")
                }
                for (x, y) in [(412, 96), (793, 96), (603, 40), (603, 154), (420, 45), (603, 2579), (603, 2601), (388, 2590), (818, 2590)] {
                    precondition(picture[y][x] == ground, "ground at \\(x), \\(y): \\(picture[y][x])")
                }
                for x in [400, 603, 806] { precondition(picture[2590][x] == ink, "indicator at \\(x): \\(picture[2590][x])") }
                for box in [time] + marks {
                    let inked = box.y.reduce(0) { sum, y in sum + box.x.filter { picture[y][$0] == ink }.count }
                    precondition(inked > 100, "nothing drawn at \\(box): \\(inked)")
                }
                // Nothing else of the picture changes.
                let drawn = [time, pill, indicator] + marks
                for y in 0..<height {
                    for x in 0..<width where picture[y][x] != ground {
                        precondition(drawn.contains { $0.x.contains(x) && $0.y.contains(y) }, "drawn at \\(x), \\(y)")
                    }
                }
            }
            @MainActor func set(_ hour: Int, _ minute: Int, _ locale: String, _ expected: String) {
                StatusBarClock.now = { Date(timeIntervalSince1970: TimeInterval(hour * 3600 + minute * 60)) }
                StatusBarClock.timeZone = { TimeZone(secondsFromGMT: 0)! }
                StatusBarClock.locale = { Locale(identifier: locale) }
                precondition(StatusBarClock.text == expected, "\\(locale): \\(StatusBarClock.text)")
            }
            func onMain<T>(_ body: @MainActor () -> T) -> T {
                nonisolated(unsafe) var result: T?
                DispatchQueue.main.sync { MainActor.assumeIsolated { result = body() } }
                return result!
            }
            class Delegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let controller = UIViewController()
                    controller.view.backgroundColor = .white
                    window.rootViewController = controller
                    self.window = window
                    window.makeKeyAndVisible()
                    set(14, 5, "ko_KR", "2:05")
                    // The system faces lack these locales' digits or suffix.
                    set(13, 5, "ar_EG", "1:05")
                    set(13, 5, "bn_BD", "1:05")
                    set(13, 5, "th_TH", "13:05")
                    set(13, 5, "ja_JP", "13:05")
                    set(0, 5, "en_US", "12:05")
                    set(13, 5, "en_US", "1:05")
                    let directory = String(cString: getenv("NASHI_SESSION_DIRECTORY")!)
                    Thread.detachNewThread {
                        let first = decode(request(directory))
                        checkStrips(first, ground: white, ink: black)
                        precondition(differences(first, decode(request(directory))).isEmpty)
                        for (hour, minute, locale, text) in [(14, 37, "en_US", "2:37"), (13, 5, "de_DE", "13:05"), (13, 5, "fa_IR", "13:05")] {
                            onMain { set(hour, minute, locale, text) }
                            let other = decode(request(directory))
                            checkStrips(other, ground: white, ink: black)
                            let changed = differences(first, other)
                            precondition(!changed.isEmpty, "the time did not change for \\(text)")
                            precondition(changed.allSatisfy { time.x.contains($0.0) && time.y.contains($0.1) })
                        }
                        onMain {
                            window.overrideUserInterfaceStyle = .dark
                            controller.view.backgroundColor = .black
                        }
                        let dark = decode(request(directory))
                        // The pill is black on this ground too.
                        for x in [400, 603, 806] { precondition(dark[2590][x] == white, "indicator \\(dark[2590][x])") }
                        for box in [time] + marks {
                            precondition(box.y.contains { y in box.x.contains { dark[y][$0] == white } }, "no light \\(box)")
                        }
                        // The clock and the marks each stand out on what lies under them, in both appearances.
                        func color(_ rgb: Int) -> UIColor {
                            UIColor(red: CGFloat(rgb >> 16) / 255, green: CGFloat(rgb >> 8 & 255) / 255,
                                    blue: CGFloat(rgb & 255) / 255, alpha: 1)
                        }
                        @discardableResult
                        func checkInks(_ clockInk: Int, _ marksInk: Int, _ name: String) -> Picture {
                            let picture = decode(request(directory))
                            for (box, ink) in [(time, clockInk)] + marks.map({ ($0, marksInk) }) {
                                let other = ink == white ? black : white
                                let inked = box.y.reduce(0) { sum, y in sum + box.x.filter { picture[y][$0] == ink }.count }
                                let wrong = box.y.reduce(0) { sum, y in sum + box.x.filter { picture[y][$0] == other }.count }
                                precondition(inked > 100 && wrong == 0, "\\(name) \\(box): \\(inked), \\(wrong)")
                            }
                            return picture
                        }
                        let indigo = 0x5856d6, paleYellow = 0xfffacc
                        // Left and right halves, and the ink of the clock and of the marks, in the order
                        // drawn: 0x70 and 0x80 keep the ink that the tops before them brought.
                        let tops = [(indigo, indigo, white, white), (paleYellow, paleYellow, black, black),
                                    (0x707070, 0x707070, black, black), (0x606060, 0x606060, white, white),
                                    (0x808080, 0x808080, white, white), (0xb0b0b0, 0xb0b0b0, white, white),
                                    (0xf0f0f0, 0xf0f0f0, black, black), (0x808080, 0x808080, black, black),
                                    (indigo, paleYellow, white, black), (0x808080, 0x808080, white, black),
                                    (paleYellow, indigo, black, white), (0x808080, 0x808080, black, white)]
                        let right = onMain { () -> UIView in
                            let view = UIView(frame: CGRect(x: 201, y: 0, width: 201, height: 874))
                            controller.view.addSubview(view)
                            return view
                        }
                        for style in [UIUserInterfaceStyle.light, .dark] {
                            for (index, (leftGround, rightGround, clockInk, marksInk)) in tops.enumerated() {
                                onMain {
                                    window.overrideUserInterfaceStyle = style
                                    controller.view.backgroundColor = color(leftGround)
                                    right.backgroundColor = color(rightGround)
                                }
                                let picture = checkInks(clockInk, marksInk, "\\(style.rawValue) top \\(index)")
                                // The home indicator goes by the window's style.
                                precondition(picture[2590][603] == (style == .dark ? white : black))
                            }
                        }
                        // Only what lies under the time and the marks counts: a dark strip under the time
                        // alone, and a dark content below the status bar.
                        let strip = onMain { () -> UIView in
                            right.removeFromSuperview()
                            controller.view.backgroundColor = color(0xf0f0f0)
                            let strip = UIView(frame: CGRect(x: 0, y: 0, width: 130, height: 54))
                            strip.backgroundColor = color(0x101010)
                            controller.view.addSubview(strip)
                            return strip
                        }
                        checkInks(white, black, "strip")
                        onMain { strip.frame = CGRect(x: 0, y: 62, width: 402, height: 812) }
                        checkInks(black, black, "below the bar")
                        // Under a navigation bar the appearance decides, whatever the content is.
                        for (style, ground, ink) in [(UIUserInterfaceStyle.light, 0x404040, black), (.dark, 0xc0c0c0, white)] {
                            onMain {
                                let content = UIViewController()
                                content.view.backgroundColor = color(ground)
                                window.overrideUserInterfaceStyle = style
                                window.rootViewController = UINavigationController(rootViewController: content)
                            }
                            checkInks(ink, ink, "navigation \\(style.rawValue)")
                        }
                        // A smaller key window pictures only itself. The ink stays where the picture holds
                        // nothing under the time or the marks: the lower half holds neither, the left half
                        // only the time.
                        onMain {
                            window.rootViewController = controller
                            strip.removeFromSuperview()
                            window.overrideUserInterfaceStyle = .light
                            controller.view.backgroundColor = color(0xf0f0f0)
                        }
                        checkInks(black, black, "before the smaller windows")
                        for frame in [CGRect(x: 0, y: 437, width: 402, height: 437), CGRect(x: 0, y: 0, width: 200, height: 874)] {
                            onMain {
                                window.frame = frame
                                controller.view.backgroundColor = color(0x101010)
                            }
                            let png = request(directory)
                            let image = CGImageSourceCreateImageAtIndex(CGImageSourceCreateWithData(Data(png) as CFData, nil)!, 0, nil)!
                            precondition(image.width == Int(frame.width) * 3 && image.height == Int(frame.height) * 3,
                                         "\\(frame): \\(image.width) by \\(image.height)")
                        }
                        onMain {
                            window.frame = CGRect(x: 0, y: 0, width: 402, height: 874)
                            controller.view.backgroundColor = color(0x808080)
                        }
                        checkInks(white, black, "after the smaller windows")
                        onMain { controller.view.backgroundColor = .black }
                        // Drawing the window is not a picture of the screen.
                        onMain {
                            let size = window.bounds.size
                            let drawn = bitmap(Int(size.width), Int(size.height))
                            drawn.translateBy(x: 0, y: size.height)
                            drawn.scaleBy(x: 1, y: -1)
                            UIGraphicsPushContext(drawn)
                            precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
                            UIGraphicsPopContext()
                            for y in 0..<Int(size.height) {
                                for x in 0..<Int(size.width) { precondition(pixel(drawn, x, y) == [0, 0, 0]) }
                            }
                        }
                        try! FileManager.default.removeItem(atPath: directory)
                        exit(0)
                    }
                    return true
                }
            }
            var template = Array("/tmp/nashi-chrome-XXXXXX".utf8CString)
            precondition(template.withUnsafeMutableBufferPointer { mkdtemp($0.baseAddress!) != nil })
            setenv("NASHI_SESSION_DIRECTORY", String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self), 1)
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
            """
        let (compiled, program) = try build.compile(source, name: "system-chrome", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        // The status bar's time is drawn in the system font, which nashi build stages beside an app.
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testSessionScreenshotShowsTheKeyboardOverTheContentWhileItIsUp() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import UIKit
            import ImageIO
            import Foundation
            import Glibc
            \(sessionConnection)
            func request(_ directory: String) -> [UInt8] {
                let descriptor = open(directory, O_RDONLY | O_DIRECTORY)
                precondition(descriptor >= 0)
                let client = connectSession(descriptor)
                var screenshot: UInt8 = 2
                precondition(send(client, &screenshot, 1, 0) == 1)
                var response: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 65536)
                while true {
                    let count = recv(client, &chunk, chunk.count, 0)
                    precondition(count >= 0)
                    if count == 0 { break }
                    response += chunk[0..<count]
                }
                close(client)
                close(descriptor)
                precondition(response.count > 9 && response[0] == 0, "no screenshot")
                return Array(response[9...])
            }
            func bitmap(_ width: Int, _ height: Int) -> CGContext {
                CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func pixel(_ context: CGContext, _ x: Int, _ y: Int) -> [Int] {
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                return (0..<3).map { Int(bytes[y * context.bytesPerRow + x * 4 + $0]) }
            }
            typealias Picture = [[Int]]
            let width = 1206, height = 2622
            func decode(_ png: [UInt8]) -> Picture {
                let source = CGImageSourceCreateWithData(Data(png) as CFData, nil)!
                let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
                precondition(image.width == width && image.height == height)
                let context = bitmap(width, height)
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                return (0..<height).map { y in (0..<width).map { x in
                    let c = pixel(context, x, y)
                    return c[0] << 16 | c[1] << 8 | c[2]
                } }
            }
            func onMain<T>(_ body: @MainActor () -> T) -> T {
                nonisolated(unsafe) var result: T?
                DispatchQueue.main.sync { MainActor.assumeIsolated { result = body() } }
                return result!
            }
            // Takes text and draws nothing.
            final class Input: UIView, UIKeyInput {
                var typed = ""
                override var canBecomeFirstResponder: Bool { true }
                var hasText: Bool { !typed.isEmpty }
                func insertText(_ text: String) { typed += text }
                func deleteBackward() { _ = typed.popLast() }
            }
            // The keyboard's frame on this screen begins 335 points above the bottom.
            let top = (874 - 335) * 3
            let red = 0xff0000
            func count(_ picture: Picture, _ color: Int, _ x: Range<Int>, _ y: Range<Int>) -> Int {
                y.reduce(0) { sum, row in sum + x.filter { picture[row][$0] == color }.count }
            }
            // In points from the keyboard's top: the three rows of letters, shift, delete and return.
            func box(_ x: Double, _ y: Double, _ width: Double, _ height: Double) -> (Range<Int>, Range<Int>) {
                (Int(x * 3)..<Int((x + width) * 3), top + Int(y * 3)..<top + Int((y + height) * 3))
            }
            let q = box(3, 10, 34, 43), a = box(23, 64, 34, 43), z = box(63.5, 118, 34, 43)
            let shift = box(4, 118, 43, 43), delete = box(355, 118, 43, 43), back = box(314, 172, 85, 43)
            func checkKeyboard(_ picture: Picture, ground: Int, letter: Int, other: Int, ink: Int) {
                // The ground begins exactly at the frame's edge and reaches the screen's corners.
                for (x, y) in [(0, top), (1205, top), (603, top + 29), (0, 2621), (1205, 2621), (603, 2400)] {
                    precondition(picture[y][x] == ground, "ground at \\(x), \\(y): \\(picture[y][x])")
                }
                for (keys, fill) in [([q, a, z], letter), ([shift, delete, back], other)] {
                    for key in keys {
                        precondition(count(picture, fill, key.0, key.1) > 5000, "no key at \\(key)")
                        precondition(count(picture, ink, key.0, key.1) > 50, "no letter or mark at \\(key)")
                    }
                }
                precondition(count(picture, red, 0..<1206, top..<2622) == 0, "content shows through")
            }
            class Delegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    StatusBarClock.now = { Date(timeIntervalSince1970: 0) }
                    StatusBarClock.timeZone = { TimeZone(secondsFromGMT: 0)! }
                    StatusBarClock.locale = { Locale(identifier: "en_US") }
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let controller = UIViewController()
                    controller.view.backgroundColor = .white
                    // Red from above the keyboard's frame to the bottom of the screen.
                    let content = UIView(frame: CGRect(x: 0, y: 500, width: 402, height: 374))
                    content.backgroundColor = UIColor(red: 1, green: 0, blue: 0, alpha: 1)
                    controller.view.addSubview(content)
                    let input = Input(frame: CGRect(x: 20, y: 200, width: 200, height: 40))
                    controller.view.addSubview(input)
                    window.rootViewController = controller
                    self.window = window
                    window.makeKeyAndVisible()
                    let directory = String(cString: getenv("NASHI_SESSION_DIRECTORY")!)
                    Thread.detachNewThread {
                        let before = decode(request(directory))
                        precondition(count(before, red, 0..<1206, top..<2400) == 1206 * (2400 - top))
                        let views = onMain { () -> Int in
                            let views = window.subviews.count + controller.view.subviews.count
                            precondition(input.becomeFirstResponder())
                            return views
                        }
                        let up = decode(request(directory))
                        precondition(up[..<top].elementsEqual(before[..<top]), "the content above changed")
                        checkKeyboard(up, ground: 0xd1d4d9, letter: 0xffffff, other: 0xabb1ba, ink: 0)
                        onMain {
                            precondition(window.subviews.count + controller.view.subviews.count == views)
                            // What the keyboard covers is still hit and typed into as before.
                            precondition(window.hitTest(CGPoint(x: 200, y: 700), with: nil) === content)
                            input.insertText("a")
                            precondition(input.typed == "a")
                            window.overrideUserInterfaceStyle = .dark
                        }
                        let dark = decode(request(directory))
                        checkKeyboard(dark, ground: 0x2b2b2b, letter: 0x6b6b6b, other: 0x464646, ink: 0xffffff)
                        onMain {
                            window.overrideUserInterfaceStyle = .light
                            precondition(input.resignFirstResponder())
                        }
                        precondition(decode(request(directory)).elementsEqual(before), "the keyboard stayed")
                        try! FileManager.default.removeItem(atPath: directory)
                        exit(0)
                    }
                    return true
                }
            }
            var template = Array("/tmp/nashi-keyboard-XXXXXX".utf8CString)
            precondition(template.withUnsafeMutableBufferPointer { mkdtemp($0.baseAddress!) != nil })
            setenv("NASHI_SESSION_DIRECTORY", String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self), 1)
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
            """
        let (compiled, program) = try build.compile(source, name: "keyboard-look", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testSessionScreenshotCutsTheSheetsBottomCorners() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = """
            import UIKit
            import ImageIO
            import Foundation
            import Glibc
            \(sessionConnection)
            // The session's picture, asked for over the socket `nashi screenshot` uses.
            func request(_ directory: String) -> [UInt8] {
                let descriptor = open(directory, O_RDONLY | O_DIRECTORY)
                precondition(descriptor >= 0)
                let client = connectSession(descriptor)
                var screenshot: UInt8 = 2
                precondition(send(client, &screenshot, 1, 0) == 1)
                var response: [UInt8] = []
                var chunk = [UInt8](repeating: 0, count: 65536)
                while true {
                    let count = recv(client, &chunk, chunk.count, 0)
                    precondition(count >= 0)
                    if count == 0 { break }
                    response += chunk[0..<count]
                }
                close(client)
                close(descriptor)
                precondition(response.count > 9 && response[0] == 0, "no screenshot")
                return Array(response[9...])
            }
            func bitmap(_ width: Int, _ height: Int) -> CGContext {
                CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                          space: CGColorSpaceCreateDeviceRGB(),
                          bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func pixel(_ context: CGContext, _ x: Int, _ y: Int) -> [Int] {
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                return (0..<3).map { Int(bytes[y * context.bytesPerRow + x * 4 + $0]) }
            }
            @MainActor func verify(_ png: [UInt8], _ window: UIWindow) {
                let source = CGImageSourceCreateWithData(Data(png) as CFData, nil)!
                let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
                let width = image.width, height = image.height
                precondition(width == 1206 && height == 2622)
                let picture = bitmap(width, height)
                picture.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                // The ground is the green presenter under the sheet's dimming; the sheet is blue.
                let ground = [0, 204, 0], blue = [0, 0, 255]
                precondition(pixel(picture, 3, 3) == ground, "\\(pixel(picture, 3, 3))")
                for (edge, step) in [(0, 1), (width - 1, -1)] {
                    for inset in [0, 40] {
                        let found = pixel(picture, edge + step * inset, height - 1 - inset)
                        precondition(found == ground, "bottom corner at \\(inset): \\(found)")
                    }
                    precondition(pixel(picture, edge + step * 70, height - 71) == blue)
                    precondition(pixel(picture, edge, height - 300) == blue)
                }
                precondition(pixel(picture, width / 2, height - 1) == blue)

                // Drawing the window is not a picture of the screen: its bottom corners stay square.
                let size = window.bounds.size
                let drawn = bitmap(Int(size.width), Int(size.height))
                drawn.translateBy(x: 0, y: size.height)
                drawn.scaleBy(x: 1, y: -1)
                UIGraphicsPushContext(drawn)
                precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
                UIGraphicsPopContext()
                for x in [0, Int(size.width) - 1] {
                    precondition(pixel(drawn, x, Int(size.height) - 1) == blue, "drawn \\(pixel(drawn, x, Int(size.height) - 1))")
                }
            }
            class Delegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let presenter = UIViewController()
                    presenter.view.backgroundColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
                    window.rootViewController = presenter
                    self.window = window
                    window.makeKeyAndVisible()
                    let sheet = UIViewController()
                    sheet.modalPresentationStyle = .pageSheet
                    sheet.view.backgroundColor = UIColor(red: 0, green: 0, blue: 1, alpha: 1)
                    presenter.present(sheet, animated: false) {
                        let directory = String(cString: getenv("NASHI_SESSION_DIRECTORY")!)
                        Thread.detachNewThread {
                            let png = request(directory)
                            DispatchQueue.main.async {
                                MainActor.assumeIsolated { verify(png, window) }
                                try! FileManager.default.removeItem(atPath: directory)
                                exit(0)
                            }
                        }
                    }
                    return true
                }
            }
            var template = Array("/tmp/nashi-sheet-XXXXXX".utf8CString)
            precondition(template.withUnsafeMutableBufferPointer { mkdtemp($0.baseAddress!) != nil })
            setenv("NASHI_SESSION_DIRECTORY", String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self), 1)
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
            """
        let (compiled, program) = try build.compile(source, name: "sheet-screenshot", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        // The status bar's time is drawn in the system font, which nashi build stages beside an app.
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testHostedAnimationsFollowAHeldClock() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            import Observation
            @_silgen_name("_NashiHoldAnimationClock") @MainActor func holdClock(_ held: Bool)
            @_silgen_name("_NashiAdvanceAnimationClock") @MainActor func advanceClock(_ seconds: TimeInterval)
            @Observable final class Model { var flag = false }
            @MainActor final class Driver {
                var fade = {}, collapse = {}, vanish = {}, write = {}, model = {}
                var count = 0
            }
            func ink(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
                Color(UIColor(red: red, green: green, blue: blue, alpha: 1))
            }
            struct Root: View {
                let driver: Driver
                let observed: Model
                @State private var faded = false
                @State private var collapsed = false
                @State private var vanished = false
                @State private var moved = false
                @State private var marked = false
                @State private var count = 0
                var body: some View {
                    driver.fade = { withAnimation(.linear(duration: 1)) { faded = true } }
                    driver.collapse = { withAnimation(.linear(duration: 1)) { collapsed = true } }
                    driver.vanish = { withAnimation(.bouncy) { vanished = true } }
                    driver.write = { withAnimation(.linear(duration: 1)) { moved = true }; count += 1 }
                    driver.model = { withAnimation(.linear(duration: 1)) { marked = true }; observed.flag = true }
                    driver.count = count
                    return VStack(spacing: 0) {
                        ink(1, 0, 0).frame(width: 40, height: 40).opacity(faded ? 0.2 : 1)
                        ink(0, 1, 0).frame(width: 40, height: collapsed ? 0 : 200)
                        ink(0, 0, 1).frame(width: 40, height: 40).scaleEffect(vanished ? 0 : 1)
                        ink(1, 1, 0).frame(width: vanished ? 0 : 100, height: 10)
                        ink(0, 1, 1).frame(width: 40, height: 10).opacity(moved ? 0.2 : 1)
                        ink(1, 0, 1).frame(width: 40, height: 10).opacity(marked ? 0.2 : 1)
                        ink(0.5, 0.5, 0.5).frame(width: 40, height: 10).opacity(observed.flag ? 0.2 : 1)
                    }
                    .onChange(of: moved) { count = 10 }
                }
            }
            @MainActor func verify() {
                holdClock(true)
                let driver = Driver()
                let host = UIHostingController(rootView: Root(driver: driver, observed: Model()))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                func layer(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> CALayer {
                    let wanted = UIColor(red: red, green: green, blue: blue, alpha: 1).cgColor.components!
                    return host.view.layer.sublayers!.first {
                        guard let found = $0.backgroundColor?.components, found.count == wanted.count else { return false }
                        return zip(found, wanted).allSatisfy { abs($0 - $1) < 0.01 }
                    }!
                }
                func near(_ value: CGFloat, _ expected: CGFloat) -> Bool { abs(value - expected) < 0.001 }
                func opacity(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> CGFloat { CGFloat(layer(red, green, blue).opacity) }
                func step(_ change: () -> Void) { change(); window.layoutIfNeeded() }

                step(driver.fade)
                precondition(near(opacity(1, 0, 0), 1), "start \\(opacity(1, 0, 0))")
                advanceClock(0.25)
                precondition(near(opacity(1, 0, 0), 0.8), "quarter \\(opacity(1, 0, 0))")
                advanceClock(0.25)
                precondition(near(opacity(1, 0, 0), 0.6), "half \\(opacity(1, 0, 0))")
                advanceClock(1)
                precondition(near(opacity(1, 0, 0), 0.2), "end \\(opacity(1, 0, 0))")

                step(driver.collapse)
                precondition(near(layer(0, 1, 0).frame.height, 200), "collapse start \\(layer(0, 1, 0).frame)")
                advanceClock(0.5)
                precondition(near(layer(0, 1, 0).frame.height, 100), "collapse half \\(layer(0, 1, 0).frame)")
                advanceClock(1)
                precondition(near(layer(0, 1, 0).frame.height, 0), "collapse end \\(layer(0, 1, 0).frame)")

                step(driver.vanish)
                var overshot = false
                for _ in 0..<120 {
                    advanceClock(1.0 / 60)
                    let scaled = layer(0, 0, 1)
                    precondition(scaled.bounds.size.width >= 0 && scaled.bounds.size.height >= 0)
                    if !CATransform3DIsIdentity(scaled.transform) { overshot = true }
                    precondition(layer(1, 1, 0).bounds.size.width >= 0)
                }
                precondition(overshot, "the spring did not mirror on its way to 0")
                precondition(near(layer(0, 0, 1).frame.width, 0) && near(layer(1, 1, 0).frame.width, 0))

                step(driver.write)
                precondition(driver.count == 10, "the action of the earlier change wrote last: \\(driver.count)")
                precondition(near(opacity(0, 1, 1), 1), "written in the closure \\(opacity(0, 1, 1))")

                step(driver.model)
                precondition(near(opacity(1, 0, 1), 1), "in the closure \\(opacity(1, 0, 1))")
                precondition(near(opacity(0.5, 0.5, 0.5), 0.2), "after the closure \\(opacity(0.5, 0.5, 0.5))")
                advanceClock(2)
                precondition(near(opacity(1, 0, 1), 0.2))
                holdClock(false)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-animation-clock", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertEqual(ended.status, 0, ended.everything)
    }

    func testHostedSpringTheStepCannotFollowEndsOrTraps() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @_silgen_name("_NashiHoldAnimationClock") @MainActor func holdClock(_ held: Bool)
            @_silgen_name("_NashiAdvanceAnimationClock") @MainActor func advanceClock(_ seconds: TimeInterval)
            @MainActor final class Driver { var fade = {} }
            struct Root: View {
                let driver: Driver
                let bounce: Double
                @State private var faded = false
                var body: some View {
                    driver.fade = { withAnimation(.spring(duration: 0.2, bounce: bounce)) { faded = true } }
                    return Color(UIColor.red).frame(width: 40, height: 40).opacity(faded ? 0.2 : 1)
                }
            }
            @MainActor func verify() {
                holdClock(true)
                let driver = Driver()
                let host = UIHostingController(rootView: Root(driver: driver, bounce: Double(CommandLine.arguments[1])!))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                driver.fade()
                window.layoutIfNeeded()
                func opacity() -> Float { host.view.layer.sublayers!.map(\\.opacity).min()! }
                for _ in 0..<600 {
                    advanceClock(1.0 / 60)
                    precondition(opacity() >= 0.199 && opacity() <= 1.001, "out of the change: \\(opacity())")
                }
                precondition(abs(opacity() - 0.2) < 0.001, "not ended: \\(opacity())")
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-animation-spring-limit", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        // At a duration of 0.2 s the step follows a bounce down to about -0.895.
        let followed = try execute([program.path, "-0.89"])
        XCTAssertEqual(followed.status, 0, followed.everything)
        let refused = try execute([program.path, "-0.9"])
        XCTAssertNotEqual(refused.status, 0, refused.everything)
        XCTAssertTrue(refused.everything.contains("Animation.spring with a response this short for its damping"), refused.everything)
    }

    func testHostedQueryDrawsItsChangesWithItsAnimation() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftData
            import SwiftUI
            import UIKit
            import Foundation
            @_silgen_name("_NashiHoldAnimationClock") @MainActor func holdClock(_ held: Bool)
            @_silgen_name("_NashiAdvanceAnimationClock") @MainActor func advanceClock(_ seconds: TimeInterval)
            @Model final class Item {
                var name: String
                init(_ name: String) { self.name = name }
            }
            @ModelActor actor Writer {
                func insert() throws {
                    modelContext.insert(Item("a"))
                    try modelContext.save()
                }
            }
            func square(_ faded: Bool) -> some View { Color(UIColor.red).frame(width: 40, height: 40).opacity(faded ? 0.2 : 1) }
            struct Plain: View {
                @Query var items: [Item]
                var body: some View { square(!items.isEmpty) }
            }
            struct AnimatedFirst: View {
                @Query(animation: .linear(duration: 1)) var animated: [Item]
                @Query var plain: [Item]
                var body: some View { square(!animated.isEmpty && !plain.isEmpty) }
            }
            struct PlainFirst: View {
                @Query var plain: [Item]
                @Query(animation: .linear(duration: 1)) var animated: [Item]
                var body: some View { square(!plain.isEmpty && !animated.isEmpty) }
            }
            struct Transacted: View {
                @Query(sort: \\Item.name, transaction: Transaction(animation: .linear(duration: 1))) var items: [Item]
                var body: some View { square(!items.isEmpty) }
            }
            @MainActor func verify() async {
                holdClock(true)
                let container = try! ModelContainer(for: Item.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
                let root: AnyView
                switch CommandLine.arguments[1] {
                case "plain": root = AnyView(Plain())
                case "animated-first": root = AnyView(AnimatedFirst())
                case "plain-first": root = AnyView(PlainFirst())
                default: root = AnyView(Transacted())
                }
                let host = UIHostingController(rootView: root.modelContainer(container))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                if CommandLine.arguments[2] == "actor" {
                    try! await Writer(modelContainer: container).insert()
                } else {
                    container.mainContext.insert(Item("a"))
                }
                window.layoutIfNeeded()
                func opacity() -> Float { host.view.layer.sublayers!.map(\\.opacity).min()! }
                advanceClock(0.5)
                print(opacity() > 0.4 && opacity() < 0.8 ? "on-the-way" : opacity() < 0.21 ? "arrived" : "other \\(opacity())")
                advanceClock(1)
                precondition(abs(opacity() - 0.2) < 0.001, "not ended: \\(opacity())")
            }
            Task { @MainActor in
                await verify()
                exit(0)
            }
            RunLoop.main.run()
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-query-animation", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        for (view, expected) in [("plain", "arrived"), ("animated-first", "on-the-way"), ("plain-first", "on-the-way"),
                                 ("transaction", "on-the-way")] {
            for writer in ["main", "actor"] {
                let ran = try execute([program.path, view, writer])
                XCTAssertEqual(ran.status, 0, "\(view) \(writer): \(ran.everything)")
                XCTAssertEqual(ran.output, expected + "\n", "\(view) \(writer): \(ran.everything)")
            }
        }
    }

    func testHostedSwitchWrittenInOnAppearShowsNoChange() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            final class Model: @unchecked Sendable {
                var on = false
            }
            struct Written: View {
                let model: Model
                @State private var on = false
                var body: some View {
                    Toggle(isOn: Binding(get: { model.on = on; return on }, set: { on = $0 })) { Text("Toggle") }
                        .onAppear { on = true }.frame(width: 240)
                }
            }
            @MainActor func verify() {
                let model = Model()
                let host = UIHostingController(rootView: Written(model: model))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                func settle() {
                    for _ in 0..<3 {
                        window.layoutIfNeeded()
                        RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
                    }
                }
                func all(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap { all($0) } }
                func shown() -> (fillHidden: Bool, trackColored: Bool) {
                    let control = all(host.view).compactMap { $0 as? UISwitch }.first!
                    precondition(control.isOn == model.on)
                    let fill = all(control).compactMap { $0 as? UIImageView }.first { $0.bounds.height == 31 }!
                    return (fill.isHidden, fill.superview!.backgroundColor != nil)
                }
                func tap() {
                    let control = all(host.view).compactMap { $0 as? UISwitch }.first!
                    UIApplication.shared.injectTap(at: control.convert(CGPoint(x: control.bounds.midX, y: control.bounds.midY), to: window), in: window)
                    settle()
                }
                settle()
                precondition(model.on)
                precondition(shown() == (true, true))
                tap()
                precondition(!model.on)
                precondition(shown() == (false, false))
                tap()
                precondition(model.on)
                precondition(shown() == (false, false))
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-switch-written-on-appear", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertEqual(ended.status, 0, ended.everything)
    }

    // Pixels of a bar's own views: the text of a lone button in the middle of its shape, the
    // search field's fill, its placeholder's color and its magnifier, the icon set's thin one in the image view's tint.
    func testNavigationBarButtonAndSearchFieldContentPixels() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import Foundation

            let fill = [251, 251, 255]
            func near(_ a: [Int], _ b: [Int]) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= 1 } }

            @MainActor func verify(_ title: String, _ change: () -> Void) {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                // The window's drawing at three pixels per point; reads in points.
                func canvas() -> (bytes: Data, read: (Double, Double) -> [Int]) {
                    let format = UIGraphicsImageRendererFormat()
                    format.scale = 3
                    format.preferredRange = .standard
                    let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
                        precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
                    }.cgImage!
                    let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                            bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                    let drawing = Data(bytes: context.data!, count: context.bytesPerRow * context.height)
                    return (drawing, { x, y in
                        let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                        let offset = Int(y * 3) * context.bytesPerRow + Int(x * 3) * 4
                        return (0..<3).map { Int(bytes[offset + $0]) }
                    })
                }
                func views(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap(views) }
                let step = 1.0 / 3
                func darkest(of view: UIView, _ read: (Double, Double) -> [Int]) -> [Int] {
                    let frame = view.convert(view.bounds, to: window)
                    var found = [255, 255, 255]
                    for y in stride(from: frame.minY + step / 2, to: frame.maxY, by: step) {
                        for x in stride(from: frame.minX + step / 2, to: frame.maxX, by: step) {
                            let value = read(x, y)
                            if value.reduce(0, +) < found.reduce(0, +) { found = value }
                        }
                    }
                    return found
                }
                // Darker than the field's fill by far: a glyph or an icon has been drawn there.
                func marked(_ view: UIView, _ read: (Double, Double) -> [Int]) -> Bool { darkest(of: view, read).reduce(0, +) < 600 }
                func parts() -> (bar: UINavigationBar, field: UISearchTextField, prompt: UILabel, icon: UIImageView)? {
                    guard let bar = views(window).compactMap({ $0 as? UINavigationBar }).first(where: { !$0.isHidden }),
                          let field = views(window).compactMap({ $0 as? UISearchTextField }).first,
                          let prompt = views(field).compactMap({ $0 as? UILabel }).first(where: { $0.text == "Hunt" }),
                          let icon = views(field).compactMap({ $0 as? UIImageView }).first(where: { $0.image != nil && abs($0.frame.minX - 13) < 0.01 })
                    else { return nil }
                    return (bar, field, prompt, icon)
                }
                func across(_ bar: UINavigationBar, _ pixel: (Double, Double) -> [Int])
                    -> (background: [Int], painted: [Double], inked: [Double]) {
                    let line = bar.convert(bar.bounds, to: window).minY + 22
                    let background = pixel(2, line)
                    let columns = stride(from: window.bounds.width / 3, to: window.bounds.width, by: step).map { Double($0) }
                    // The shape and what is in it: lighter than the ground, or darker than a bar shape's shadow makes it.
                    let painted = columns.filter { column in
                        zip(pixel(column + step / 2, line), background).contains { $0 - $1 > 1 || $1 - $0 > 10 }
                    }
                    let inked = columns.filter { pixel($0 + step / 2, line - 4).max()! < 100
                        || pixel($0 + step / 2, line).max()! < 100 || pixel($0 + step / 2, line + 4).max()! < 100 }
                    return (background, painted, inked)
                }
                // Turns the loop until `ready` holds for a drawing that the next turn repeats, or a minute has
                // passed; the assertions on the returned drawing then say what is missing.
                func drawn(_ ready: ((Double, Double) -> [Int]) -> Bool) -> (Double, Double) -> [Int] {
                    let limit = Date().addingTimeInterval(60)
                    var last = Data()
                    while true {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                        window.layoutIfNeeded()
                        let (bytes, read) = canvas()
                        if (bytes == last && ready(read)) || Date() > limit { return read }
                        last = bytes
                    }
                }
                let pixel = drawn { pixel in
                    guard let (bar, _, prompt, icon) = parts() else { return false }
                    let shape = across(bar, pixel)
                    return !shape.painted.isEmpty && !shape.inked.isEmpty && marked(prompt, pixel) && marked(icon, pixel)
                }
                let bar = views(window).compactMap { $0 as? UINavigationBar }.first { !$0.isHidden }!
                let (background, painted, inked) = across(bar, pixel)
                precondition(!near(background, fill), "background \(background)")
                let text = (title as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: 17)]).width
                let left = painted.first!, right = painted.last! + step
                // A lone text stands 16 inside (SwiftUI/SystemFont `lone_bar_*`).
                precondition(abs(right - left - max(44, Double(text) + 32)) <= 1, "shape \(left) \(right) for \(text)")
                precondition(abs(right - (Double(window.bounds.width) - 16)) <= 0.5, "shape ends \(right)")
                let middle = (inked.first! + inked.last! + step) / 2
                precondition(abs(middle - (left + right) / 2) <= 1.5, "text \(middle) in \(left) \(right)")

                let field = views(window).compactMap { $0 as? UISearchTextField }.first!
                let box = field.convert(field.bounds, to: window)
                let capsule = box.insetBy(dx: -5, dy: -5)
                precondition(near(pixel(capsule.maxX - 40, capsule.midY), fill), "field \(pixel(capsule.maxX - 40, capsule.midY))")
                precondition(near(pixel(capsule.midX, capsule.minY + 1), fill))
                precondition(!near(pixel(capsule.minX + 3, capsule.minY + 3), fill), "square corner")
                precondition(!near(pixel(capsule.midX, capsule.minY - 1), fill), "fill outside the field")

                let prompt = views(field).compactMap { $0 as? UILabel }.first { $0.text == "Hunt" }!
                let ink = darkest(of: prompt, pixel)
                precondition(zip(ink, [113, 113, 115]).allSatisfy { abs($0 - $1) <= 2 }, "prompt \(ink)")

                let icon = views(field).compactMap { $0 as? UIImageView }.first { $0.image != nil && abs($0.frame.minX - 13) < 0.01 }!
                precondition(darkest(of: icon, pixel).max()! <= 10, "magnifier \(darkest(of: icon, pixel))")
                // Thin: the ring's left side is at most two points wide and its middle is the field's fill.
                let frame = icon.convert(icon.bounds, to: window)
                let across = frame.minY + frame.height * (7.8 / (58.0 / 3))
                let ring = stride(from: step / 2, to: 7.0, by: step).filter { pixel(frame.minX + $0, across).max()! < 128 }
                precondition(ring.count >= 2 && ring.count <= 6, "ring \(ring)")
                precondition(near(pixel(frame.minX + frame.width * (7.5 / (62.0 / 3)), across), fill), "filled ring")

                icon.tintColor = .red
                change()
                // The magnifier's ink is no longer black once the tint is drawn.
                let after = drawn { field.text == "a" && marked(icon, $0) && darkest(of: icon, $0)[0] > 10 }
                precondition(field.text == "a")
                let repainted = darkest(of: icon, after)
                precondition(repainted[0] >= 245 && repainted[1] <= 80 && repainted[2] <= 80, "tinted \(repainted)")
                print("content verified")
                exit(0)
            }

            @MainActor final class Steps { var change: () -> Void = {} }

            struct Shelf: View {
                let title: String
                let steps: Steps
                @State var query = ""
                var body: some View {
                    steps.change = { query = "a" }
                    _ = query  // The body reads what the step writes.
                    return NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .searchable(text: $query, prompt: Text("Hunt"))
                            .navigationTitle("Shelf")
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text(title) }) } }
                    }
                }
            }

            @main @MainActor struct Demo: App {
                let steps = Steps()
                var body: some Scene {
                    WindowGroup {
                        let title = CommandLine.arguments[1]
                        let _ = RunLoop.main.perform {
                            RunLoop.main.perform { MainActor.assumeIsolated { verify(title) { steps.change() } } }
                        }
                        Shelf(title: title, steps: steps)
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-bar-content", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for title in ["Arrange shelves", "Sort"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, title], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(title): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(title): \(ran.everything)")
            XCTAssertEqual(ran.output, "content verified\n", title)
        }    }

    func testHostedFormControlBindingsByTouch() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @MainActor func verify() {
                final class Model: @unchecked Sendable {
                    var toggle = false
                    var disabledToggle = false
                    var slider = 0.0
                    var selection = 1
                    var editing: [Bool] = []
                }
                let model = Model()
                let host = UIHostingController(rootView: VStack {
                    Toggle(isOn: Binding(get: { model.toggle }, set: { model.toggle = $0 })) { Text("Toggle") }
                    Toggle(isOn: Binding(get: { model.disabledToggle }, set: { model.disabledToggle = $0 })) { Text("Disabled") }.disabled(true)
                    Slider(value: Binding(get: { model.slider }, set: { model.slider = $0 }), in: 0...1, onEditingChanged: { model.editing.append($0) })
                    Picker("Choice", selection: Binding(get: { model.selection }, set: { model.selection = $0 })) {
                        Text("One").tag(1)
                        Text("Two").tag(2)
                    }.pickerStyle(.segmented)
                }.frame(width: 240))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let switches = host.view.subviews.flatMap { $0.subviews }.compactMap { $0 as? UISwitch }
                precondition(switches.count == 2)
                let control = switches[0]
                let disabled = switches[1]
                precondition(control.isEnabled && !disabled.isEnabled)
                UIApplication.shared.injectTap(at: disabled.convert(CGPoint(x: disabled.bounds.midX, y: disabled.bounds.midY), to: window), in: window)
                precondition(!model.disabledToggle)
                UIApplication.shared.injectTap(at: control.convert(CGPoint(x: control.bounds.midX, y: control.bounds.midY), to: window), in: window)
                precondition(model.toggle)
                window.layoutIfNeeded()
                let slider = host.view.subviews.flatMap { $0.subviews }.compactMap { $0 as? UISlider }.first!
                let start = slider.convert(CGPoint(x: 18.5, y: slider.bounds.midY), to: window)
                let middle = slider.convert(CGPoint(x: slider.bounds.midX, y: slider.bounds.midY), to: window)
                let end = slider.convert(CGPoint(x: slider.bounds.maxX - 18.5, y: slider.bounds.midY), to: window)
                // UIScrollView memo, D-drag4 and D-drag5: the drag begins at `middle`, and the lift moves nothing.
                UIApplication.shared.injectDrag(points: [start, middle, end], in: window)
                precondition(model.slider == 0 && model.editing == [true, false], "\\(model.slider) \\(model.editing)")
                // FormControls memo, "Dragging a slider": the value moves by the way since over the slider's width.
                window.layoutIfNeeded()
                UIApplication.shared.injectDrag(points: [start, middle, end, end], in: window)
                precondition(abs(model.slider - Double((end.x - middle.x) / slider.bounds.width)) < 1e-9, "\\(model.slider)")
                precondition(model.editing == [true, false, true, false])
                window.layoutIfNeeded()
                let picker = host.view.subviews.flatMap { $0.subviews }.compactMap { $0 as? UISegmentedControl }.first!
                UIApplication.shared.injectTap(at: picker.convert(CGPoint(x: picker.bounds.width * 0.75, y: picker.bounds.midY), to: window), in: window)
                precondition(model.selection == 2)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-form-control-touch", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testOpacityFadesHostedControlsAndNarrowSliderKeepsItsThumb() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            struct Panel: View {
                let opacity: Double
                let animated: Bool
                var body: some View {
                    let group = VStack {
                        VStack {
                            Toggle(isOn: .constant(true)) { EmptyView() }
                            Picker("Choice", selection: .constant(1)) {
                                Text("One").tag(1)
                                Text("Two").tag(2)
                            }.pickerStyle(.segmented)
                        }
                        Slider(value: .constant(0.5), in: 0...1)
                    }.frame(width: 200).opacity(opacity)
                    return ZStack {
                        Color(UIColor.red).frame(width: 240, height: 200)
                        if animated { group.animation(.default) } else { group }
                    }
                }
            }
            @MainActor func descendants<T: UIView>(_ view: UIView, _ type: T.Type) -> [T] {
                ((view as? T).map { [$0] } ?? []) + view.subviews.flatMap { descendants($0, type) }
            }
            @MainActor func mounted<V: View>(_ root: V, _ check: (UIView) -> Void) {
                let host = UIHostingController(rootView: root)
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                check(host.view)
                window.isHidden = true
                window.rootViewController = nil
            }
            // The number of pixels under the controls that are not the background's red.
            @MainActor func shownPixels(_ view: UIView) -> [Int] {
                let width = Int(view.bounds.width), height = Int(view.bounds.height)
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: CGFloat(height))
                context.scaleBy(x: 1, y: -1)
                view.layer.render(in: context)
                let pixels = context.data!.assumingMemoryBound(to: UInt8.self)
                func pixel(_ x: Int, _ y: Int) -> [UInt8] { (0..<3).map { pixels[y * context.bytesPerRow + x * 4 + $0] } }
                let controls = descendants(view, UIControl.self)
                precondition(controls.count == 3)
                return controls.map { control in
                    let frame = control.convert(control.bounds, to: view).integral
                    var count = 0
                    for y in Int(frame.minY)..<Int(frame.maxY) {
                        for x in Int(frame.minX)..<Int(frame.maxX) where pixel(x, y) != [255, 0, 0] { count += 1 }
                    }
                    return count
                }
            }
            @MainActor func verify() {
                for animated in [false, true] {
                    mounted(Panel(opacity: 0, animated: animated)) { view in
                        precondition(shownPixels(view) == [0, 0, 0], "\\(shownPixels(view))")
                        for control in descendants(view, UIControl.self) {
                            precondition(control.alpha == 1 && control.superview!.alpha == 0)
                            precondition(control.superview !== view && control.superview!.superview === view)
                        }
                    }
                }
                mounted(Panel(opacity: 1, animated: false)) { view in
                    // The switch and the slider. The target paints nothing of a picker's segments.
                    let shown = shownPixels(view)
                    precondition(shown[0] > 0 && shown[2] > 0, "\\(shown)")
                    precondition(descendants(view, UIControl.self).allSatisfy { $0.superview!.alpha == 1 })
                }
                mounted(VStack { Toggle(isOn: .constant(false)) { EmptyView() }.opacity(0.5) }.opacity(0.5)) { view in
                    precondition(descendants(view, UISwitch.self).first!.superview!.alpha == 0.25)
                }
                mounted(Slider(value: .constant(0.25), in: 0...1).frame(width: 12)) { view in
                    let slider = descendants(view, UISlider.self).first!
                    precondition(slider.frame.size == CGSize(width: 12, height: 31))
                    let parts = descendants(slider, UIView.self)
                    // (12 - 37) / 4 to a whole point, and 18.5 + (12 - 37) / 4 for the filled track.
                    precondition(parts.contains { $0.frame == CGRect(x: -6, y: 4, width: 37, height: 24) })
                    precondition(parts.contains { $0.frame == CGRect(x: 0, y: 0, width: 12.25, height: 6) })
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-opacity-controls", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testStackRowsTakeTheirDefaultSpacingFromTheirText() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            struct Frames: PreferenceKey {
                static let defaultValue: [Int: CGRect] = [:]
                static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
                    value.merge(nextValue()) { $1 }
                }
            }
            extension View {
                func measured(_ key: Int) -> some View {
                    background { GeometryReader { Color.clear.preference(key: Frames.self, value: [key: $0.frame(in: .global)]) } }
                }
            }
            @MainActor final class Read { var frames: [Int: CGRect] = [:] }
            @MainActor func verify() {
                for font in [Font.footnote, Font.title] {
                    let read = Read()
                    func text(_ string: String) -> Text { Text(string).font(font) }
                    let root = VStack {
                        Group {
                            Toggle(isOn: .constant(false)) { text("Sync") }.measured(0)
                            HStack { text("Unit"); Spacer(minLength: 8); Slider(value: .constant(0.5), in: 0...1) }.measured(1)
                            HStack { text("Gain"); Spacer(); Slider(value: .constant(0.5), in: 0...1) }.measured(2)
                            Color(UIColor.red).frame(height: 9).measured(3)
                            Toggle(isOn: .constant(true)) { text("Loop") }.measured(4)
                            Toggle(isOn: .constant(false)) { text("Mute") }.measured(5)
                        }.padding(.horizontal, 5)
                    }.frame(width: 300).onPreferenceChange(Frames.self) { read.frames = $0 }
                    let host = UIHostingController(rootView: root)
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    window.rootViewController = host
                    window.makeKeyAndVisible()
                    window.layoutIfNeeded()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
                    let gaps = (0..<5).map { read.frames[$0 + 1]!.minY - read.frames[$0]!.maxY }
                    // FormControls, "Rows that contain text": the distances above and below the text.
                    let footnote = font == .footnote
                    let above = footnote ? 4.802409 : 10.420573, below = footnote ? 8.020671 : 17.352214
                    for (gap, expected) in zip(gaps, [above, below, below, 8, 8]) {
                        precondition(abs(gap - expected) < 0.001, "\\(gaps)")
                    }
                    window.isHidden = true
                    window.rootViewController = nil
                    // A row of only texts is spaced as a text is, by the leading.
                    let texts = Read()
                    let rows = UIHostingController(rootView: VStack {
                        HStack { text("Unit"); Spacer(); text("Gain") }.measured(0)
                        HStack { text("Loop") }.measured(1)
                        text("Mute").measured(2)
                    }.onPreferenceChange(Frames.self) { texts.frames = $0 })
                    let other = UIWindow(frame: UIScreen.main.bounds)
                    other.rootViewController = rows
                    other.makeKeyAndVisible()
                    other.layoutIfNeeded()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
                    let leading: CGFloat = footnote ? 8.0 / 3 : 2.0 / 3
                    for index in 0..<2 {
                        let gap = texts.frames[index + 1]!.minY - texts.frames[index]!.maxY
                        precondition(abs(gap - leading) < 0.001, "\\(gap)")
                    }
                    other.isHidden = true
                    other.rootViewController = nil
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-row-spacing", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // SwiftUI text styles follow `sizeCategory` (the HIG's Dynamic Type sizes), and a layered
    // stack of one view asks the default distances that view asks (FormControls, "Rows that contain text").
    func testTextStylesFollowSizeCategoryAndASingleLayerKeepsItsSpacing() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            struct Frames: PreferenceKey {
                static let defaultValue: [Int: CGRect] = [:]
                static func reduce(value: inout [Int: CGRect], nextValue: () -> [Int: CGRect]) {
                    value.merge(nextValue()) { $1 }
                }
            }
            extension View {
                func measured(_ key: Int) -> some View {
                    background { GeometryReader { Color.clear.preference(key: Frames.self, value: [key: $0.frame(in: .global)]) } }
                }
            }
            @MainActor final class Read { var frames: [Int: CGRect] = [:] }
            @MainActor func frames<V: View>(_ root: V) -> [Int: CGRect] {
                let read = Read()
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { read.frames = $0 })
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
                window.isHidden = true
                window.rootViewController = nil
                return read.frames
            }
            @MainActor func verify() {
                // Line heights are the point size times 2444/2048, rounded up to a third of a point.
                for (category, style, height) in [(ContentSizeCategory.extraSmall, Font.body, 17.0),
                                                  (.medium, .footnote, 14.333333), (.large, .footnote, 15.666667),
                                                  (.large, .body, 20.333333),
                                                  (.accessibilityExtraExtraExtraLarge, .body, 63.333333),
                                                  (.accessibilityExtraExtraExtraLarge, .footnote, 52.666667)] {
                    let found = frames(Text("Ag").font(style).measured(0).environment(\\.sizeCategory, category))
                    precondition(abs(found[0]!.height - height) < 0.001, "\\(category) \\(found)")
                }
                let found = frames(VStack {
                    Group {
                        Toggle(isOn: .constant(false)) { Text("Sync").font(.footnote) }.measured(0)
                        ZStack { HStack { Text("Gain").font(.footnote); Spacer(); Slider(value: .constant(0.5), in: 0...1) } }.measured(1)
                        Toggle(isOn: .constant(true)) { Text("Loop").font(.footnote) }.measured(2)
                        ZStack {
                            Color(UIColor.red).frame(height: 9)
                            Text("Two").font(.footnote)
                        }.measured(3)
                        Toggle(isOn: .constant(true)) { Text("Mute").font(.footnote) }.measured(4)
                    }
                }.frame(width: 300).environment(\\.sizeCategory, .medium))
                let gaps = (0..<4).map { found[$0 + 1]!.minY - found[$0]!.maxY }
                // A 12-point footnote asks 4.561198 above and 7.531901 below; two layers ask nothing.
                for (gap, expected) in zip(gaps, [4.561198, 7.531901, 8, 8]) {
                    precondition(abs(gap - expected) < 0.001, "\\(gaps)")
                }
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-size-category", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testSegmentedPickerStyleReachesDeferredGeometryContent() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @MainActor func verify() {
                final class Model: @unchecked Sendable {
                    var selection = 1
                }
                let model = Model()
                let host = UIHostingController(rootView: GeometryReader { _ in
                    Picker("Choice", selection: Binding(get: { model.selection }, set: { model.selection = $0 })) {
                        Text("One").tag(1)
                        Text("Two").tag(2)
                    }
                }.pickerStyle(.segmented))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let picker = host.view.subviews.flatMap { $0.subviews }.compactMap { $0 as? UISegmentedControl }.first!
                precondition(picker.numberOfSegments == 2 && picker.selectedSegmentIndex == 0)
                precondition(picker.titleForSegment(at: 0) == "One" && picker.titleForSegment(at: 1) == "Two")
                UIApplication.shared.injectTap(at: picker.convert(CGPoint(x: picker.bounds.width * 0.75, y: picker.bounds.midY), to: window), in: window)
                precondition(model.selection == 2)
                window.layoutIfNeeded()
                let updated = host.view.subviews.flatMap { $0.subviews }.compactMap { $0 as? UISegmentedControl }.first!
                precondition(updated.selectedSegmentIndex == 1)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-deferred-picker-style", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // docs/spec/SwiftUI/Tint.md. Target only: each tinted part paints pixels of exactly the tint.
    func testHostedTintedParts() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import CoreGraphics
            @MainActor func tinted<V: View>(_ view: V, green: ClosedRange<UInt8> = 0...0) -> Int {
                let host = UIHostingController(rootView: view)
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.overrideUserInterfaceStyle = .light
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                // Three pixels a point, so that a spinner's small round spokes have whole pixels.
                let size = CGSize(width: host.view.bounds.width * 3, height: host.view.bounds.height * 3)
                let format = UIGraphicsImageRendererFormat()
                format.scale = 1
                let image = UIGraphicsImageRenderer(size: size, format: format).image { _ in
                    _ = host.view.drawHierarchy(in: CGRect(origin: .zero, size: size), afterScreenUpdates: true)
                }
                let context = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: 8,
                                        bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(image.cgImage!, in: CGRect(origin: .zero, size: size))
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                var count = 0
                for y in 0..<Int(size.height) {
                    for x in 0..<Int(size.width) {
                        let at = y * context.bytesPerRow + x * 4
                        if bytes[at] == 255 && green.contains(bytes[at + 1]) && bytes[at + 2] == 255 { count += 1 }
                    }
                }
                window.isHidden = true
                return count
            }
            @MainActor func check<V: View>(_ name: String, _ view: V, green: ClosedRange<UInt8> = 0...0) {
                let plain = tinted(view, green: green)
                let painted = tinted(view.tint(Color(UIColor(red: 1, green: 0, blue: 1, alpha: 1))), green: green)
                precondition(plain == 0 && painted > 3, "\\(name): \\(plain) \\(painted)")
            }
            @MainActor func verify() {
                check("toggle", Toggle(isOn: .constant(true)) { EmptyView() })
                check("slider", Slider(value: .constant(0.5)))
                // The strongest spoke has 0.855 of the tint over white.
                check("spinner", ProgressView(), green: 36...38)
                check("button", Button(action: {}) { Text("Title") })
                check("link", NavigationStack { NavigationLink("Title") { Text("Next") } })
                let picker = Picker("", selection: .constant(0)) { Text("One").tag(0) }.pickerStyle(.segmented)
                precondition(tinted(picker.tint(Color(UIColor(red: 1, green: 0, blue: 1, alpha: 1)))) == 0)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-tinted-parts", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testHostedControlTapActions() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @MainActor func verify() {
                var button = 0
                var gesture = 0
                var double = 0
                let host = UIHostingController(rootView: HStack(spacing: 0) {
                    Button(action: { button += 1 }) { Color.red.frame(width: 40, height: 40) }
                    Color(UIColor.blue).frame(width: 40, height: 40).onTapGesture { gesture += 1 }
                    Color(UIColor.green).frame(width: 40, height: 40).onTapGesture(count: 2) { double += 1 }
                })
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let center = CGPoint(x: host.view.bounds.midX, y: host.view.bounds.midY + (host.view.safeAreaInsets.top - host.view.safeAreaInsets.bottom) / 2)
                func tap(_ x: CGFloat, _ timestamp: TimeInterval) {
                    UIApplication.shared.injectTap(at: host.view.convert(CGPoint(x: center.x + x, y: center.y), to: window), in: window, timestamp: timestamp)
                }
                tap(-40, 1)
                precondition(button == 1 && gesture == 0 && double == 0)
                tap(0, 2)
                precondition(button == 1 && gesture == 1 && double == 0)
                tap(40, 3)
                precondition(double == 0)
                tap(40, 3.1)
                precondition(double == 1 && button == 1 && gesture == 1)
                tap(100, 4)
                precondition(double == 1 && button == 1 && gesture == 1)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-control-taps", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // NavigationStack memo D4, D11, D13 and D23. These injected taps are target-only.
    func testHostedNavigationLinkAndBackTap() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            final class Journal: @unchecked Sendable {
                var path = NavigationPath()
                var writes = [Int]()
                var frames = [String: CGRect]()
                var push: (() -> Void)?
                var pop: (() -> Void)?
                var pushUnresolved: (() -> Void)?
                var readPathCount: (() -> Int)?
            }
            struct Marker: View {
                let journal: Journal
                let name: String
                var body: some View {
                    GeometryReader { proxy in
                        let _ = journal.frames[name] = proxy.frame(in: .global)
                        Color.clear
                    }
                }
            }
            struct StateOwner: View {
                let journal: Journal
                @State private var path = NavigationPath()
                init(journal: Journal) { self.journal = journal }
                var body: some View {
                    journal.push = { path.append(13) }
                    journal.pop = { path.removeLast() }
                    journal.pushUnresolved = { var next = path; next.append("unregistered"); next.append(14); path = next }
                    journal.readPathCount = { path.count }
                    return NavigationStack(path: $path) {
                        Color(UIColor.blue).navigationTitle("State root")
                            .navigationDestination(for: Int.self) { value in
                                Color(UIColor.green).navigationTitle(String(value))
                            }
                    }
                }
            }
            @MainActor func verify() {
                let journal = Journal()
                let binding = Binding(get: { journal.path }, set: { value in
                    journal.path = value
                    journal.writes.append(value.count)
                })
                let host = UIHostingController(rootView: NavigationStack(path: binding) {
                    VStack {
                        NavigationLink(value: 7) {
                            Color(UIColor.blue).frame(width: 60, height: 30)
                                .background { Marker(journal: journal, name: "value") }
                        }
                        NavigationLink {
                            Color(UIColor.green).frame(width: 80, height: 40)
                                .background { Marker(journal: journal, name: "direct") }
                                .navigationTitle("Direct")
                        } label: {
                            Color(UIColor.blue).frame(width: 60, height: 30)
                                .background { Marker(journal: journal, name: "link") }
                        }
                    }
                    .navigationTitle("Root")
                    .navigationDestination(for: Int.self) { value in
                        Color(UIColor.green).frame(width: 70, height: 40)
                            .background { Marker(journal: journal, name: "number") }
                            .navigationTitle(String(value))
                    }
                })
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                func settle() {
                    window.layoutIfNeeded()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                    window.layoutIfNeeded()
                }
                func tap(_ frame: CGRect) {
                    UIApplication.shared.injectTap(at: CGPoint(x: frame.midX, y: frame.midY), in: window)
                    settle()
                }
                settle()
                let navigation = host.children.compactMap { $0 as? UINavigationController }.first!
                precondition(navigation.topViewController?.navigationItem.title == "Root")
                let valueFrame = journal.frames["value"]!
                precondition(valueFrame.size == CGSize(width: 60, height: 30))
                tap(valueFrame)
                precondition(journal.path == NavigationPath([7]) && journal.writes == [1])
                precondition(navigation.topViewController?.navigationItem.title == "7")
                precondition(journal.frames["number"]?.size == CGSize(width: 70, height: 40))
                func back() {
                    let frame = navigation.navigationBar.convert(navigation.navigationBar.bounds, to: window)
                    tap(CGRect(x: frame.minX + 16, y: frame.minY, width: 44, height: 44))
                }
                back()
                precondition(journal.path.isEmpty && journal.writes == [1, 0])
                precondition(navigation.topViewController?.navigationItem.title == "Root")
                tap(journal.frames["link"]!)
                precondition(journal.path.isEmpty && journal.writes == [1, 0])
                precondition(navigation.topViewController?.navigationItem.title == "Direct")
                precondition(journal.frames["direct"]?.size == CGSize(width: 80, height: 40))
                back()
                precondition(journal.path.isEmpty && journal.writes == [1, 0])
                precondition(navigation.topViewController?.navigationItem.title == "Root")

                // Path observation must work when the owner only passes the projected binding.
                let stateHost = UIHostingController(rootView: StateOwner(journal: journal))
                window.rootViewController = stateHost
                settle()
                let stateNavigation = stateHost.children.compactMap { $0 as? UINavigationController }.first!
                precondition(stateNavigation.topViewController?.navigationItem.title == "State root")
                journal.push!()
                settle()
                precondition(stateNavigation.topViewController?.navigationItem.title == "13")
                journal.pop!()
                settle()
                precondition(stateNavigation.topViewController?.navigationItem.title == "State root")
                journal.pushUnresolved!()
                settle()
                precondition(journal.readPathCount!() == 2 && stateNavigation.viewControllers.count == 2)
                let unresolvedBar = stateNavigation.navigationBar.convert(stateNavigation.navigationBar.bounds, to: window)
                tap(CGRect(x: unresolvedBar.minX + 16, y: unresolvedBar.minY, width: 44, height: 44))
                precondition(journal.readPathCount!() == 0)
                precondition(stateNavigation.topViewController?.navigationItem.title == "State root")
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-navigation-taps", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = program.deletingLastPathComponent().appendingPathComponent(".nashi-system-fonts")
        try FileManager.default.createDirectory(at: fonts, withIntermediateDirectories: true)
        for style in ["Regular", "Bold", "Italic", "BoldItalic"] {
            let file = "LiberationSans-\(style).ttf"
            try FileManager.default.copyItem(at: repository.appendingPathComponent("ThirdParty/liberation-fonts/" + file),
                                             to: fonts.appendingPathComponent(file))
        }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // The box, place and colors asserted are those of the SwiftUI/List/link_mark_* recordings.
    func testListRowLinksDrawADisclosureChevronInTheirReservedSpace() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import Foundation
            final class Journal: @unchecked Sendable {
                var frames = [Int: CGRect]()
                var filter: (() -> Void)?
                var pop: (() -> Void)?
            }
            struct Marked: View {
                let journal: Journal
                let id: Int
                var body: some View {
                    SwiftUI.Color.clear.frame(height: 40).background {
                        GeometryReader { proxy in
                            let _ = journal.frames[id] = proxy.frame(in: .global)
                            SwiftUI.Color.clear
                        }
                    }
                }
            }
            struct Root: View {
                let journal: Journal
                @State private var links = [1, 2, 3]
                @State private var path = NavigationPath()
                var body: some View {
                    journal.filter = { links = [3] }
                    journal.pop = { path.removeLast() }
                    return NavigationStack(path: $path) {
                        List {
                            Marked(journal: journal, id: 0)
                            ForEach(links, id: \.self) { id in
                                NavigationLink(value: id) { Marked(journal: journal, id: id) }
                            }
                        }
                        .navigationDestination(for: Int.self) { _ in SwiftUI.Color(UIColor.green) }
                    }
                }
            }
            @MainActor func verify(direction: LayoutDirection) {
                UIView.setAnimationsEnabled(false)
                let journal = Journal()
                let host = UIHostingController(rootView: Root(journal: journal).environment(\.layoutDirection, direction))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                func settle() {
                    window.layoutIfNeeded()
                    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
                    window.layoutIfNeeded()
                }
                let width = Int(window.bounds.width) * 3, height = Int(window.bounds.height) * 3
                /// The pixels darker than the card within a rect of the window, three to a point.
                func ink(_ rect: CGRect) -> [(x: Int, y: Int)] {
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                        bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.translateBy(x: 0, y: CGFloat(height))
                    context.scaleBy(x: 3, y: -3)
                    window.layer.render(in: context)
                    var found: [(x: Int, y: Int)] = []
                    for y in Int((rect.minY * 3).rounded(.up))..<Int(rect.maxY * 3) {
                        for x in Int((rect.minX * 3).rounded(.up))..<Int(rect.maxX * 3)
                        where context.data!.load(fromByteOffset: (y * width + x) * 4, as: UInt8.self) < 240 {
                            found.append((x, y))
                        }
                    }
                    return found
                }
                let rtl = direction == .rightToLeft
                /// The 22 points a link reserves beside its label, clear of the separators.
                func space(_ label: CGRect) -> CGRect {
                    CGRect(x: rtl ? label.minX - 22 : label.maxX, y: label.minY, width: 22, height: label.height)
                }
                func expectChevrons(_ ids: [Int], _ stage: String) {
                    for id in ids {
                        let label = journal.frames[id]!, area = space(label)
                        let mark = ink(area)
                        precondition(!mark.isEmpty, "\(stage): no mark in row \(id)")
                        let top = mark.map(\.y).min()!, bottom = mark.map(\.y).max()!
                        precondition(bottom - top >= 24 && CGFloat(top) > area.minY * 3 && CGFloat(bottom) < area.maxY * 3 - 1, "\(stage): \(top)..\(bottom)")
                        // How far the mark reaches from the leading side, per pixel row.
                        func reach(_ row: Int) -> Int {
                            mark.filter { abs($0.y - row) <= 1 }.map { rtl ? -$0.x : $0.x }.max()!
                        }
                        let middle = reach((top + bottom) / 2)
                        precondition(middle >= reach(top + 1) + 9 && middle >= reach(bottom - 1) + 9, "\(stage): not pointing away")
                        // Nothing of the mark leaves the reserved space towards the label.
                        let inside = CGRect(x: rtl ? label.minX : label.maxX - 22, y: label.minY, width: 22, height: label.height)
                        precondition(ink(inside).isEmpty, "\(stage): ink over the label of row \(id)")
                    }
                }
                settle()
                let plain = journal.frames[0]!
                precondition(plain.width == journal.frames[1]!.width + 22)
                let plainEnd = CGRect(x: rtl ? plain.minX : plain.maxX - 22, y: plain.minY, width: 22, height: plain.height)
                precondition(ink(plainEnd).isEmpty, "a mark beside a row without a link")
                expectChevrons([1, 2, 3], "resting")
                let label = journal.frames[1]!
                UIApplication.shared.injectTap(at: CGPoint(x: label.midX, y: label.midY), in: window)
                settle()
                let navigation = host.children.compactMap { $0 as? UINavigationController }.first!
                precondition(navigation.viewControllers.count == 2)
                journal.pop!()
                settle()
                precondition(navigation.viewControllers.count == 1)
                expectChevrons([1, 2, 3], "returned-to")
                let third = journal.frames[2]!
                journal.filter!()
                settle()
                expectChevrons([3], "filtered")
                precondition(ink(space(third)).isEmpty, "a mark left where a row was filtered away")
            }
            struct Short: View {
                let journal: Journal
                var body: some View {
                    NavigationStack {
                        List {
                            NavigationLink(value: 1) { Marked(journal: journal, id: 1).frame(width: 50) }
                            NavigationLink(value: nil as Int?) { Marked(journal: journal, id: 2).frame(width: 90) }
                        }
                        .navigationDestination(for: Int.self) { _ in SwiftUI.Color(UIColor.green) }
                    }
                }
            }
            /// A link narrower than its row still stands its mark at the row's edge.
            @MainActor func verifyShort(style: UIUserInterfaceStyle, card: [Int], mark: [Int], inactive: [Int]) {
                let journal = Journal()
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.overrideUserInterfaceStyle = style
                window.rootViewController = UIHostingController(rootView: Short(journal: journal))
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.5))
                window.layoutIfNeeded()
                let width = Int(window.bounds.width) * 3, height = Int(window.bounds.height) * 3
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                    bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: CGFloat(height))
                context.scaleBy(x: 3, y: -3)
                window.layer.render(in: context)
                func pixel(_ x: Int, _ y: Int) -> [Int] {
                    (0..<3).map { Int(context.data!.load(fromByteOffset: (y * width + x) * 4 + $0, as: UInt8.self)) }
                }
                func near(_ a: [Int], _ b: [Int]) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= 2 } }
                for (id, color) in [(1, mark), (2, inactive)] {
                    let label = journal.frames[id]!
                    precondition(label.minX == 32, "label \(label)")
                    // The row's content ends 32 points from the window's edge.
                    let end = (Int(window.bounds.width) - 32) * 3, middle = Int(label.midY * 3)
                    var inked: [(x: Int, y: Int)] = []
                    for y in middle - 30..<middle + 30 {
                        for x in end - 90..<end where !near(pixel(x, y), card) { inked.append((x, y)) }
                    }
                    let xs = inked.map(\.x), ys = inked.map(\.y)
                    precondition(end - xs.max()! - 1 == 7 && xs.max()! - xs.min()! + 1 == 21, "across \(xs.min()!) \(xs.max()!) \(end)")
                    precondition(ys.min()! == middle - 18 && ys.max()! == middle + 17, "down \(ys.min()!) \(ys.max()!) \(middle)")
                    let tip = pixel(xs.max()! - 2, middle)
                    precondition(near(tip, color), "row \(id): \(tip)")
                    precondition(near(pixel(end - 45, middle), card), "card \(pixel(end - 45, middle))")
                }
            }
            MainActor.assumeIsolated {
                verify(direction: .leftToRight)
                verify(direction: .rightToLeft)
                verifyShort(style: .light, card: [255, 255, 255], mark: [197, 197, 199], inactive: [226, 226, 227])
                verifyShort(style: .dark, card: [28, 28, 30], mark: [90, 90, 94], inactive: [59, 59, 62])
            }
            """#
        let (compiled, program) = try build.compile(source, name: "swiftui-link-row-disclosure", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = program.deletingLastPathComponent().appendingPathComponent(".nashi-system-fonts")
        try FileManager.default.createDirectory(at: fonts, withIntermediateDirectories: true)
        for style in ["Regular", "Bold", "Italic", "BoldItalic"] {
            let file = "LiberationSans-\(style).ttf"
            try FileManager.default.copyItem(at: repository.appendingPathComponent("ThirdParty/liberation-fonts/" + file),
                                             to: fonts.appendingPathComponent(file))
        }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testDisabledHostedControlsSuppressTapActions() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @MainActor func verify() {
                var button = 0
                var gesture = 0
                let host = UIHostingController(rootView: HStack(spacing: 0) {
                    Button(action: { button += 1 }) { Color.red.frame(width: 40, height: 40) }.disabled(false)
                    Color.red.frame(width: 40, height: 40).onTapGesture { gesture += 1 }
                }.disabled(true))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let center = CGPoint(x: host.view.bounds.midX, y: host.view.bounds.midY + (host.view.safeAreaInsets.top - host.view.safeAreaInsets.bottom) / 2)
                UIApplication.shared.injectTap(at: host.view.convert(CGPoint(x: center.x - 20, y: center.y), to: window), in: window, timestamp: 1)
                UIApplication.shared.injectTap(at: host.view.convert(CGPoint(x: center.x + 20, y: center.y), to: window), in: window, timestamp: 2)
                precondition(button == 0 && gesture == 0)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-disabled-control-taps", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testContentShapeFiltersHostedTaps() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import SwiftUI
            import UIKit
            import Foundation
            @MainActor func verify() {
                var rounded = 0
                var evenOdd = 0
                let ring = Path {
                    $0.addRect(CGRect(x: -10, y: -10, width: 80, height: 80))
                    $0.addRect(CGRect(x: 20, y: 20, width: 20, height: 20))
                }
                let host = UIHostingController(rootView: HStack(spacing: 0) {
                    Color.red.frame(width: 60, height: 60)
                        .contentShape(RoundedRectangle(cornerRadius: 30, style: .circular))
                        .onTapGesture { rounded += 1 }
                    Color.red.frame(width: 60, height: 60)
                        .onTapGesture { evenOdd += 1 }
                        .contentShape(ring, eoFill: true)
                })
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = host
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                let center = CGPoint(x: host.view.bounds.midX, y: host.view.bounds.midY + (host.view.safeAreaInsets.top - host.view.safeAreaInsets.bottom) / 2)
                func tap(_ x: CGFloat, _ y: CGFloat, _ timestamp: TimeInterval) {
                    UIApplication.shared.injectTap(at: host.view.convert(CGPoint(x: center.x + x, y: center.y + y), to: window), in: window, timestamp: timestamp)
                }
                tap(-58, -28, 1)
                precondition(rounded == 0 && evenOdd == 0)
                tap(-30, 0, 2)
                precondition(rounded == 1 && evenOdd == 0)
                tap(30, 0, 3)
                precondition(rounded == 1 && evenOdd == 0)
                tap(10, 0, 4)
                precondition(rounded == 1 && evenOdd == 1)
                tap(65, 0, 5)
                precondition(rounded == 1 && evenOdd == 1)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "swiftui-content-shape-taps", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testCustomSceneStateWritesUpdateTheHostedContent() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import Foundation

            @MainActor enum Trace {
                static var rendered: [[Int]] = []
                static var assign: (() -> Void)?

                static func observe(outerSnapshot: Int, innerSnapshot: Int, outer: Binding<Int>, inner: Binding<Int>) {
                    let values = [outerSnapshot, innerSnapshot, outer.wrappedValue, inner.wrappedValue]
                    guard rendered.last != values else { return }
                    rendered.append(values)
                    switch values {
                    case [0, 10, 0, 10]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                outer.wrappedValue = 1
                                precondition(outer.wrappedValue == 1 && inner.wrappedValue == 10)
                            }
                        }
                    case [1, 10, 1, 10]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                inner.wrappedValue = 11
                                precondition(inner.wrappedValue == 11 && outer.wrappedValue == 1)
                            }
                        }
                    case [1, 11, 1, 11]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                assign!()
                                precondition(inner.wrappedValue == 12 && outer.wrappedValue == 1)
                            }
                        }
                    case [1, 12, 1, 12]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                precondition(rendered == [[0, 10, 0, 10], [1, 10, 1, 10], [1, 11, 1, 11], [1, 12, 1, 12]])
                                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                                let controller = scene.keyWindow!.rootViewController as! UIHostingController<Child>
                                precondition(controller.rootView.outerSnapshot == 1 && controller.rootView.innerSnapshot == 12)
                                precondition(controller.rootView.outer == 1 && controller.rootView.inner == 12)
                                precondition(controller.view.layer.sublayers?.last?.backgroundColor == UIColor.white.cgColor)
                                print("SwiftUI scene state verified")
                                exit(0)
                            }
                        }
                    default: preconditionFailure("Unexpected scene state: \(values)")
                    }
                }
            }

            struct Child: View {
                @Binding var outer: Int
                @Binding var inner: Int
                let outerSnapshot: Int
                let innerSnapshot: Int
                var body: some View {
                    let _ = Trace.observe(outerSnapshot: outerSnapshot, innerSnapshot: innerSnapshot, outer: $outer, inner: $inner)
                    Color(innerSnapshot == 12 ? UIColor.white : UIColor.clear)
                }
            }

            struct InnerScene: Scene {
                @State var count = 10
                @Environment(\.locale) var locale
                @Binding var outer: Int
                let outerSnapshot: Int
                var body: some Scene {
                    let _ = precondition(locale == .current)
                    let snapshot = count
                    let _ = Trace.assign = { count = 12 }
                    WindowGroup { Child(outer: $outer, inner: $count, outerSnapshot: outerSnapshot, innerSnapshot: snapshot) }
                }
            }

            struct OuterScene: Scene {
                @State var count = 0
                @Environment(\.locale) var locale
                var body: some Scene {
                    let _ = precondition(locale == .current)
                    let snapshot = count
                    Group { InnerScene(outer: $count, outerSnapshot: snapshot) }
                }
            }

            @main @MainActor struct Demo: App {
                var body: some Scene { OuterScene() }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-scene-state", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "SwiftUI scene state verified\n")
    }

    func testAppStateWritesUpdateTheHostedContent() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import Foundation

            @MainActor enum Trace {
                static var rendered: [[Int]] = []
                static var assign: (() -> Void)?

                static func observe(snapshot: Int, count: Binding<Int>, detail: Binding<Int>) {
                    let values = [snapshot, count.wrappedValue, detail.wrappedValue]
                    guard rendered.last != values else { return }
                    rendered.append(values)
                    switch values {
                    case [0, 0, 0]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                count.wrappedValue = 7
                                precondition(count.wrappedValue == 7)
                            }
                        }
                    case [7, 7, 0]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                detail.wrappedValue = 3
                                precondition(detail.wrappedValue == 3)
                            }
                        }
                    case [7, 7, 3]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                assign!()
                                precondition(count.wrappedValue == 9)
                            }
                        }
                    case [9, 9, 3]:
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                precondition(rendered == [[0, 0, 0], [7, 7, 0], [7, 7, 3], [9, 9, 3]])
                                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                                let controller = scene.keyWindow!.rootViewController as! UIHostingController<Child>
                                precondition(controller.rootView.snapshot == 9)
                                precondition(controller.rootView.count == 9 && controller.rootView.detail == 3)
                                precondition(controller.view.layer.sublayers?.last?.backgroundColor == UIColor.white.cgColor)
                                print("SwiftUI app state verified")
                                exit(0)
                            }
                        }
                    default: preconditionFailure("Unexpected app state: \(values)")
                    }
                }
            }

            struct Child: View {
                @Binding var count: Int
                @Binding var detail: Int
                let snapshot: Int
                var body: some View {
                    let _ = Trace.observe(snapshot: snapshot, count: $count, detail: $detail)
                    Color(snapshot == 9 ? UIColor.white : UIColor.clear)
                }
            }

            @main @MainActor struct Demo: App {
                @State var count = 0
                @State var detail = 0
                var body: some Scene {
                    let snapshot = count
                    let _ = Trace.assign = { count = 9 }
                    WindowGroup { Child(count: $count, detail: $detail, snapshot: snapshot) }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-app-state", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "SwiftUI app state verified\n")
    }

    func testSceneNavigationInlineTitleShowsOnlyWithoutALargeTitle() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import Foundation

            @MainActor func verify(_ kind: String) {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                var window = scene.keyWindow!
                if kind == "large" || kind == "inline" {
                    let root = UIViewController()
                    root.title = "Journal"
                    root.view.backgroundColor = .white
                    let navigation = UINavigationController(rootViewController: root)
                    navigation.navigationBar.prefersLargeTitles = kind == "large"
                    window = UIWindow(frame: UIScreen.main.bounds)
                    window.rootViewController = navigation
                    window.makeKeyAndVisible()
                }
                window.layoutIfNeeded()
                func labels(_ view: UIView) -> [UILabel] {
                    (view as? UILabel).map { [$0] } ?? view.subviews.flatMap(labels)
                }
                let titles = labels(window).filter { $0.text == "Journal" }
                let inline = titles.filter { $0.font.pointSize == 17 }
                precondition(inline.count == 1 && !inline[0].isHidden && inline[0].alpha == 1)
                let large = titles.filter { $0.font.pointSize == 34 }
                precondition(large.count == (kind == "inline" ? 0 : 1))

                // The alphas from the label's container up to the window.
                var alphas: [CGFloat] = []
                var ancestor = inline[0].superview
                while let view = ancestor {
                    precondition(!view.isHidden)
                    alphas.append(view.alpha)
                    ancestor = view.superview
                }
                precondition(alphas.count > 2 && alphas.first == (kind == "inline" ? 1 : 0), "alphas \(alphas)")
                precondition(alphas.dropFirst().allSatisfy { $0 == 1 }, "alphas \(alphas)")

                let scale = window.screen.scale
                let width = Int(ceil(window.bounds.width * scale))
                let height = Int(ceil(window.bounds.height * scale))
                func pixels(_ frame: CGRect) -> [UInt8] {
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                            bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.translateBy(x: 0, y: CGFloat(height))
                    context.scaleBy(x: scale, y: -scale)
                    window.layer.render(in: context)
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    var result: [UInt8] = []
                    for y in Int(frame.minY * scale)..<Int(frame.maxY * scale) {
                        for x in Int(frame.minX * scale)..<Int(frame.maxX * scale) {
                            for channel in 0..<4 { result.append(bytes[y * context.bytesPerRow + x * 4 + channel]) }
                        }
                    }
                    return result
                }
                // Pixels the label contributes: those that change when it is taken away.
                func drawn(_ label: UILabel) -> Int {
                    let frame = label.convert(label.bounds, to: window)
                    precondition(!frame.isEmpty && window.bounds.contains(frame))
                    let with = pixels(frame)
                    label.isHidden = true
                    let without = pixels(frame)
                    label.isHidden = false
                    return stride(from: 0, to: with.count, by: 4).filter { with[$0..<$0 + 4] != without[$0..<$0 + 4] }.count
                }
                let inlinePixels = drawn(inline[0])
                precondition(kind == "inline" ? inlinePixels > 20 : inlinePixels == 0, "inline pixels \(inlinePixels)")
                if kind != "inline" { precondition(drawn(large[0]) > 20) }
                print("inline title verified")
                exit(0)
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let kind = CommandLine.arguments[1]
                        let _ = RunLoop.main.perform { MainActor.assumeIsolated { verify(kind) } }
                        NavigationStack {
                            if kind == "list" {
                                List { Color.clear.frame(height: 44) }.navigationTitle("Journal")
                            } else {
                                Color.clear.navigationTitle(kind == "plain" ? "Journal" : "Other")
                            }
                        }
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "navigation-inline-title", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["large", "inline", "list", "plain"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(kind): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(kind): \(ran.everything)")
            XCTAssertEqual(ran.output, "inline title verified\n", kind)
        }
    }

    // SystemFont/arriving_search_*: a presented field turns compact when a list replaces
    // the content above it, an empty list gets its rows or a toolbar button appears; a field
    // mounted or arriving with its rows and button does not. A toolbar item shows the upper material image of a short list.
    func testSceneSearchListReplacingContentUsesCompactMagnifier() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import Foundation

            @MainActor func verify(_ kind: String) {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                for _ in 0..<5 {
                    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                    window.layoutIfNeeded()
                }
                func allImages(_ view: UIView) -> [UIImageView] {
                    if let image = view as? UIImageView { return [image] }
                    return view.subviews.flatMap(allImages)
                }
                func images(_ view: UIView) -> [UIImageView] { allImages(view).filter { $0.image != nil } }
                let upper = allImages(window).filter { !$0.isHidden && $0.frame.size == CGSize(width: window.bounds.width + 240, height: 332) }
                precondition(upper.count == (["toolbar", "late", "button"].contains(kind) ? 1 : 0), "upper \(upper.count)")
                let found = images(window)
                precondition(found.count == 1, "images \(found.count)")
                let frame = found[0].frame
                let compact: [Double] = [13, 28.0 / 3, 61.0 / 3, 56.0 / 3]
                let regular: [Double] = [13, 9, 62.0 / 3, 58.0 / 3]
                let expected = ["replaced", "late", "button"].contains(kind) ? compact : regular
                let actual = [frame.minX, frame.minY, frame.width, frame.height].map(Double.init)
                precondition(zip(actual, expected).allSatisfy { abs($0 - $1) < 0.001 }, "magnifier \(actual)")
                precondition(found[0].bounds.size == frame.size)
                print("magnifier verified")
                exit(0)
            }

            struct Ledger: View {
                let kind: String
                @State var loaded: Bool
                @State var rows: Int
                @State var query = ""
                @State var button = false
                var list: some View {
                    List { ForEach(0..<rows, id: \.self) { _ in Color.clear.frame(height: 44) } }
                }
                @ViewBuilder var content: some View {
                    if loaded {
                        if ["arrived", "toolbar", "late", "button"].contains(kind) {
                            if kind == "button" {
                                list.searchable(text: $query)
                                    .onAppear { RunLoop.main.perform { MainActor.assumeIsolated { button = true } } }
                                    .toolbar { ToolbarItem { if button { Button(action: {}, label: { Text("Go") }) } } }
                            } else if kind == "late" {
                                list.searchable(text: $query)
                                    .onAppear { RunLoop.main.perform { MainActor.assumeIsolated { rows = 2 } } }
                                    .toolbar { ToolbarItem { Button(action: {}, label: { Text("Go") }) } }
                            } else if kind == "toolbar" {
                                list.searchable(text: $query).toolbar { ToolbarItem { Button(action: {}, label: { Text("Go") }) } }
                            } else {
                                list.searchable(text: $query)
                            }
                        } else {
                            list
                        }
                    } else {
                        Color.clear.onAppear { loaded = true }
                    }
                }
                var body: some View {
                    NavigationStack {
                        if ["arrived", "toolbar", "late", "button"].contains(kind) {
                            content.navigationTitle("Ledger")
                        } else {
                            content.searchable(text: $query).navigationTitle("Ledger")
                        }
                    }
                }
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let kind = CommandLine.arguments[1]
                        // A turn later than the content's first appearance and what that queues.
                        let _ = RunLoop.main.perform {
                            RunLoop.main.perform { MainActor.assumeIsolated { verify(kind) } }
                        }
                        Ledger(kind: kind, loaded: kind == "initial", rows: kind == "late" ? 0 : 2)
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-replacing-search", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["replaced", "initial", "arrived", "toolbar", "late", "button"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(kind): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(kind): \(ran.everything)")
            XCTAssertEqual(ran.output, "magnifier verified\n", kind)
        }
    }

    // What no observation records keeps the larger image: rows or a button that come back, several
    // buttons, a screen without a large title, a pushed screen and a return to the root. A toolbar
    // item shows the upper material image of a short list on the first screen alone.
    func testSceneSearchMagnifierKeepsSizeOutsideRecordedArrivals() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import Foundation

            // Rows of the root list, toolbar buttons and pushed screens.
            typealias Stage = (rows: Int, buttons: Int, depth: Int)

            func stages(_ kind: String) -> [Stage] {
                switch kind {
                case "rows", "untitledRows": [(0, 0, 0), (2, 0, 0)]
                case "rowsAgain": [(2, 0, 0), (0, 0, 0), (2, 0, 0)]
                case "button", "untitledButton": [(2, 0, 0), (2, 1, 0)]
                case "buttonAgain": [(2, 1, 0), (2, 0, 0), (2, 1, 0)]
                case "buttons": [(2, 0, 0), (2, 2, 0)]
                case "covered": [(0, 0, 0), (0, 0, 1), (2, 0, 1)]
                case "returned": [(0, 0, 0), (0, 0, 1), (2, 0, 1), (2, 0, 0)]
                case "pushedShared": [(2, 0, 0), (2, 0, 1)]
                case "pushedList": [(2, 0, 0), (2, 0, 1)]
                case "returnedButton": [(2, 1, 0), (2, 1, 1), (2, 1, 0)]
                default: preconditionFailure(kind)
                }
            }

            @MainActor var apply: ((Stage) -> Void)?

            @MainActor func verify(_ kind: String) {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                func settle() {
                    for _ in 0..<5 {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                        window.layoutIfNeeded()
                    }
                }
                settle()
                for stage in stages(kind).dropFirst() {
                    apply!(stage)
                    settle()
                }
                func images(_ view: UIView, inField: Bool) -> [UIImageView] {
                    let inside = inField || view is UISearchTextField
                    if let image = view as? UIImageView { return inside && image.image != nil ? [image] : [] }
                    return view.subviews.flatMap { images($0, inField: inside) }
                }
                func upper(_ view: UIView) -> Int {
                    let size = CGSize(width: window.bounds.width + 240, height: 332)
                    let own = view is UIImageView && !view.isHidden && view.frame.size == size ? 1 : 0
                    return view.subviews.reduce(own) { $0 + upper($1) }
                }
                let shown = ["button", "buttonAgain", "buttons"].contains(kind) ? 1 : 0
                precondition(upper(window) == shown, "upper \(upper(window))")
                let found = images(window, inField: false)
                precondition(found.count == 1, "images \(found.count)")
                let compact = ["rows", "button"].contains(kind)
                let width: Double = compact ? 61.0 / 3 : 62.0 / 3
                precondition(abs(Double(found[0].frame.width) - width) < 0.001, "magnifier \(found[0].frame)")
                print("magnifier verified")
                exit(0)
            }

            struct Ledger: View {
                let kind: String
                @State var rows: Int
                @State var buttons: Int
                @State var path = NavigationPath()
                @State var query = ""
                @State var other = ""
                var shared: Bool { kind == "pushedShared" }
                var list: some View {
                    List { ForEach(0..<rows, id: \.self) { _ in Color.clear.frame(height: 44) } }
                        .toolbar { ToolbarItem { if buttons > 0 { Button(action: {}, label: { Text("One") }) } } }
                        .toolbar { ToolbarItem { if buttons > 1 { Button(action: {}, label: { Text("Two") }) } } }
                        .navigationDestination(for: Int.self) { _ in
                            if kind == "pushedList" {
                                List { Color.clear.frame(height: 44) }
                                    .toolbar { ToolbarItem { Button(action: {}, label: { Text("Done") }) } }
                                    .searchable(text: $other).navigationTitle("Entry")
                            } else if shared {
                                Color.clear.navigationTitle("Entry")
                                    .toolbar { ToolbarItem { Button(action: {}, label: { Text("Done") }) } }
                            } else {
                                Color.clear.searchable(text: $other).navigationTitle("Entry")
                            }
                        }
                }
                @ViewBuilder var root: some View {
                    if kind.hasPrefix("untitled") {
                        list.searchable(text: $query)
                    } else if shared {
                        list.navigationTitle("Ledger")
                    } else {
                        list.searchable(text: $query).navigationTitle("Ledger")
                    }
                }
                var body: some View {
                    let _ = (apply = { stage in
                        rows = stage.rows
                        buttons = stage.buttons
                        if stage.depth > path.count { path.append(1) }
                        if stage.depth < path.count { path.removeLast() }
                    })
                    if shared {
                        NavigationStack(path: $path) { root }.searchable(text: $query)
                    } else {
                        NavigationStack(path: $path) { root }
                    }
                }
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let kind = CommandLine.arguments[1]
                        let _ = RunLoop.main.perform { MainActor.assumeIsolated { verify(kind) } }
                        Ledger(kind: kind, rows: stages(kind)[0].rows, buttons: stages(kind)[0].buttons)
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-kept-magnifier", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["rows", "untitledRows", "rowsAgain", "button", "untitledButton", "buttonAgain", "buttons",
                     "covered", "returned", "pushedShared", "pushedList", "returnedButton"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(kind): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(kind): \(ran.everything)")
            XCTAssertEqual(ran.output, "magnifier verified\n", kind)
        }
    }

    // A change under a presented field with a button beside it turns the larger image compact,
    // whatever reads the changed value. Without a button the image keeps its size.
    func testSceneSearchMagnifierTurnsCompactAfterChangeBesideButton() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import Foundation

            private struct DepthKey: EnvironmentKey { static let defaultValue = 0 }
            extension EnvironmentValues {
                var depth: Int {
                    get { self[DepthKey.self] }
                    set { self[DepthKey.self] = newValue }
                }
            }

            @MainActor final class Steps {
                var show: (() -> Void)?
                var change: (() -> Void)?
            }

            @MainActor let steps = Steps()
            let kind = CommandLine.arguments[1]

            @MainActor func verify() {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                func settle() {
                    for _ in 0..<5 {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                        window.layoutIfNeeded()
                    }
                }
                func images(_ view: UIView, inField: Bool) -> [UIImageView] {
                    let inside = inField || view is UISearchTextField
                    if let image = view as? UIImageView { return inside && image.image != nil ? [image] : [] }
                    return view.subviews.flatMap { images($0, inField: inside) }
                }
                func expect(_ width: Double) {
                    let found = images(window, inField: false)
                    precondition(found.count == 1, "images \(found.count)")
                    precondition(abs(Double(found[0].frame.width) - width) < 0.001, "magnifier \(found[0].frame)")
                }
                settle()
                steps.show!()
                settle()
                expect(62.0 / 3)
                steps.change!()
                settle()
                expect(kind.hasPrefix("bare") ? 62.0 / 3 : 61.0 / 3)
                print("magnifier verified")
                exit(0)
            }

            struct Tint: View {
                @Environment(\.depth) var depth
                var body: some View { Text("Pin \(depth)") }
            }

            struct Shelf: View {
                @State var loaded = false
                @State var mark = 0
                @State var shade = 0
                @State var query = ""
                var body: some View {
                    let _ = (steps.show = { loaded = true })
                    let _ = {
                        if kind.hasSuffix("toolbarState") { steps.change = { mark = 1 } }
                        if kind.hasSuffix("rowState") { steps.change = { shade = 1 } }
                    }()
                    NavigationStack {
                        content
                            .toolbar {
                                ToolbarItem {
                                    if !kind.hasPrefix("bare") {
                                        Button(action: {}, label: { if mark == 0 { Tint() } else { Text("Done") } })
                                    }
                                }
                            }
                            .navigationTitle("Shelf")
                    }
                }
                @ViewBuilder var content: some View {
                    if loaded {
                        List {
                            ForEach(0..<3, id: \.self) { _ in
                                (shade == 0 ? Color.clear : Color.red).frame(height: 60)
                            }
                        }
                        .searchable(text: $query)
                    } else {
                        ProgressView()
                    }
                }
            }

            struct Outside: View {
                @State var depth = 0
                var body: some View {
                    let _ = { if kind.hasSuffix("environment") { steps.change = { depth = 1 } } }()
                    Shelf().environment(\.depth, depth)
                }
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let _ = RunLoop.main.perform { MainActor.assumeIsolated { verify() } }
                        Outside()
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-change-beside-button", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["environment", "toolbarState", "rowState", "bare-environment", "bare-rowState"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(kind): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(kind): \(ran.everything)")
            XCTAssertEqual(ran.output, "magnifier verified\n", kind)
        }
    }

    // A button that is on the screen before the searchable list, or comes in the same update, is
    // no arrival under the field: the larger image stays until rows reach an empty list.
    func testSceneSearchMagnifierKeepsSizeForButtonBeforeList() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import Foundation

            @MainActor final class Steps {
                var show: ((_ rows: Int?, _ button: Bool) -> Void)?
                var seen: Set<String> = []
            }

            @MainActor let steps = Steps()

            @MainActor func verify(_ kind: String) {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                func wait(_ event: String) {
                    let limit = Date().addingTimeInterval(3)
                    while !steps.seen.contains(event) && Date() < limit {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.01))
                        window.layoutIfNeeded()
                    }
                    precondition(steps.seen.contains(event), "no \(event)")
                    for _ in 0..<3 {
                        RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                        window.layoutIfNeeded()
                    }
                }
                func images(_ view: UIView, inField: Bool) -> [UIImageView] {
                    let inside = inField || view is UISearchTextField
                    if let image = view as? UIImageView { return inside && image.image != nil ? [image] : [] }
                    return view.subviews.flatMap { images($0, inField: inside) }
                }
                func expect(_ width: Double) {
                    let found = images(window, inField: false)
                    precondition(found.count == 1, "images \(found.count)")
                    precondition(abs(Double(found[0].frame.width) - width) < 0.001, "magnifier \(found[0].frame)")
                }
                wait("screen")
                switch kind {
                case "seen":
                    steps.show!(nil, true)
                    wait("button")
                    precondition(!steps.seen.contains("list"), "list before button")
                    steps.show!(3, true)
                    wait("rows")
                    wait("list")
                    expect(62.0 / 3)
                case "together":
                    steps.show!(3, true)
                    wait("button")
                    wait("rows")
                    wait("list")
                    expect(62.0 / 3)
                case "togetherEmpty":
                    steps.show!(0, true)
                    wait("button")
                    wait("list")
                    expect(62.0 / 3)
                    steps.show!(3, true)
                    wait("rows")
                    expect(61.0 / 3)
                default:
                    preconditionFailure(kind)
                }
                print("magnifier verified")
                exit(0)
            }

            struct Shelf: View {
                @State var rows: Int?
                @State var button = false
                @State var query = ""
                var body: some View {
                    let _ = (steps.show = { rows = $0; button = $1 })
                    NavigationStack {
                        content
                            .toolbar {
                                ToolbarItem {
                                    if button {
                                        Button(action: {}, label: { Text("Add").onAppear { steps.seen.insert("button") } })
                                    }
                                }
                            }
                            .navigationTitle("Shelf")
                    }
                }
                @ViewBuilder var content: some View {
                    if let rows {
                        List {
                            ForEach(0..<rows, id: \.self) { _ in
                                Color.clear.frame(height: 60).onAppear { steps.seen.insert("rows") }
                            }
                        }
                        .onAppear { steps.seen.insert("list") }
                        .searchable(text: $query)
                    } else {
                        ProgressView().onAppear { steps.seen.insert("screen") }
                    }
                }
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let kind = CommandLine.arguments[1]
                        let _ = RunLoop.main.perform { MainActor.assumeIsolated { verify(kind) } }
                        Shelf()
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-button-before-list", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["seen", "together", "togetherEmpty"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, "\(kind): \(ran.everything)")
            XCTAssertFalse(ran.signalled, "\(kind): \(ran.everything)")
            XCTAssertEqual(ran.output, "magnifier verified\n", kind)
        }
    }

    func testSceneNavigationLargeTitleRendersInsideLabel() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import Foundation

            @MainActor func verify() {
                let scene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                let window = scene.keyWindow!
                window.layoutIfNeeded()
                func labels(_ view: UIView) -> [UILabel] {
                    guard !view.isHidden, view.alpha > 0 else { return [] }
                    return (view as? UILabel).map { [$0] } ?? view.subviews.flatMap(labels)
                }
                let titles = labels(window).filter { $0.text == "Journal" && $0.font.pointSize == 34 }
                precondition(titles.count == 1)
                let frame = titles[0].convert(titles[0].bounds, to: window)
                precondition(!frame.isEmpty && window.bounds.contains(frame))
                let scale = window.screen.scale
                let width = Int(ceil(window.bounds.width * scale))
                let height = Int(ceil(window.bounds.height * scale))
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                        bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: CGFloat(height))
                context.scaleBy(x: scale, y: -scale)
                window.layer.render(in: context)
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                precondition(UIColor.label.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light))
                    .getRed(&r, green: &g, blue: &b, alpha: &a))
                let ink = [r, g, b, a].map { UInt8(($0 * 255).rounded()) }
                var inside = 0
                var outside = 0
                var backgroundInside = 0
                for y in 0..<height {
                    let py = (CGFloat(y) + 0.5) / scale
                    guard py >= frame.minY - 2 && py < frame.maxY + 2 else { continue }
                    for x in 0..<width {
                        let px = (CGFloat(x) + 0.5) / scale
                        let i = y * context.bytesPerRow + x * 4
                        let matches = (0..<4).allSatisfy { bytes[i + $0] == ink[$0] }
                        if frame.contains(CGPoint(x: px, y: py)) {
                            if matches { inside += 1 } else { backgroundInside += 1 }
                        } else if matches { outside += 1 }
                    }
                }
                precondition(inside > 20 && backgroundInside > 20 && outside == 0,
                             "title pixels: inside \(inside), outside \(outside), background \(backgroundInside), frame \(frame)")
                // Only navigation title owners supply a drawing color.
                let plainLabel = UILabel(frame: CGRect(x: 0, y: 0, width: 100, height: 34))
                plainLabel.text = "Ordinary"
                plainLabel.layoutIfNeeded()
                precondition(plainLabel.layer.contents == nil)

                let bar = UINavigationBar(frame: CGRect(x: 0, y: 0, width: 402, height: 54))
                let previous = UINavigationItem(title: "Previous")
                previous.backButtonTitle = "Return"
                bar.setItems([previous, UINavigationItem(title: "Detail")], animated: false)
                bar.layoutIfNeeded()
                let barLabels = labels(bar)
                let back = barLabels.filter { $0.text == "Return" }
                let detail = barLabels.filter { $0.text == "Detail" }
                precondition(back.count == 1 && back[0].layer.contents == nil)
                precondition(detail.count == 1 && detail[0].layer.contents is CGImage)
                print("large title verified")
                exit(0)
            }

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let _ = RunLoop.main.perform { MainActor.assumeIsolated { verify() } }
                        NavigationStack {
                            if CommandLine.arguments[1] == "list" {
                                List { Color.clear.frame(height: 44) }.navigationTitle("Journal")
                            } else {
                                Color.clear.navigationTitle("Journal")
                            }
                        }
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-large-title", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for kind in ["list", "plain"] {
            let ran = try execute(["/usr/bin/env",
                                   "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                   "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                   compiled.program.path, kind], seconds: hungProgramSeconds)
            XCTAssertEqual(ran.status, 0, ran.everything)
            XCTAssertFalse(ran.signalled, ran.everything)
            XCTAssertEqual(ran.output, "large title verified\n")
        }
    }

    func testAppMainWithoutAdaptorCreatesSceneWindow() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import Foundation

            @main @MainActor struct Demo: App {
                var body: some Scene {
                    WindowGroup {
                        let _ = RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                let app = UIApplication.shared
                                precondition(app.connectedScenes.count == 1 && app.applicationState == .active)
                                let scene = app.connectedScenes.first as! UIWindowScene
                                precondition(scene.windows.count == 1)
                                let window = scene.keyWindow!
                                precondition(window.windowScene === scene && !window.isHidden)
                                precondition(window.rootViewController is UIHostingController<EmptyView>)
                                precondition(window.frame == UIScreen.main.bounds && window.subviews.count == 1)
                                print("SwiftUI window verified")
                                exit(0)
                            }
                        }
                        EmptyView()
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-window", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "SwiftUI window verified\n")
    }

    func testAppMainDeliversCallbacksWithHostingWindow() throws {
        let build = try ModuleBuild.made()
        let flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        let source = #"""
            import SwiftUI
            import Foundation

            @MainActor enum Trace {
                static var events: [String] = []
                static var delegate: AppDelegate?
            }

            final class AppDelegate: NSObject, UIApplicationDelegate {
                override init() {
                    super.init()
                    MainActor.assumeIsolated { Trace.events.append("delegate") }
                }
                func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(app === UIApplication.shared && app.delegate === self && options == nil)
                    precondition(Trace.delegate === self)
                    Trace.events.append("will")
                    return true
                }
                func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(options == nil)
                    Trace.events.append("did")
                    return true
                }
                func application(_ app: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
                    Trace.events.append("configure")
                    let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
                    configuration.delegateClass = SceneDelegate.self
                    return configuration
                }
                func applicationDidBecomeActive(_ app: UIApplication) { preconditionFailure("Unexpected application callback") }
            }

            final class SceneDelegate: NSObject, UIWindowSceneDelegate {
                var window: UIWindow?
                override init() {
                    super.init()
                    MainActor.assumeIsolated { Trace.events.append("sceneDelegate") }
                }
                func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
                    precondition(scene.delegate === self && session.scene !== scene)
                    let windowScene = scene as! UIWindowScene
                    precondition(windowScene.windows.count == 1)
                    precondition(windowScene.windows.first === window)
                    precondition(window?.rootViewController is UIHostingController<EmptyView>)
                    precondition(window?.frame == UIScreen.main.bounds)
                    Trace.events.append("connect")
                }
                func sceneWillEnterForeground(_ scene: UIScene) { Trace.events.append("foreground") }
                func sceneDidBecomeActive(_ scene: UIScene) {
                    precondition(window?.isKeyWindow == true && window?.isHidden == false)
                    precondition(scene.session.scene === scene)
                    precondition(UIApplication.shared.applicationState == .inactive)
                    Trace.events.append("active")
                    precondition(Trace.events == ["app", "delegate", "will", "did", "configure", "sceneDelegate", "body", "content", "connect", "foreground", "active"])
                    print("SwiftUI launch verified")
                    exit(0)
                }
            }

            @main @MainActor struct Demo: App {
                @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
                init() {
                    Trace.events.append("app")
                    Trace.delegate = delegate
                }
                var body: some Scene {
                    let _ = Trace.events.append("body")
                    Group {
                        WindowGroup {
                            let _ = Trace.events.append("content")
                            EmptyView()
                        }
                        WindowGroup { Color.clear }
                    }
                }
            }
            """#
        let compiled = try build.compile(source, name: "swiftui-launch", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "SwiftUI launch verified\n")
    }
}

final class UIKitSceneLifecycleTests: XCTestCase {
    func testSceneLaunchAndInterruption() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import Foundation
            import UIKit

            @MainActor final class Trace {
                static var events: [String] = []
            }

            @main final class AppDelegate: UIResponder, UIApplicationDelegate {
                override init() {
                    super.init()
                    Trace.events.append("appDelegate")
                    for name in [UIApplication.didFinishLaunchingNotification, UIScene.willConnectNotification,
                                 UIScene.willEnterForegroundNotification, UIScene.didActivateNotification,
                                 UIApplication.didBecomeActiveNotification, UIScene.willDeactivateNotification,
                                 UIApplication.willResignActiveNotification] {
                        NotificationCenter.default.addObserver(self, selector: #selector(note(_:)), name: name, object: nil)
                    }
                }

                @objc private func note(_ notification: Notification) {
                    if notification.name.rawValue.hasPrefix("UIScene") {
                        precondition(notification.object as? UIScene === UIApplication.shared.connectedScenes.first)
                    } else {
                        precondition(notification.object as? UIApplication === UIApplication.shared)
                    }
                    if let scene = UIApplication.shared.connectedScenes.first {
                        let application = UIApplication.shared.applicationState
                        switch notification.name {
                        case UIScene.willConnectNotification:
                            precondition(scene.session.scene !== scene)
                        case UIScene.willDeactivateNotification:
                            precondition(scene.activationState == .foregroundActive && application == .active)
                        case UIApplication.willResignActiveNotification:
                            precondition(scene.activationState == .foregroundInactive && application == .active)
                        default:
                            break
                        }
                    }
                    Trace.events.append(notification.name.rawValue)
                }

                func application(_ app: UIApplication, willFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(app === UIApplication.shared && options == nil)
                    Trace.events.append("will")
                    return true
                }
                func application(_ app: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    precondition(options == nil)
                    Trace.events.append("did")
                    return true
                }
                func application(_ app: UIApplication, configurationForConnecting session: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
                    Trace.events.append("configure")
                    let configuration = UISceneConfiguration(name: nil, sessionRole: session.role)
                    configuration.delegateClass = SceneDelegate.self
                    return configuration
                }
                func applicationDidBecomeActive(_ app: UIApplication) {
                    preconditionFailure("Unexpected application callback")
                }
            }

            final class Controller: UIViewController {
                override func loadView() {
                    Trace.events.append("load")
                    super.loadView()
                }
                override func viewDidLoad() { Trace.events.append("didLoad") }
                override func viewWillAppear(_ animated: Bool) { Trace.events.append("willAppear") }
                override func viewIsAppearing(_ animated: Bool) { Trace.events.append("isAppearing") }
                override func viewWillLayoutSubviews() { Trace.events.append("willLayout") }
                override func viewDidLayoutSubviews() { Trace.events.append("didLayout") }
                override func viewDidAppear(_ animated: Bool) { Trace.events.append("didAppear") }
            }

            final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
                var window: UIWindow?
                override init() {
                    super.init()
                    Trace.events.append("delegate")
                }
                func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
                    precondition(scene.delegate === self && session.scene !== scene)
                    precondition(scene.activationState == .unattached)
                    precondition(UIApplication.shared.applicationState == .background)
                    precondition(UIApplication.shared.connectedScenes.contains(scene))
                    precondition(session.configuration.delegateClass == SceneDelegate.self)
                    Trace.events.append("connect")
                    window = UIWindow(windowScene: scene as! UIWindowScene)
                    window?.rootViewController = Controller()
                    window?.makeKeyAndVisible()
                    Trace.events.append("shown")
                }
                func sceneWillEnterForeground(_ scene: UIScene) {
                    precondition(scene.activationState == .unattached && scene.session.scene === scene)
                    precondition(UIApplication.shared.applicationState == .background)
                    Trace.events.append("foreground")
                }
                func sceneDidBecomeActive(_ scene: UIScene) {
                    precondition(scene.activationState == .foregroundActive)
                    precondition(UIApplication.shared.applicationState == .inactive)
                    Trace.events.append("active")
                    if Trace.events.filter({ $0 == "active" }).count == 1 {
                        RunLoop.main.perform {
                            MainActor.assumeIsolated {
                                UIApplication.shared.setSceneActive(false)
                                precondition(UIApplication.shared.applicationState == .inactive)
                                precondition(UIApplication.shared.connectedScenes.first?.activationState == .foregroundInactive)
                                UIApplication.shared.setSceneActive(true)
                                precondition(Trace.events == [
                                    "appDelegate", "will", "did", "UIApplicationDidFinishLaunchingNotification",
                                    "configure", "delegate", "connect", "load", "didLoad", "willAppear", "shown",
                                    "UISceneWillConnectNotification", "foreground", "UISceneWillEnterForegroundNotification",
                                    "isAppearing", "willLayout", "didLayout", "didAppear",
                                    "active", "UISceneDidActivateNotification", "UIApplicationDidBecomeActiveNotification",
                                    "resign", "UISceneWillDeactivateNotification", "UIApplicationWillResignActiveNotification",
                                    "active", "UISceneDidActivateNotification", "UIApplicationDidBecomeActiveNotification"
                                ])
                                print("scene verified")
                                exit(0)
                            }
                        }
                    }
                }
                func sceneWillResignActive(_ scene: UIScene) {
                    precondition(scene.activationState == .foregroundActive)
                    precondition(UIApplication.shared.applicationState == .active)
                    Trace.events.append("resign")
                }
            }
            """
        let compiled = try build.compile(source, name: "scene-launch", with: flags, parseAsLibrary: true)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
        XCTAssertEqual(ran.status, 0, ran.everything)
        XCTAssertFalse(ran.signalled, ran.everything)
        XCTAssertEqual(ran.output, "scene verified\n")
    }

    func testSceneConfigurationSelection() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-module-name", "SceneConfigurationFixture"]
        for manifest in [false, true] {
            for method in [false, true] {
                let configure = method ? """
                    func application(_ app: UIApplication, configurationForConnecting session: UISceneSession,
                                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
                        precondition(session.configuration.name == (hasManifest ? "First" : nil))
                        precondition(session.configuration.delegateClass == (hasManifest ? FirstScene.self : nil))
                        let result = UISceneConfiguration(name: hasManifest ? "Second" : nil, sessionRole: session.role)
                        precondition(result.delegateClass == (hasManifest ? SecondScene.self : nil))
                        result.delegateClass = SecondScene.self
                        return result
                    }
                    """ : ""
                let source = """
                    import UIKit

                    let hasManifest = \(manifest)
                    let hasMethod = \(method)

                    @main final class AppDelegate: UIResponder, UIApplicationDelegate {
                        \(configure)
                        func applicationDidBecomeActive(_ app: UIApplication) {
                            precondition(!hasManifest && !hasMethod)
                            let scene = app.connectedScenes.first!
                            precondition(scene.delegate == nil && scene.session.configuration.name == nil)
                            print("configuration verified")
                            exit(0)
                        }
                    }

                    final class FirstScene: UIResponder, UIWindowSceneDelegate {
                        func sceneDidBecomeActive(_ scene: UIScene) {
                            precondition(hasManifest && !hasMethod)
                            precondition(scene.session.configuration.name == "First")
                            precondition(scene.session.configuration.delegateClass == FirstScene.self)
                            precondition(scene.delegate === self)
                            print("configuration verified")
                            exit(0)
                        }
                    }

                    final class SecondScene: UIResponder, UIWindowSceneDelegate {
                        func sceneDidBecomeActive(_ scene: UIScene) {
                            precondition(hasMethod)
                            precondition(scene.session.configuration.name == (hasManifest ? "Second" : nil))
                            precondition(scene.session.configuration.delegateClass == SecondScene.self)
                            precondition(scene.delegate === self)
                            print("configuration verified")
                            exit(0)
                        }
                    }
                    """
                let compiled = try build.compile(source, name: "scene-config-\(manifest)-\(method)",
                                                 with: flags, parseAsLibrary: true)
                XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
                if manifest {
                    let configurations = [
                        ["UISceneConfigurationName": "First", "UISceneDelegateClassName": "SceneConfigurationFixture.FirstScene"],
                        ["UISceneConfigurationName": "Second", "UISceneDelegateClassName": "SceneConfigurationFixture.SecondScene"]
                    ]
                    let info = ["UIApplicationSceneManifest": [
                        "UISceneConfigurations": ["UIWindowSceneSessionRoleApplication": configurations]
                    ]]
                    let data = try PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
                    try data.write(to: compiled.program.deletingLastPathComponent().appendingPathComponent("Info.plist"))
                }
                let ran = try execute([compiled.program.path], seconds: hungProgramSeconds)
                XCTAssertEqual(ran.status, 0, ran.everything)
                XCTAssertFalse(ran.signalled, ran.everything)
                XCTAssertEqual(ran.output, "configuration verified\n")
            }
        }
    }
}

// Target-only touch delivery after TouchEvents.md D9–D45. These are not oracle results.
final class UIKitTouchDeliveryTests: XCTestCase {
    func testInjectedTapDelivery() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import UIKit

            final class Receiver: UIView {
                var phases: [UITouch.Phase] = []
                var expectedHit: UIView?
                var expectedPosition = CGPoint(x: 15, y: 15)
                var firstTouch: UITouch?
                var firstEvent: UIEvent?
                override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
                    precondition(touches.count == 1)
                    let touch = touches.first!
                    firstTouch = touch
                    firstEvent = event
                    phases.append(touch.phase)
                    precondition(touch.view === (expectedHit ?? self) && touch.window === window)
                    precondition(touch.type == .direct && touch.tapCount == 1)
                    precondition(touch.location(in: self) == CGPoint(x: expectedPosition.x - 10, y: expectedPosition.y - 10))
                    precondition(touch.previousLocation(in: nil) == expectedPosition)
                    precondition(event?.allTouches == touches && event?.touches(for: expectedHit ?? self) == touches)
                    precondition(event?.touches(for: window!) == touches && event?.type == .touches)
                }
                override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
                    precondition(touches.first === firstTouch && event === firstEvent)
                    phases.append(touches.first!.phase)
                }
                override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
                    phases.append(touches.first!.phase)
                }
            }
            @MainActor final class Action: NSObject {
                var count = 0
                var nextLocations: [CGPoint] = []
                @objc func tappedWithoutArgument() { count += 1 }
                @objc func tapped(_ recognizer: UITapGestureRecognizer) {
                    precondition(recognizer.state == .recognized)
                    let expected = nextLocations.isEmpty ? CGPoint(x: 15, y: 15) : nextLocations.removeFirst()
                    precondition(recognizer.location(in: nil) == expected)
                    count += 1
                }
            }
            final class App: UIApplication {
                var sends = 0
                override func sendEvent(_ event: UIEvent) {
                    sends += 1
                    super.sendEvent(event)
                }
            }
            final class Window: UIWindow {
                var sends = 0
                var hits = 0
                var windowPhases: [UITouch.Phase] = []
                override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
                    precondition(touches.first?.view === self)
                    windowPhases.append(.began)
                }
                override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
                    precondition(touches.first?.view === self)
                    windowPhases.append(.ended)
                }
                override func sendEvent(_ event: UIEvent) {
                    sends += 1
                    super.sendEvent(event)
                }
                override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
                    precondition(event != nil)
                    hits += 1
                    return super.hitTest(point, with: event)
                }
            }
            @MainActor final class RefusingDelegate: NSObject, UIGestureRecognizerDelegate {
                func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { false }
            }
            final class RemovingReceiver: UIView {
                override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
                    removeFromSuperview()
                }
            }
            @MainActor final class FailureDelegate: NSObject, UIGestureRecognizerDelegate {
                var requiresFailure = false
                var requiredToFailBy = false
                var requiresQueries = 0
                var requiredByQueries = 0
                func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRequireFailureOf other: UIGestureRecognizer) -> Bool {
                    requiresQueries += 1
                    return requiresFailure
                }
                func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
                    requiredByQueries += 1
                    return requiredToFailBy
                }
                func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { true }
            }
            @MainActor func verify() {
                let window = Window(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.isHidden = false
                let receiver = Receiver(frame: CGRect(x: 10, y: 10, width: 40, height: 40))
                window.addSubview(receiver)
                let front = Receiver(frame: receiver.frame)
                front.isHidden = true
                window.addSubview(front)
                let app = App()
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                precondition(app.sends == 2 && window.sends == 2 && window.hits > 0)
                app.injectTap(at: CGPoint(x: 90, y: 90), in: window)
                precondition(window.windowPhases == [.began, .ended])
                front.isHidden = false
                front.isUserInteractionEnabled = false
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                front.isUserInteractionEnabled = true
                front.alpha = 0
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                front.alpha = 1
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(front.phases == [.began, .ended] && receiver.phases.isEmpty)
                front.isHidden = true
                let inner = UIView(frame: receiver.bounds)
                receiver.addSubview(inner)
                receiver.expectedHit = inner
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                inner.removeFromSuperview()
                receiver.expectedHit = nil
                let action = Action()
                let rec = UITapGestureRecognizer(target: action, action: #selector(Action.tapped(_:)))
                rec.addTarget(action, action: #selector(Action.tapped(_:)))
                let secondAction = Action()
                rec.addTarget(secondAction, action: #selector(Action.tappedWithoutArgument))
                receiver.addGestureRecognizer(rec)
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .cancelled])
                // TouchEvents O3: the oracle records the action before the injected touch is over.
                precondition(action.count == 1 && secondAction.count == 1 && rec.state == .possible)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 1 && secondAction.count == 1 && rec.state == .possible)
                rec.cancelsTouchesInView = false
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 2)
                rec.isEnabled = false
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 2)
                rec.isEnabled = true
                let delegate = RefusingDelegate()
                rec.delegate = delegate
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .ended])
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 2)
                rec.delegate = nil
                rec.cancelsTouchesInView = true
                rec.delaysTouchesBegan = true
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases.isEmpty)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 3 && secondAction.count == 3)
                rec.delaysTouchesBegan = false
                receiver.addSubview(inner)
                receiver.expectedHit = inner
                receiver.phases = []
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(receiver.phases == [.began, .cancelled])
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 4 && secondAction.count == 4)

                // Two completed taps before the run loop turns each have their own action and location.
                let nextPoint = CGPoint(x: 16, y: 17)
                action.nextLocations = [CGPoint(x: 15, y: 15), nextPoint]
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                receiver.expectedPosition = nextPoint
                app.injectTap(at: nextPoint, in: window)
                receiver.expectedPosition = CGPoint(x: 15, y: 15)
                precondition(action.count == 6 && secondAction.count == 6 && action.nextLocations.isEmpty)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 6 && secondAction.count == 6 && action.nextLocations.isEmpty)
                precondition(rec.state == .possible && rec.numberOfTouches == 0)

                // D39: either delegate may impose the same failure dependency.
                let otherAction = Action()
                let other = UITapGestureRecognizer(target: otherAction, action: #selector(Action.tapped(_:)))
                receiver.addGestureRecognizer(other)
                let firstDelegate = FailureDelegate()
                let secondDelegate = FailureDelegate()
                rec.delegate = firstDelegate
                other.delegate = secondDelegate
                firstDelegate.requiresFailure = true
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 6 && otherAction.count == 1)
                firstDelegate.requiresFailure = false
                secondDelegate.requiredToFailBy = true
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 6 && otherAction.count == 2)
                secondDelegate.requiredToFailBy = false
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(action.count == 7 && otherAction.count == 3)
                precondition(firstDelegate.requiresQueries == 3 && secondDelegate.requiredByQueries == 3)
                precondition(secondDelegate.requiresQueries == 3 && firstDelegate.requiredByQueries == 3)

                // D35: a successful recognizer discards delayed touches even without cancellation.
                let delayedReceiver = Receiver(frame: receiver.frame)
                window.addSubview(delayedReceiver)
                let delayedAction = Action()
                let delayed = UITapGestureRecognizer(target: delayedAction, action: #selector(Action.tapped(_:)))
                delayed.delaysTouchesBegan = true
                delayed.cancelsTouchesInView = false
                delayedReceiver.addGestureRecognizer(delayed)
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(delayedReceiver.phases.isEmpty)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(delayedAction.count == 1 && delayedReceiver.phases.isEmpty)
                delayed.delegate = delegate
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                precondition(delayedReceiver.phases == [.began, .ended])
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(delayedAction.count == 1)

                // Target-only lifetime check: the hit view releases itself during began.
                delayed.delegate = nil
                delayed.delaysTouchesBegan = false
                weak var removedView: RemovingReceiver?
                weak var removedRecognizer: UITapGestureRecognizer?
                do {
                    let removing = RemovingReceiver(frame: delayedReceiver.bounds)
                    let childRecognizer = UITapGestureRecognizer()
                    childRecognizer.delegate = delegate
                    removing.addGestureRecognizer(childRecognizer)
                    delayedReceiver.addSubview(removing)
                    removedView = removing
                    removedRecognizer = childRecognizer
                }
                precondition(removedView != nil && removedRecognizer != nil)
                app.injectTap(at: CGPoint(x: 15, y: 15), in: window)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(delayedAction.count == 2 && delayed.state == .possible)
                precondition(delayed.numberOfTouches == 0 && delayed.location(in: nil) == .zero)
                precondition(removedView == nil && removedRecognizer == nil)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "injected-tap", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }
}

// Target-only back button delivery, documented in UINavigationController memo D26.
final class UIKitNavigationTests: XCTestCase {
    func testDeferredPopDisappearsBeforeJoiningAnotherNavigationStack() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import Foundation
            final class MovingController: UIViewController {
                var removalCompletions = 0
                var appearanceEvents: [String] = []
                override func viewWillAppear(_ animated: Bool) {
                    super.viewWillAppear(animated)
                    appearanceEvents.append("willAppear")
                }
                override func viewDidAppear(_ animated: Bool) {
                    super.viewDidAppear(animated)
                    appearanceEvents.append("didAppear")
                }
                override func viewWillDisappear(_ animated: Bool) {
                    super.viewWillDisappear(animated)
                    appearanceEvents.append("willDisappear")
                }
                override func viewDidDisappear(_ animated: Bool) {
                    super.viewDidDisappear(animated)
                    appearanceEvents.append("didDisappear")
                }
                override func didMove(toParent parent: UIViewController?) {
                    super.didMove(toParent: parent)
                    if parent == nil { removalCompletions += 1 }
                }
            }
            @MainActor func verify(destinationVisible: Bool) {
                let detail = MovingController()
                let first = UINavigationController(rootViewController: UIViewController())
                first.pushViewController(detail, animated: false)
                let second = UINavigationController(rootViewController: UIViewController())
                let host = UIViewController()
                func attach(_ navigation: UINavigationController) {
                    host.addChild(navigation)
                    host.view.addSubview(navigation.view)
                    navigation.didMove(toParent: host)
                }
                attach(first)
                if destinationVisible { attach(second) }
                let window = UIWindow(frame: UIScreen.main.bounds)
                defer { window.isHidden = true; window.rootViewController = nil }
                window.rootViewController = host
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                let initial = ["willAppear", "didAppear"]
                let disappeared = initial + ["willDisappear", "didDisappear"]
                precondition(detail.appearanceEvents == initial && detail.view.window === window)
                precondition((second.view.window === window) == destinationVisible)
                precondition(first.popViewController(animated: false) === detail)
                precondition(detail.parent == nil && detail.view.superview === first.view)
                let completions = detail.removalCompletions
                second.pushViewController(detail, animated: false)
                precondition(detail.parent === second && detail.view.superview === first.view)

                first.view.layoutIfNeeded()
                precondition(detail.parent === second && detail.view.superview == nil && detail.view.window == nil)
                precondition(detail.appearanceEvents == disappeared)
                precondition(detail.removalCompletions == completions)

                if !destinationVisible {
                    second.view.layoutIfNeeded()
                    precondition(detail.view.superview === second.view && detail.view.window == nil)
                    precondition(detail.appearanceEvents == disappeared)
                    attach(second)
                }
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(detail.parent === second && detail.view.superview === second.view && detail.view.window === window)
                precondition(detail.appearanceEvents == disappeared + initial)
                precondition(detail.removalCompletions == completions)
            }
            MainActor.assumeIsolated {
                verify(destinationVisible: false)
                verify(destinationVisible: true)
            }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-deferred-pop-to-stack", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testNavigationScrollableAxesAdjustsOnlyScrollableVerticalContent() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import Foundation
            @MainActor func verify(rootScroll: Bool) {
                let root = UIViewController()
                let scroll = UIScrollView(frame: UIScreen.main.bounds)
                if rootScroll { root.view = scroll }
                else { root.view.addSubview(scroll) }
                scroll.contentSize = CGSize(width: 100, height: 200)
                scroll.contentInsetAdjustmentBehavior = .scrollableAxes
                let navigation = UINavigationController(rootViewController: root)
                let window = UIWindow(frame: UIScreen.main.bounds)
                defer { window.isHidden = true; window.rootViewController = nil }
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(scroll.bounds.height > 200 && scroll.safeAreaInsets.top > 0 && scroll.safeAreaInsets.bottom > 0)
                precondition(scroll.adjustedContentInset.top == 0 && scroll.adjustedContentInset.bottom == 0)

                func verifyVerticalAdjustment() {
                    precondition(scroll.adjustedContentInset.top == scroll.safeAreaInsets.top)
                    precondition(scroll.adjustedContentInset.bottom == scroll.safeAreaInsets.bottom)
                }
                scroll.alwaysBounceVertical = true
                verifyVerticalAdjustment()
                scroll.alwaysBounceVertical = false
                scroll.contentSize.height = scroll.bounds.height + 1
                verifyVerticalAdjustment()
                scroll.contentSize.height = 200
                precondition(scroll.adjustedContentInset.top == 0 && scroll.adjustedContentInset.bottom == 0)
                scroll.contentInsetAdjustmentBehavior = .automatic
                verifyVerticalAdjustment()
            }
            MainActor.assumeIsolated {
                verify(rootScroll: true)
                verify(rootScroll: false)
            }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-scrollable-axes", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testIndicatorOfFittingContentTakesItsShareOfTheTrack() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit

            @MainActor func verify() {
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.isHidden = false
                defer { window.isHidden = true }
                let scroll = UIScrollView(frame: window.bounds)
                scroll.contentInsetAdjustmentBehavior = .always
                window.addSubview(scroll)
                window.layoutIfNeeded()

                func length() -> CGFloat {
                    let marks = scroll.subviews.filter { $0.frame.width == 3 }
                    precondition(marks.count == 1)
                    return marks[0].frame.height
                }
                func content(_ height: CGFloat) {
                    scroll.contentSize = CGSize(width: window.bounds.width, height: height)
                    scroll.setNeedsLayout()
                    scroll.layoutIfNeeded()
                }
                func scrollAndReturn() {
                    let rest = scroll.contentOffset
                    scroll.contentOffset.y = rest.y + 1
                    scroll.layoutIfNeeded()
                    scroll.contentOffset = rest
                    scroll.layoutIfNeeded()
                }
                let safe = window.safeAreaInsets
                let track = window.bounds.height - (max(62, safe.top) + 3) - 65
                func share(_ height: CGFloat) -> CGFloat {
                    min(track, height + safe.top + safe.bottom - (safe.top + 3) - 65)
                }

                scrollAndReturn()
                precondition(length() == 7)
                content(120)
                precondition(length() == 7, "content that fits leaves the frame")
                scrollAndReturn()
                precondition(length() == share(120), "a changed offset takes the content's share")
                content(3000)
                precondition(length() != share(120), "content that overflows updates at layout")
                content(150)
                precondition(length() == share(150), "content that stops overflowing updates at layout")
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "fitting-indicator", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testDeferredPopPreservesReparentedControllerAndView() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import Foundation
            final class MovingController: UIViewController {
                var removalCompletions = 0
                var appearanceEvents: [String] = []
                override func viewWillAppear(_ animated: Bool) {
                    super.viewWillAppear(animated)
                    appearanceEvents.append("willAppear")
                }
                override func viewDidAppear(_ animated: Bool) {
                    super.viewDidAppear(animated)
                    appearanceEvents.append("didAppear")
                }
                override func viewWillDisappear(_ animated: Bool) {
                    super.viewWillDisappear(animated)
                    appearanceEvents.append("willDisappear")
                }
                override func viewDidDisappear(_ animated: Bool) {
                    super.viewDidDisappear(animated)
                    appearanceEvents.append("didDisappear")
                }
                override func didMove(toParent parent: UIViewController?) {
                    super.didMove(toParent: parent)
                    if parent == nil { removalCompletions += 1 }
                }
            }
            @MainActor func verify() {
                let root = UIViewController()
                let top = MovingController()
                let navigation = UINavigationController(rootViewController: root)
                navigation.pushViewController(top, animated: false)
                let host = UIViewController()
                let container = UIViewController()
                host.addChild(navigation)
                host.view.addSubview(navigation.view)
                navigation.didMove(toParent: host)
                host.addChild(container)
                host.view.addSubview(container.view)
                container.didMove(toParent: host)

                let window = UIWindow(frame: UIScreen.main.bounds)
                defer { window.isHidden = true; window.rootViewController = nil }
                window.rootViewController = host
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(top.view.superview === navigation.view && top.view.window === window)
                precondition(top.appearanceEvents == ["willAppear", "didAppear"])
                precondition(navigation.popViewController(animated: false) === top)
                precondition(top.parent == nil && top.view.superview === navigation.view)
                let completions = top.removalCompletions
                container.addChild(top)
                container.view.addSubview(top.view)
                top.didMove(toParent: container)

                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(navigation.viewControllers == [root] && navigation.children == [root])
                precondition(root.view.superview === navigation.view)
                precondition(container.children == [top] && top.parent === container)
                precondition(top.view.superview === container.view && top.view.window === window)
                precondition(top.removalCompletions == completions)
                precondition(top.appearanceEvents == ["willAppear", "didAppear"])

                let child = MovingController()
                top.addChild(child)
                top.view.addSubview(child.view)
                child.didMove(toParent: top)
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(child.appearanceEvents == ["willAppear", "didAppear"])
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-deferred-pop-reparent", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testOffscreenNavigationRestoresRemovedAndReinsertedTopView() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import Foundation
            @MainActor func verify() {
                let a = UIViewController()
                let b = UIViewController()
                let navigation = UINavigationController(rootViewController: a)
                navigation.view.layoutIfNeeded()
                precondition(navigation.view.window == nil && a.view.superview === navigation.view)

                navigation.viewControllers = [b]
                precondition(a.parent == nil && a.view.superview == nil)
                navigation.viewControllers = [a]
                precondition(a.parent === navigation)
                navigation.view.layoutIfNeeded()
                precondition(a.view.superview === navigation.view && a.view.frame == navigation.view.bounds)

                navigation.pushViewController(b, animated: false)
                navigation.view.layoutIfNeeded()
                precondition(b.view.superview === navigation.view && a.view.superview == nil)
                precondition(navigation.popViewController(animated: false) === b)
                precondition(b.parent == nil && b.view.superview == nil)
                navigation.pushViewController(b, animated: false)
                precondition(b.parent === navigation)

                let window = UIWindow(frame: UIScreen.main.bounds)
                defer { window.isHidden = true; window.rootViewController = nil }
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(b.view.superview === navigation.view && b.view.window === window)
                precondition(b.view.frame == navigation.view.bounds && a.view.superview == nil)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-offscreen-reinsert", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testReentrantNavigationStackReplacementKeepsContainmentConsistent() throws {
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            import Foundation
            final class MovingController: UIViewController {
                var onMove: ((UIViewController?) -> Void)?
                var onAppearance: (() -> Void)?
                var onDisappearance: (() -> Void)?
                var willDisappearMoving: [Bool] = []
                var didDisappearMoving: [Bool] = []
                var removalCompletions = 0
                override func willMove(toParent parent: UIViewController?) {
                    super.willMove(toParent: parent)
                    let callback = onMove
                    onMove = nil
                    callback?(parent)
                }
                override func didMove(toParent parent: UIViewController?) {
                    super.didMove(toParent: parent)
                    if parent == nil { removalCompletions += 1 }
                }
                override func viewWillAppear(_ animated: Bool) {
                    super.viewWillAppear(animated)
                    let callback = onAppearance
                    onAppearance = nil
                    callback?()
                }
                override func viewWillDisappear(_ animated: Bool) {
                    super.viewWillDisappear(animated)
                    willDisappearMoving.append(isMovingFromParent)
                    let callback = onDisappearance
                    onDisappearance = nil
                    callback?()
                }
                override func viewDidDisappear(_ animated: Bool) {
                    super.viewDidDisappear(animated)
                    didDisappearMoving.append(isMovingFromParent)
                }
            }
            @MainActor func verifyNestedPop(fromOutgoing: Bool) {
                let a = UIViewController()
                let b = MovingController()
                let c = MovingController()
                let navigation = UINavigationController(rootViewController: a)
                navigation.viewControllers = [a, b, c]
                let window = UIWindow(frame: UIScreen.main.bounds)
                defer { window.isHidden = true; window.rootViewController = nil }
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                let nestedPop: () -> Void = {
                    precondition(navigation.popViewController(animated: false) === b)
                }
                if fromOutgoing { c.onDisappearance = nestedPop }
                else { b.onAppearance = nestedPop }
                precondition(navigation.popViewController(animated: false) === c)
                window.layoutIfNeeded()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(navigation.viewControllers == [a])
                precondition(navigation.children == [a])
                precondition(a.parent === navigation && b.parent == nil && c.parent == nil)
                precondition(a.view.superview != nil && b.viewIfLoaded?.superview == nil && c.viewIfLoaded?.superview == nil)
                precondition(b.willDisappearMoving == [true] && b.didDisappearMoving == [true])
                precondition(c.willDisappearMoving == [true] && c.didDisappearMoving == [true])
                precondition(b.removalCompletions == 1 && c.removalCompletions == 1)
            }
            @MainActor func verify() {
                let a = UIViewController()
                let b = MovingController()
                let c = UIViewController()
                let navigation = UINavigationController(rootViewController: a)
                b.onMove = { parent in
                    precondition(parent === navigation)
                    navigation.viewControllers = [a]
                }
                navigation.viewControllers = [a, b, c]
                precondition(navigation.viewControllers == [a])
                precondition(navigation.children == [a])
                precondition(a.parent === navigation && b.parent == nil && c.parent == nil)

                navigation.viewControllers = [a, b, c]
                b.onMove = { parent in
                    precondition(parent == nil)
                    navigation.viewControllers = [a, b]
                }
                navigation.viewControllers = [a]
                precondition(navigation.viewControllers == [a, b])
                precondition(navigation.children == [a, b])
                precondition(a.parent === navigation && b.parent === navigation && c.parent == nil)
                verifyNestedPop(fromOutgoing: false)
                verifyNestedPop(fromOutgoing: true)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-reentrant-stack", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testBackButtonTapPopsTopController() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
            import UIKit
            import Foundation
            @MainActor func verify() {
                let root = UIViewController()
                let top = UIViewController()
                let navigation = UINavigationController(rootViewController: root)
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                navigation.pushViewController(top, animated: false)
                window.layoutIfNeeded()
                precondition(navigation.topViewController === top)
                let bar = navigation.navigationBar
                let point = bar.convert(CGPoint(x: 38, y: 22), to: window)
                UIApplication.shared.injectTap(at: point, in: window)
                RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.01))
                precondition(navigation.topViewController === root)
                precondition(navigation.viewControllers.count == 1)
                precondition(top.parent == nil)
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "navigation-back-tap", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testNavigationBackButtonHasTheRecordedImageViews() throws {
        let build = try ModuleBuild.made()
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = #"""
            import UIKit
            import CoreGraphics
            import Foundation

            @MainActor func images(_ view: UIView) -> [UIImageView] {
                (view as? UIImageView).map { [$0] } ?? view.subviews.flatMap(images)
            }
            @MainActor func near(_ a: CGRect, _ x: CGFloat, _ y: CGFloat, _ w: CGFloat, _ h: CGFloat) -> Bool {
                abs(a.minX - x) < 0.001 && abs(a.minY - y) < 0.001 && abs(a.width - w) < 0.001 && abs(a.height - h) < 0.001
            }
            /// The red, green, blue and alpha of one pixel of the view's rendering, in points from its top left.
            @MainActor func pixel(_ view: UIView, _ x: CGFloat, _ y: CGFloat) -> [UInt8] {
                let width = Int((view.bounds.width * 3).rounded()), height = Int((view.bounds.height * 3).rounded())
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                    bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.translateBy(x: 0, y: CGFloat(height))
                context.scaleBy(x: 3, y: -3)
                view.layer.render(in: context)
                let offset = (Int(y * 3) * width + Int(x * 3)) * 4
                return (0..<4).map { context.data!.load(fromByteOffset: offset + $0, as: UInt8.self) }
            }
            @MainActor func verify(title: String?, large: Bool) {
                let below = UIViewController()
                below.title = title
                let above = UIViewController()
                above.title = title.map { $0 + " detail" }
                let navigation = UINavigationController(rootViewController: below)
                navigation.navigationBar.prefersLargeTitles = large
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                let bar = navigation.navigationBar
                window.layoutIfNeeded()
                precondition(images(bar).isEmpty)
                navigation.pushViewController(above, animated: false)
                window.layoutIfNeeded()
                let found = images(bar)
                precondition(found.count == 2)
                let unseen = found[0], shown = found[1]
                precondition(near(unseen.frame, 0, 25.0 / 3, 59.0 / 3, 28) && unseen.tintColor == .white)
                precondition(unseen.superview!.isHidden && !unseen.isHidden)
                let edge = unseen.superview!.subviews[1]
                precondition(type(of: edge) == UIView.self && near(edge.frame, 44, 0, 0, 44))
                precondition(near(shown.frame, 41.0 / 3, 0, 49.0 / 3, 23))
                precondition(near(shown.superview!.frame, 0, 32.0 / 3, 44, 23) && !shown.superview!.isHidden)
                let button = shown.superview!.superview!.superview!
                precondition(near(button.frame, 16, 0, 44, 44))
                precondition(bar.hitTest(CGPoint(x: 38, y: 22), with: nil) === button)

                // In the light style the chevron points to the leading edge and has the recorded dark color
                // (SwiftUI/SystemFont/return_mark_ink_tinted), whatever tint the image view reports.
                @MainActor func isRecorded(_ tip: [UInt8]) -> Bool {
                    zip(tip, [25, 25, 29, 255]).allSatisfy { abs(Int($0) - $1) <= 1 }
                }
                for color in [UIColor.red, UIColor.green] {
                    bar.tintColor = color
                    window.layoutIfNeeded()
                    let tip = pixel(shown, 2, 11.5), outside = pixel(shown, 14, 11.5)
                    precondition(shown.tintColor == color)
                    precondition(isRecorded(tip), "\(tip)")
                    precondition(outside[3] == 0, "\(outside)")
                }
                bar.tintColor = nil

                // The dark style, which is not observed, paints the inherited tint.
                window.overrideUserInterfaceStyle = .dark
                for (color, channel) in [(UIColor.red, 0), (UIColor.green, 1)] {
                    bar.tintColor = color
                    window.layoutIfNeeded()
                    let tip = pixel(shown, 2, 11.5), outside = pixel(shown, 14, 11.5)
                    precondition(tip[channel] > 200 && tip[1 - channel] < 60 && tip[3] == 255, "\(tip)")
                    precondition(outside[3] == 0, "\(outside)")
                }

                // A tint that changed while the indicator was away is painted on its return.
                @MainActor func shownTip() -> [UInt8] {
                    window.layoutIfNeeded()
                    return pixel(images(bar)[1], 2, 11.5)
                }
                @MainActor func isDefault(_ tip: [UInt8]) -> Bool { tip[0] < 60 && tip[2] > 200 && tip[3] == 255 }
                bar.tintColor = .red
                precondition(shownTip()[0] > 200)
                navigation.popViewController(animated: false)
                window.layoutIfNeeded()
                bar.tintColor = nil
                navigation.pushViewController(above, animated: false)
                precondition(isDefault(shownTip()), "\(shownTip())")
                bar.tintColor = .red
                precondition(shownTip()[0] > 200)
                below.navigationItem.backButtonTitle = "Up"
                window.layoutIfNeeded()
                bar.tintColor = nil
                below.navigationItem.backButtonTitle = nil
                precondition(isDefault(shownTip()), "\(shownTip())")
                // The same when an ancestor left the window and came back.
                window.tintColor = .red
                precondition(shownTip()[0] > 200)
                window.rootViewController = nil
                window.tintColor = nil
                window.rootViewController = navigation
                precondition(isDefault(shownTip()), "\(shownTip())")

                // The return to the light style paints the recorded color again.
                window.overrideUserInterfaceStyle = .unspecified
                precondition(isRecorded(shownTip()), "\(shownTip())")

                above.navigationItem.hidesBackButton = true
                window.layoutIfNeeded()
                precondition(images(bar).isEmpty)
                above.navigationItem.hidesBackButton = false
                window.layoutIfNeeded()
                precondition(images(bar).count == 2)
                // Beside a back title the indicator's place is not recorded.
                below.navigationItem.backButtonTitle = "Up"
                window.layoutIfNeeded()
                precondition(images(bar).isEmpty)
                below.navigationItem.backButtonDisplayMode = .minimal
                window.layoutIfNeeded()
                precondition(images(bar).count == 2)
                navigation.popViewController(animated: false)
                window.layoutIfNeeded()
                precondition(images(bar).isEmpty)
            }
            MainActor.assumeIsolated {
                verify(title: "Shelf", large: false)
                verify(title: nil, large: false)
                verify(title: "Shelf", large: true)
            }
            """#
        let (compiled, program) = try build.compile(source, name: "navigation-back-indicator", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
            "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
            "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
            program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // The ground beside a shape on a bar's material: darker than far from it, fading with the
    // distance, darker below than above, and not cut at the bar's edge; a white rim inside.
    func testBarShapesCastAShadowAndHaveARim() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import Foundation

            @MainActor func views(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap(views) }
            @MainActor func settle(_ window: UIWindow) {
                for _ in 0..<5 {
                    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                    window.layoutIfNeeded()
                }
            }
            // The red component of the window's drawing at three pixels per point; reads in points.
            @MainActor func canvas(_ window: UIWindow) -> (CGFloat, CGFloat) -> Int {
                let format = UIGraphicsImageRendererFormat()
                format.scale = 3
                format.preferredRange = .standard
                let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
                    precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
                }.cgImage!
                let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                        bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                return { x, y in
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    return Int(bytes[Int(y * 3) * context.bytesPerRow + Int(x * 3) * 4])
                }
            }
            // `shape` in the window over a ground that is even far from it; `bar` is its bar's edge.
            @MainActor func verify(_ name: String, _ window: UIWindow, shape: CGRect) {
                let pixel = canvas(window)
                let y = shape.midY, far = pixel(shape.minX - 120, y)
                let beside = [3, 14, 26].map { far - pixel(shape.minX - CGFloat($0), y) }
                precondition(beside[0] >= 4 && beside[0] <= 10 && beside[0] > beside[1] && beside[1] > beside[2]
                             && beside[2] > 0, "\(name) beside \(beside)")
                // Past the edge of the bar's 54 points of items, over the ground in the same row.
                let past = [11, 22].map { pixel(shape.minX - 120, shape.maxY + CGFloat($0))
                    - pixel(shape.midX, shape.maxY + CGFloat($0)) }
                precondition(past[0] >= 4 && past[0] > past[1] && past[1] > 0, "\(name) past the bar \(past)")
                let above = far - pixel(shape.midX, shape.minY - 4)
                let below = far - pixel(shape.midX, shape.maxY + 4)
                precondition(above > 0 && below > above + 2, "\(name) above \(above) below \(below)")
                let rim = pixel(shape.minX + 0.34, y), inside = pixel(shape.minX + 4, y)
                precondition(rim == 255 && inside == 251, "\(name) rim \(rim) inside \(inside)")
            }

            @MainActor func verifyBack() {
                let below = UIViewController()
                let above = UIViewController()
                for controller in [below, above] {
                    controller.view.backgroundColor = UIColor(red: 0.8, green: 0.8, blue: 0.8, alpha: 1)
                }
                let navigation = UINavigationController(rootViewController: below)
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                navigation.pushViewController(above, animated: false)
                settle(window)
                let bar = navigation.navigationBar
                let frame = bar.convert(bar.bounds, to: window)
                let circle = CGRect(x: frame.minX + 16, y: frame.minY, width: 44, height: 44)
                // The circle stands 16 points from the edge: its ground is read on its right.
                let pixel = canvas(window)
                let y = circle.midY, far = pixel(circle.maxX + 120, y)
                let beside = [3, 14, 26].map { far - pixel(circle.maxX + CGFloat($0), y) }
                precondition(beside[0] >= 4 && beside[0] > beside[1] && beside[1] > beside[2] && beside[2] > 0,
                             "back beside \(beside)")
                precondition(frame.height == 54, "back bar \(frame)")
                let past = [frame.maxY + 1, frame.maxY + 12].map { far - pixel(circle.midX, $0) }
                precondition(past[0] >= 4 && past[0] > past[1] && past[1] > 0, "back past the bar \(past)")
                precondition(pixel(circle.maxX - 0.34, y) == 255, "back rim")
            }

            struct Listed: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Shelve") }) } }
                    }
                }
            }

            struct Sheeted: View {
                var body: some View { Color.clear.sheet(isPresented: .constant(true)) { Listed() } }
            }

            @MainActor func verifyText<V: View>(_ name: String, _ root: V) {
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: root)
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                settle(window)
                let shape = views(window).first {
                    String(describing: type(of: $0)).contains("NavigationButtonShapeView")
                }!
                verify(name, window, shape: shape.convert(shape.bounds, to: window))
            }

            MainActor.assumeIsolated {
                verifyBack()
                verifyText("screen", Listed())
                verifyText("sheet", Sheeted())
            }
            """#
        let (compiled, program) = try build.compile(source, name: "bar-shadows", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
            "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
            "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
            program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testNavigationBackButtonAndSheetTextButtonHaveTheShapeBehindThem() throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = #"""
            import SwiftUI
            import UIKit
            import CoreGraphics
            import CoreText
            import Foundation

            let fill = [251, 251, 255]
            func near(_ a: [Int], _ b: [Int]) -> Bool { zip(a, b).allSatisfy { abs($0 - $1) <= 1 } }
            @MainActor func views(_ view: UIView) -> [UIView] { [view] + view.subviews.flatMap(views) }
            @MainActor func settle(_ window: UIWindow) {
                for _ in 0..<5 {
                    RunLoop.main.run(until: Date().addingTimeInterval(0.05))
                    window.layoutIfNeeded()
                }
            }
            // The window's drawing at three pixels per point; reads in points.
            @MainActor func canvas(_ window: UIWindow) -> (Double, Double) -> [Int] {
                let format = UIGraphicsImageRendererFormat()
                format.scale = 3
                format.preferredRange = .standard
                let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
                    precondition(window.drawHierarchy(in: window.bounds, afterScreenUpdates: true))
                }.cgImage!
                let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                        bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                return { x, y in
                    let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                    let offset = Int(y * 3) * context.bytesPerRow + Int(x * 3) * 4
                    return (0..<3).map { Int(bytes[offset + $0]) }
                }
            }

            @MainActor func verifyBack() {
                let below = UIViewController()
                let above = UIViewController()
                for controller in [below, above] { controller.view.backgroundColor = .red }
                let navigation = UINavigationController(rootViewController: below)
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = navigation
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                navigation.pushViewController(above, animated: false)
                settle(window)
                let bar = navigation.navigationBar
                let origin = bar.convert(CGPoint(x: 16, y: 0), to: window)
                // Inside the circle of radius 22 at its four ends and on a diagonal, clear of the mark.
                let inside: [(Double, Double)] = [(2, 22), (42, 22), (22, 2), (22, 42), (8, 8), (36, 36)]
                // The corners of the square around it, and past each side.
                let outside: [(Double, Double)] = [(3, 3), (41, 3), (3, 41), (41, 41), (-2, 22), (46, 22), (22, 46)]
                @MainActor func filled(_ points: [(Double, Double)]) -> [Bool] {
                    let pixel = canvas(window)
                    return points.map { near(pixel(Double(origin.x) + $0.0, Double(origin.y) + $0.1), fill) }
                }
                precondition(filled(inside).allSatisfy { $0 }, "inside \(filled(inside))")
                precondition(filled(outside).allSatisfy { !$0 }, "outside \(filled(outside))")
                let mark = views(bar).compactMap { $0 as? UIImageView }.last!
                precondition(abs(mark.frame.width - 49.0 / 3) < 0.001 && mark.frame.height == 23)

                window.overrideUserInterfaceStyle = .dark
                settle(window)
                precondition(filled(inside).allSatisfy { !$0 }, "dark")
                window.overrideUserInterfaceStyle = .light
                settle(window)
                precondition(filled(inside).allSatisfy { $0 }, "light again")

                below.navigationItem.backButtonTitle = "Up"
                settle(window)
                precondition(filled(inside).allSatisfy { !$0 }, "beside a title")
                below.navigationItem.backButtonTitle = nil
                above.navigationItem.hidesBackButton = true
                settle(window)
                precondition(filled(inside).allSatisfy { !$0 }, "hidden")
            }

            struct Shelf: View {
                var body: some View {
                    Color.clear.sheet(isPresented: .constant(true)) {
                        NavigationStack {
                            List { Color.clear.frame(height: 44) }
                                .navigationTitle(" ")
                                .toolbar { ToolbarItem { Button(action: {}, label: { Text("Shut") }) } }
                        }
                    }
                }
            }

            @MainActor func shapeViews(_ window: UIWindow) -> [CGRect] {
                views(window).filter { String(describing: type(of: $0)).contains("NavigationButtonShapeView") }
                    .map { $0.convert($0.bounds, to: window) }
            }

            struct Pair: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Shelve") }) } }
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Gather") }) } }
                    }
                }
            }

            struct Block: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar {
                                ToolbarItem { Button(action: {}, label: { Color(UIColor.red).frame(width: 60, height: 20) }) }
                            }
                    }
                }
            }

            struct Padded: ViewModifier {
                func body(content: Content) -> some View { content.padding(4) }
            }

            struct Wrapped: View {
                var body: some View { Button(action: {}, label: { Text("Gather") }) }
            }

            // Buttons behind modifiers, a modifier's body and a view of their own.
            struct Dressed: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem {
                                Button(action: {}, label: { Text("Shelve") }).opacity(1).modifier(Padded())
                            } }
                            .toolbar { ToolbarItem { Wrapped().background(Color.clear) } }
                    }
                }
            }

            struct DimmedShelf: View {
                var body: some View {
                    Color.clear.sheet(isPresented: .constant(true)) {
                        NavigationStack {
                            List { Color.clear.frame(height: 44) }
                                .navigationTitle(" ")
                                .toolbar { ToolbarItem { Button(action: {}, label: { Text("Shut") }).disabled(true) } }
                        }
                    }
                }
            }

            struct Beside: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem {
                                HStack {
                                    Button(action: {}, label: { Text("Shut") })
                                    Color(UIColor.red).frame(width: 20, height: 20)
                                }
                            } }
                    }
                }
            }

            struct Bare: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Color(UIColor.red).frame(width: 60, height: 20) } }
                    }
                }
            }

            // Items that are no buttons, or not only a button: a view, a link, and an image.
            struct Linked: View {
                var body: some View {
                    let face = Font.custom("LiberationSans", fixedSize: 17)
                    return NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Text("Status").font(face) } }
                            .toolbar { ToolbarItem { NavigationLink(destination: Color.clear) { Text("Cancel").font(face) } } }
                    }
                }
            }

            struct Pictured: View {
                var body: some View {
                    let image = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 20)).image { context in
                        UIColor.red.setFill()
                        context.fill(CGRect(x: 0, y: 0, width: 30, height: 20))
                    }
                    return NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Button(action: {}, label: { Image(uiImage: image).background(Color.clear) }) } }
                    }
                }
            }

            struct Drawn: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Button(action: {}, label: {
                                Path(CGRect(x: 0, y: 0, width: 100, height: 20)).frame(width: 100, height: 20)
                            }) } }
                            .toolbar { ToolbarItem { Button(action: {}, label: {
                                HStack { Text("Shut"); Color(UIColor.red).frame(width: 20, height: 20) }
                            }) } }
                    }
                }
            }

            // Items that show nothing, beside one that does.
            struct Vanished: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Shelve") }) } }
                            .toolbar { ToolbarItem { Color(UIColor.red).frame(width: 20, height: 20).hidden().padding(4) } }
                            .toolbar { ToolbarItem { Button(action: {}, label: { Text("Gather") }).hidden() } }
                    }
                }
            }

            struct Unseen: View {
                var body: some View {
                    NavigationStack {
                        List { Color.clear.frame(height: 44) }
                            .navigationTitle(" ")
                            .toolbar { ToolbarItem { Color(UIColor.red).frame(width: 20, height: 20).hidden() } }
                            .toolbar { ToolbarItem { EmptyView() } }
                    }
                }
            }

            // One shape spans the items' views, `inset` points past the outer ones.
            @MainActor func verifyItems<V: View>(_ root: V, items count: Int, inset: Double) {
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: root)
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                settle(window)
                let items = views(window).filter { String(describing: type(of: $0)).contains("NavigationToolbarHostingView") }
                    .map { $0.convert($0.bounds, to: window) }
                precondition(items.count == count, "\(items)")
                let span = items.dropFirst().reduce(items[0]) { $0.union($1) }
                let shapes = shapeViews(window)
                precondition(shapes.count == 1 && abs(shapes[0].minX - (span.minX - inset)) < 0.001
                             && abs(shapes[0].maxX - (span.maxX + inset)) < 0.001
                             && shapes[0].height == 44, "shapes \(shapes) items \(items)")
                let shape = shapes[0]
                let pixel = canvas(window)
                let middle = Double(shape.midY)
                precondition(near(pixel(Double(shape.minX) + 3, middle), fill))
                precondition(near(pixel(Double(shape.maxX) - 3, middle), fill))
                precondition(near(pixel(Double(shape.midX), Double(shape.minY) + 3), fill))
                precondition(!near(pixel(Double(shape.minX) - 3, middle), fill))
                precondition(!near(pixel(Double(shape.maxX) + 3, middle), fill))
            }

            // A link and a text in one shape, as SwiftUI/Toolbars/shared_link_and_text_widths records
            // them: the text is whole, 4 points inside its end, and the link stands 11 inside, as a button.
            @MainActor func verifyLinked() {
                let file = URL(fileURLWithPath: ProcessInfo.processInfo.environment["NASHI_SYSTEM_FONT_REGULAR"]!)
                precondition(CTFontManagerRegisterFontsForURL(file as CFURL, .process, nil))
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: Linked())
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                settle(window)
                let items = views(window).filter { String(describing: type(of: $0)).contains("NavigationToolbarHostingView") }
                    .map { $0.convert($0.bounds, to: window) }.sorted { $0.minX < $1.minX }
                let recorded = [CGRect(x: 257.666667, y: 74.5, width: 53, height: 19),
                                CGRect(x: 333.666667, y: 74.5, width: 48.333333, height: 19)]
                precondition(items.count == 2 && zip(items, recorded).allSatisfy {
                    abs($0.minX - $1.minX) < 0.001 && abs($0.minY - $1.minY) < 0.001
                        && abs($0.width - $1.width) < 0.001 && abs($0.height - $1.height) < 0.001
                }, "\(items)")
                let shapes = shapeViews(window)
                precondition(shapes.count == 1 && abs(shapes[0].minX - (recorded[0].minX - 11)) < 0.001
                             && abs(shapes[0].maxX - 386) < 0.001 && shapes[0].height == 44, "shapes \(shapes)")
                let shape = shapes[0]
                let pixel = canvas(window)
                let middle = Double(shape.midY)
                precondition(near(pixel(Double(shape.minX) + 3, middle), fill))
                precondition(near(pixel(Double(shape.maxX) - 3, middle), fill))
                precondition(near(pixel(Double(shape.midX), Double(shape.minY) + 3), fill))
                precondition(!near(pixel(Double(shape.minX) - 3, middle), fill))
                precondition(!near(pixel(Double(shape.maxX) + 3, middle), fill))
            }

            @MainActor func verifySheet<V: View>(_ root: V) {
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.rootViewController = UIHostingController(rootView: root)
                window.makeKeyAndVisible()
                defer { window.isHidden = true; window.rootViewController = nil }
                settle(window)
                // The item's view holds the button's text, 16 points inside each end of the shape.
                let items = views(window).filter { String(describing: type(of: $0)).contains("NavigationToolbarHostingView") }
                precondition(items.count == 1, "\(views(window).map { String(describing: type(of: $0)) })")
                let text = items[0].convert(items[0].bounds, to: window)
                // A view 44 points high carries the shape.
                let shapes = shapeViews(window)
                precondition(shapes.count == 1 && abs(shapes[0].width - text.width - 32) < 0.001
                             && abs(shapes[0].midX - text.midX) < 0.001, "shapes \(shapes)")
                let pixel = canvas(window)
                let line = Double(text.midY)
                let background = pixel(2, line)
                precondition(!near(background, fill), "background \(background)")
                precondition(near(pixel(Double(text.minX) - 14, line), fill))
                precondition(near(pixel(Double(text.maxX) + 14, line), fill))
                precondition(!near(pixel(Double(text.minX) - 18, line), fill))
                precondition(!near(pixel(Double(text.maxX) + 18, line), fill))
                precondition(near(pixel(Double(text.midX), line - 20), fill))
                precondition(!near(pixel(Double(text.midX), line - 24), fill))
                precondition(near(pixel(Double(text.midX), line + 20), fill))
                precondition(!near(pixel(Double(text.midX), line + 24), fill))
            }

            MainActor.assumeIsolated {
                if CommandLine.arguments.contains("wrapped") {
                    verifyItems(Dressed(), items: 2, inset: 11)
                    verifySheet(DimmedShelf())
                } else if CommandLine.arguments.contains("items") {
                    // Buttons that share a shape stand 11 points inside it (the Toolbars memo, "Shapes").
                    verifyItems(Pair(), items: 2, inset: 11)
                    verifyItems(Block(), items: 1, inset: 10)
                    // A view's capsule is 4 points past it on each side, a button's 10.
                    verifyItems(Bare(), items: 1, inset: 4)
                    verifyItems(Beside(), items: 1, inset: 4)
                    verifyLinked()
                    // An image 30 wide has a shape 44 wide.
                    verifyItems(Pictured(), items: 1, inset: 7)
                    verifyItems(Drawn(), items: 2, inset: 11)
                    // The hidden items stand left of the shown one and are outside its shape.
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    window.rootViewController = UIHostingController(rootView: Vanished())
                    window.makeKeyAndVisible()
                    settle(window)
                    let items = views(window).filter { String(describing: type(of: $0)).contains("NavigationToolbarHostingView") }
                        .map { $0.convert($0.bounds, to: window) }
                    let rightmost = items.max { $0.maxX < $1.maxX }!
                    let shapes = shapeViews(window)
                    precondition(items.count == 3 && shapes.count == 1
                                 && abs(shapes[0].minX - (rightmost.minX - 10)) < 0.001
                                 && abs(shapes[0].maxX - (rightmost.maxX + 10)) < 0.001, "shapes \(shapes) items \(items)")
                    window.rootViewController = UIHostingController(rootView: Unseen())
                    settle(window)
                    precondition(shapeViews(window).isEmpty, "nothing shown, no shape")
                    window.isHidden = true
                    window.rootViewController = nil
                } else {
                    verifyBack()
                    verifySheet(Shelf())
                }
                print("shapes verified")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "navigation-bar-shapes", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        for run in [[], ["items"], ["wrapped"]] {
            let ended = try execute(["/usr/bin/env",
                "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                program.path] + run, seconds: hungProgramSeconds)
            XCTAssertEqual(ended.status, 0, ended.everything)
            XCTAssertEqual(ended.output, "shapes verified\n", ended.everything)
        }
    }

    // The order of a shown window's drawing cycle and the scale a drawing view takes there
    // (docs/spec/UIKit/DrawRect.md Q14 and Q16).
    func testShownWindowDrawsMarkedViewsInTheRecordedOrder() throws {
        let build = try ModuleBuild.made()
        let source = #"""
            import UIKit
            import Foundation

            final class Drawing: UIView {
                var drew: () -> Void = {}
                override func draw(_ rect: CGRect) { drew() }
            }
            MainActor.assumeIsolated {
                var order: [Int] = []
                let views = [CGRect(x: 0, y: 0, width: 60, height: 40), CGRect(x: 0, y: 0, width: 30, height: 30),
                             CGRect(x: 30, y: 0, width: 30, height: 30), CGRect(x: 0, y: 0, width: 20, height: 20)]
                    .map { Drawing(frame: $0) }
                views[0].addSubview(views[1])
                views[0].addSubview(views[2])
                views[1].addSubview(views[3])
                for (index, view) in views.enumerated() { view.drew = { order.append(index) } }
                views[0].contentScaleFactor = 1
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.addSubview(views[0])
                precondition(views[0].contentScaleFactor == 3)
                _ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.05))
                precondition(order.isEmpty, "a hidden window drew \(order)")
                window.isHidden = false
                for _ in 0..<100 where order.count < 4 {
                    _ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                }
                precondition(order == [0, 2, 1, 3], "\(order)")
                views[2].setNeedsDisplay()
                for _ in 0..<100 where order.count < 5 {
                    _ = RunLoop.current.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                }
                precondition(order == [0, 2, 1, 3, 2], "\(order)")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "drawing-cycle", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    // Marking the backing layer lays the view out without calling an override of
    // setNeedsLayout(), so an override that marks the layer ends.
    func testAnOverrideOfSetNeedsLayoutMayMarkItsLayer() throws {
        let build = try ModuleBuild.made()
        let source = #"""
            import UIKit
            import Foundation

            final class Marking: UIView {
                var overrides = 0
                var layouts = 0
                override func setNeedsLayout() {
                    overrides += 1
                    precondition(overrides < 100, "setNeedsLayout() recurses")
                    super.setNeedsLayout()
                    layer.setNeedsLayout()
                }
                override func layoutSubviews() { layouts += 1 }
            }
            MainActor.assumeIsolated {
                let view = Marking(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.addSubview(view)
                window.isHidden = false
                CATransaction.flush()
                view.overrides = 0
                view.layouts = 0
                view.setNeedsLayout()
                CATransaction.flush()
                precondition(view.overrides == 1 && view.layouts == 1, "\(view.overrides) \(view.layouts)")
                view.layer.setNeedsLayout()
                CATransaction.flush()
                precondition(view.overrides == 1 && view.layouts == 2, "\(view.overrides) \(view.layouts)")
                print("laid out")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "layer-mark-reentrancy", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertFalse(ended.signalled, ended.everything)
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertTrue(ended.output.contains("laid out"), ended.everything)
    }

    // A commit returns although a layout always leaves a mark, and the mark waits;
    // a layout's own subview changes ask for no other.
    func testACommitEndsAndReorderingSubviewsInLayoutLaysOutOnce() throws {
        let build = try ModuleBuild.made()
        let source = #"""
            import UIKit
            import Foundation

            final class Marking: UIView {
                var layouts = 0
                var marks = false
                override func layoutSubviews() {
                    layouts += 1
                    precondition(layouts < 1000, "the commit does not end")
                    if marks { setNeedsLayout() }
                }
            }
            final class Reordering: UIView {
                var layouts = 0
                let first = UIView(), second = UIView()
                override func layoutSubviews() {
                    layouts += 1
                    precondition(layouts < 1000, "the commit does not end")
                    addSubview(first)
                    insertSubview(second, at: 0)
                    bringSubviewToFront(second)
                    sendSubviewToBack(second)
                    exchangeSubview(at: 0, withSubviewAt: 1)
                    second.removeFromSuperview()
                }
            }
            MainActor.assumeIsolated {
                let marking = Marking(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
                let reordering = Reordering(frame: CGRect(x: 0, y: 0, width: 20, height: 20))
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.addSubview(marking)
                window.addSubview(reordering)
                window.isHidden = false
                CATransaction.flush()
                marking.layouts = 0
                reordering.layouts = 0
                reordering.setNeedsLayout()
                CATransaction.flush()
                precondition(reordering.layouts == 1, "\(reordering.layouts)")
                marking.marks = true
                marking.setNeedsLayout()
                CATransaction.flush()
                precondition(marking.layouts > 10 && marking.layer.needsLayout(), "\(marking.layouts)")
                let ended = marking.layouts
                marking.marks = false
                CATransaction.flush()
                precondition(marking.layouts == ended + 1 && !marking.layer.needsLayout(), "\(marking.layouts)")
                print("returned")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "layout-mark-bound", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertFalse(ended.signalled, ended.everything)
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertTrue(ended.output.contains("returned"), ended.everything)
    }

    // A commit gets past a marked layer that is empty or a fraction of a pixel wide.
    func testACommitDisplaysEmptyAndFractionalLayers() throws {
        let build = try ModuleBuild.made()
        let source = #"""
            import UIKit
            import Foundation

            MainActor.assumeIsolated {
                let empty = CALayer(), fractional = CALayer()
                fractional.frame = CGRect(x: 0, y: 0, width: 10.5, height: 0.25)
                let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
                window.layer.addSublayer(empty)
                window.layer.addSublayer(fractional)
                window.isHidden = false
                empty.setNeedsDisplay()
                fractional.setNeedsDisplay()
                CATransaction.flush()
                precondition(!empty.needsDisplay() && empty.contents == nil)
                let image = fractional.contents as! CGImage
                precondition(!fractional.needsDisplay() && image.width == 11 && image.height == 1,
                             "\(image.width) \(image.height)")
                print("displayed")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "layer-display-sizes", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let ended = try execute([program.path])
        XCTAssertFalse(ended.signalled, ended.everything)
        XCTAssertEqual(ended.status, 0, ended.everything)
        XCTAssertTrue(ended.output.contains("displayed"), ended.everything)
    }

    // Only a plain view and an app's subclass of it draw nothing quietly; the
    // framework's own views keep their traps (docs/spec/UIKit/DrawRect.md, "Not probed").
    func testViewsWithContentOfTheirOwnKeepTheirDrawingTraps() throws {
        let build = try ModuleBuild.made()
        let source = #"""
            import UIKit
            import Foundation

            final class Card: UIView {}
            final class Caption: UILabel {}
            final class Drawn: UILabel { override func draw(_ rect: CGRect) {} }
            MainActor.assumeIsolated {
                let frame = CGRect(x: 0, y: 0, width: 20, height: 10)
                for view in [UIView(frame: frame), Card(frame: frame)] {
                    view.draw(frame)
                    view.layer.setNeedsDisplay()
                    view.layer.displayIfNeeded()
                    precondition(!view.layer.needsDisplay() && view.layer.contents == nil)
                }
                let view: UIView = CommandLine.arguments[1] == "control" ? UIControl(frame: frame)
                    : CommandLine.arguments[1] == "subclass" ? Caption(frame: frame) : UILabel(frame: frame)
                if CommandLine.arguments[1] == "drawing" {
                    let drawn = Drawn(frame: frame)
                    drawn.setNeedsDisplay()
                    drawn.setNeedsDisplay(frame)
                    print("marked")
                    fflush(stdout)
                    switch CommandLine.arguments[2] {
                    case "opaque": _ = drawn.isOpaque
                    case "mode": _ = drawn.contentMode
                    case "scale": _ = drawn.contentScaleFactor
                    default: _ = drawn.clearsContextBeforeDrawing
                    }
                    print(" survived")
                    return
                }
                print("made", terminator: "")
                if CommandLine.arguments[2] == "draw" { view.draw(frame) } else { view.layer.display() }
                print(" survived")
            }
            """#
        let (compiled, program) = try build.compile(source, name: "framework-view-drawing", with: build.flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let font = ["/usr/bin/env",
            "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
            "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)"]
        // A drawing subclass may be marked, but its properties stay unobserved.
        for (property, trap) in [("opaque", "UIView.isOpaque"), ("mode", "UIView.contentMode"),
                                 ("scale", "UIView.contentScaleFactor"), ("clears", "UIView.clearsContextBeforeDrawing")] {
            let ended = try execute(font + [program.path, "drawing", property])
            XCTAssertTrue(ended.signalled || ended.status != 0, "\(property): \(ended.everything)")
            XCTAssertTrue(ended.output.contains("marked"), "\(property): \(ended.everything)")
            XCTAssertTrue(ended.errors.contains(trap), "\(property): \(ended.everything)")
            XCTAssertFalse(ended.output.contains("survived"), property)
        }
        for kind in ["label", "subclass", "control"] {
            for (call, trap) in [("draw", "UIView.draw(_:)"), ("display", "CALayer.display()")] {
                let ended = try execute(font + [program.path, kind, call])
                XCTAssertTrue(ended.signalled || ended.status != 0, "\(kind) \(call): \(ended.everything)")
                XCTAssertTrue(ended.errors.contains(trap), "\(kind) \(call): \(ended.everything)")
                XCTAssertFalse(ended.output.contains("survived"), "\(kind) \(call)")
            }
        }
    }
}

final class SystemIconDrawingTests: XCTestCase {
    /// The image of the entry point is, pixel for pixel, the fill of the outline the set's file holds,
    /// placed by the view box, in the color and size asked for, mirrored when asked.
    func testTheDrawnOutlineIsTheSets() throws {
        let build = try ModuleBuild.made()
        let reader = try String(contentsOf: repository.appendingPathComponent("Sources/UIKit/SystemIcons/SystemIconOutline.swift"),
                                encoding: .utf8).replacingOccurrences(of: "package ", with: "")
        let bundle = repository.appendingPathComponent("ThirdParty/material-symbols/rounded-24px.svgs").path
        let source = """
            import UIKit
            \(reader)
            func context() -> CGContext {
                CGContext(data: nil, width: 96, height: 96, bitsPerComponent: 8, bytesPerRow: 384,
                          space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
            }
            func bytes(_ context: CGContext) -> [UInt8] {
                Array(UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self), count: 384 * 96))
            }
            func expected(_ icon: String, _ file: String, mirrored: Bool) -> [UInt8] {
                let lines = try! String(contentsOfFile: "\(bundle)", encoding: .utf8).split(separator: "\\n")
                let path = "symbols/web/" + icon + "/materialsymbolsrounded/" + file + "\\t"
                let text = String(lines.first { $0.hasPrefix(path) }!.dropFirst(path.count))
                let outline = try! SystemIconOutline(svg: text)
                let target = context()
                // The view box onto the 96 pixels of a bitmap whose y points up.
                func place(_ p: SystemIconOutline.Point) -> CGPoint {
                    let x = (p.x - outline.minX) / outline.width, y = (p.y - outline.minY) / outline.height
                    return CGPoint(x: (mirrored ? 1 - x : x) * 96, y: 96 - y * 96)
                }
                for segment in outline.segments {
                    switch segment {
                    case .move(let p): target.move(to: place(p))
                    case .line(let p): target.addLine(to: place(p))
                    case .quad(let c, let p): target.addQuadCurve(to: place(p), control: place(c))
                    case .close: target.closePath()
                    }
                }
                target.setFillColor(UIColor.red.cgColor)
                target.fillPath()
                return bytes(target)
            }
            @MainActor func drawn(_ name: String, _ weight: UIFont.Weight, mirrored: Bool) -> [UInt8] {
                let image = SystemIcon.image(named: name, weight: weight, size: 48, color: .red, scale: 2, mirrored: mirrored)!
                precondition(image.size == CGSize(width: 48, height: 48) && image.scale == 2)
                let target = context()
                target.draw(image.cgImage!, in: CGRect(x: 0, y: 0, width: 96, height: 96))
                return bytes(target)
            }
            MainActor.assumeIsolated {
                let cases: [(String, UIFont.Weight, Bool, String, String)] = [
                    ("xmark", .regular, false, "close", "close_wght300_24px.svg"),
                    ("checkmark.circle.fill", .bold, false, "check_circle", "check_circle_wght500fill1_24px.svg"),
                    ("chevron.right", .black, true, "chevron_right", "chevron_right_wght700_24px.svg"),
                    ("chevron.right", .ultraLight, false, "chevron_right", "chevron_right_wght100_24px.svg"),
                    ("sparkles", .light, false, "auto_awesome", "auto_awesome_wght200_24px.svg"),
                    ("play.fill", UIFont.Weight(100), false, "play_arrow", "play_arrow_wght700fill1_24px.svg"),
                ]
                for (name, weight, mirrored, icon, file) in cases {
                    let pixels = drawn(name, weight, mirrored: mirrored)
                    precondition(pixels == expected(icon, file, mirrored: mirrored), name)
                    precondition(stride(from: 0, to: pixels.count, by: 4).contains { pixels[$0..<$0 + 4].elementsEqual([255, 0, 0, 255]) }, name)
                }
                precondition(drawn("chevron.right", .regular, mirrored: true) != drawn("chevron.right", .regular, mirrored: false))
                precondition(drawn("sidebar.right", .regular, mirrored: false) == expected("side_navigation", "side_navigation_wght300_24px.svg", mirrored: true))
                precondition(drawn("sidebar.right", .regular, mirrored: true) == drawn("sidebar.left", .regular, mirrored: false))
                precondition(drawn("xmark", .thin, mirrored: false) != drawn("xmark", .bold, mirrored: false))
                // A control's mark fills the box of the symbol image its view has the size of (4, 3, 51, 51
                // of 59 by 57 pixels), and takes the box along when the view is larger.
                for times in [1, 2] {
                    let size = CGSize(width: CGFloat(59 * times) / 3, height: CGFloat(19 * times))
                    let mark = SystemIcon.mark(named: "xmark.circle.fill", pointSize: 17, weight: .regular, scale: .medium,
                                               size: size, color: UIColor.red.cgColor, screenScale: 3)!.cgImage!
                    precondition(mark.width == 59 * times && mark.height == 57 * times)
                    let target = CGContext(data: nil, width: mark.width, height: mark.height, bitsPerComponent: 8,
                                           bytesPerRow: mark.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                           bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                    target.draw(mark, in: CGRect(x: 0, y: 0, width: mark.width, height: mark.height))
                    let alpha = target.data!.assumingMemoryBound(to: UInt8.self)
                    let inked = (0..<mark.width * mark.height).filter { alpha[$0 * 4 + 3] != 0 }
                    let across = inked.map { $0 % mark.width }, down = inked.map { $0 / mark.width }
                    let found = [across.min()!, down.min()!, across.max()! - across.min()! + 1, down.max()! - down.min()! + 1]
                    for (value, recorded) in zip(found, [4, 3, 51, 51]) {
                        precondition(abs(value - recorded * times) <= 1, "mark \\(times): \\(found)")
                    }
                }
                // A symbol drawn for a frame it is stretched over has the frame's pixels, and no more of
                // them are partly covered than along the edges of the icon at that size.
                let small = UIImage(systemName: "square")!
                let five = CGAffineTransform(scaleX: 5, y: 5)
                let canvas = CGSize(width: small.size.width * 5, height: small.size.height * 5)
                let large = small.nashiSymbol(canvas: canvas, placed: five)
                precondition(large.size == small.size && large.cgImage!.width == small.cgImage!.width * 5)
                precondition(small.nashiSymbol(canvas: CGSize(width: CGFloat.nan, height: 5), placed: five) === small)
                precondition(small.nashiSymbol(canvas: canvas, placed: CGAffineTransform(scaleX: 0, y: 5)) === small)
                let wide = large.cgImage!
                let target = CGContext(data: nil, width: wide.width, height: wide.height, bitsPerComponent: 8,
                                       bytesPerRow: wide.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                       bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                target.draw(wide, in: CGRect(x: 0, y: 0, width: wide.width, height: wide.height))
                let alpha = target.data!.assumingMemoryBound(to: UInt8.self)
                // Across the middle row the two upright strokes have at most one soft pixel a side.
                let soft = (0..<wide.width).filter { x in
                    let value = alpha[(wide.height / 2 * wide.width + x) * 4 + 3]
                    return value > 0 && value < 255
                }
                precondition(soft.count <= 4, "soft pixels: \\(soft)")
                precondition(SystemIcon.mark(named: "no.such.name", pointSize: 17, weight: .regular, scale: .medium,
                                             size: CGSize(width: 20, height: 20), color: UIColor.red.cgColor,
                                             screenScale: 3) == nil)
                let box = SystemIcon.path(named: "xmark", weight: .regular, in: CGRect(x: 10, y: 20, width: 24, height: 24))!.boundingBoxOfPath
                precondition(CGRect(x: 10, y: 20, width: 24, height: 24).contains(box) && box.width > 8)
                // The battery lies on its side and stays in its square, so its place in the status bar holds.
                for name in ["battery.100", "battery.100percent"] {
                    for weight: UIFont.Weight in [.ultraLight, .thin, .light, .regular, .medium, .semibold, .bold] {
                        let square = CGRect(x: 10, y: 20, width: 20, height: 20)
                        let box = SystemIcon.path(named: name, weight: weight, in: square)!.boundingBoxOfPath
                        precondition(square.contains(box) && box.width > box.height, name)
                    }
                }
                precondition(SystemIcon.image(named: "no.such.name", weight: .regular, size: 24, color: .red) == nil)
                precondition(SystemIcon.image(named: "xmark", weight: UIFont.Weight(CGFloat.nan), size: 24, color: .red) == nil)
                for size in [CGFloat(0), -1, .nan, .infinity, 1e300, 5000] {
                    precondition(SystemIcon.image(named: "xmark", weight: .regular, size: size, color: .red, scale: 1) == nil)
                }
                for scale in [CGFloat(0), -1, .nan, .infinity] {
                    precondition(SystemIcon.image(named: "xmark", weight: .regular, size: 24, color: .red, scale: scale) == nil)
                }
                for rect in [CGRect.zero, CGRect(x: 0, y: 0, width: CGFloat.infinity, height: 1), .null, CGRect(x: CGFloat.nan, y: 0, width: 1, height: 1)] {
                    precondition(SystemIcon.path(named: "xmark", weight: .regular, in: rect) == nil)
                }
                print("drawn")
            }
            """
        // The entry point is for the modules of this package name, UIKit and SwiftUI.
        var flags = build.flags
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let compiled = try build.compile(source, name: "system-icon", with: flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.output, "drawn\n", ran.everything)
        XCTAssertTrue(ran.status == 0 && !ran.signalled, ran.everything)
    }

    /// `UIImage`'s drawing of a symbol fills the box the simulator's fills, within a pixel in the
    /// direction that bounds it and no more than a pixel past it in the other; a bold icon covers more
    /// of its box than a thin one.
    func testSymbolsFillTheRecordedBox() throws {
        let names = ["heart.fill", "circle.fill", "square", "trash", "star", "bell", "bell.badge", "camera",
                     "magnifyingglass", "speaker.wave.3.fill"]
        let recorded = repository.appendingPathComponent("Tests/SymbolExtentApp/recorded-launch.json")
        let json = try JSONSerialization.jsonObject(with: Data(contentsOf: recorded)) as? [String: Any]
        let lines = try XCTUnwrap(json?["lines"] as? [String])
        let cases = try names.map { name -> String in
            let line = try XCTUnwrap(lines.first { $0.hasPrefix("box \(name) ") }, name)
            let boxes = line.split(separator: " ").dropFirst(2).map { field in
                "[" + field.split(separator: ":")[1].split(separator: ",").joined(separator: ", ") + "]"
            }
            XCTAssertEqual(boxes.count, 3, line)
            return "(\"\(name)\", [\(boxes.joined(separator: ", "))])"
        }
        let build = try ModuleBuild.made()
        let source = """
            import UIKit
            /// The box of the pixels with any alpha, from the top left corner, and their share of it.
            @MainActor func ink(_ name: String, _ size: CGFloat, _ weight: UIImage.SymbolWeight) -> ([Int], Double) {
                let configuration = UIImage.SymbolConfiguration(pointSize: size, weight: weight, scale: .medium)
                let image = UIImage(systemName: name, withConfiguration: configuration)!.cgImage!
                let width = image.width, height = image.height
                let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                        space: CGColorSpaceCreateDeviceRGB(),
                                        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
                let bytes = context.data!.assumingMemoryBound(to: UInt8.self)
                var left = width, top = height, right = -1, bottom = -1, sum = 0
                for y in 0..<height {
                    for x in 0..<width where bytes[(y * width + x) * 4 + 3] != 0 {
                        sum += Int(bytes[(y * width + x) * 4 + 3])
                        (left, top, right, bottom) = (min(left, x), min(top, y), max(right, x), max(bottom, y))
                    }
                }
                precondition(right >= 0, "nothing drawn for \\(name)")
                let box = [left, top, right - left + 1, bottom - top + 1]
                return (box, Double(sum) / 255 / Double(box[2] * box[3]))
            }
            MainActor.assumeIsolated {
                let cases: [(String, [[Int]])] = [\(cases.joined(separator: ",\n"))]
                var checked = 0
                for (name, boxes) in cases {
                    for (size, expected) in zip([17.0, 34, 100], boxes) {
                        let drawn = ink(name, size, .regular).0
                        var fits = false
                        for axis in 0..<2 {
                            // How far the size and the center are off, across and then down.
                            let over: Int = drawn[axis + 2] - expected[axis + 2]
                            let twice: Int = 2 * (drawn[axis] - expected[axis]) + over
                            precondition(over <= 1 && abs(twice) <= 2, "\\(name) \\(size): \\(drawn) for \\(expected)")
                            fits = fits || abs(over) <= 1
                        }
                        precondition(fits, "\\(name) \\(size): \\(drawn) for \\(expected)")
                        checked += 1
                    }
                }
                precondition(ink("heart", 100, .thin).1 < ink("heart", 100, .bold).1 * 0.6)
                print("checked", checked)
            }
            """
        let compiled = try build.compile(source, name: "symbol-boxes", with: build.flags)
        XCTAssertTrue(compiled.ended.silentSuccess, compiled.ended.everything)
        let ran = try execute([compiled.program.path])
        XCTAssertEqual(ran.output, "checked 30\n", ran.everything)
        XCTAssertTrue(ran.status == 0 && !ran.signalled, ran.everything)
    }

    /// build-module takes the icons as a regular file alone and stops at anything else.
    func testBuildModuleRefusesAnOddIconBundle() throws {
        let build = try ModuleBuild.made()
        let manager = FileManager.default
        let cases: [(String, (URL) throws -> Void)] = [
            ("missing", { _ in }),
            ("link", { try manager.createSymbolicLink(atPath: $0.path, withDestinationPath: "/dev/null") }),
            ("fifo", { XCTAssertEqual(mkfifo($0.path, 0o600), 0) }),
            ("directory", { try manager.createDirectory(at: $0, withIntermediateDirectories: false) }),
        ]
        for (name, make) in cases {
            let tree = try build.fresh("icons-" + name)
            let sources = tree.appendingPathComponent("Sources/UIKit")
            let set = tree.appendingPathComponent("ThirdParty/material-symbols")
            for directory in [sources.appendingPathComponent("SystemIcons"), set] {
                try manager.createDirectory(at: directory, withIntermediateDirectories: true)
            }
            try manager.copyItem(atPath: repository.appendingPathComponent("Sources/UIKit/build-module").path,
                                 toPath: sources.appendingPathComponent("build-module").path)
            try "".write(to: sources.appendingPathComponent("a.swift"), atomically: true, encoding: .utf8)
            try "".write(to: sources.appendingPathComponent("SystemIcons/b.swift"), atomically: true, encoding: .utf8)
            try make(set.appendingPathComponent("rounded-24px.svgs"))
            let ended = try execute([sources.appendingPathComponent("build-module").path, "--frameworks", build.frameworks.path,
                                     "--out", tree.appendingPathComponent("out").path])
            XCTAssertEqual(ended.status, 1, ended.everything)
            XCTAssertTrue(ended.errors.contains("is not a regular file; it holds the icons"), "\(name): \(ended.errors)")
        }
    }
}
