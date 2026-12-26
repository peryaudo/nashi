// SPDX-License-Identifier: Apache-2.0

import XCTest

// The session's picture of a sheet and a cover, and the target's own drags: docs/spec/SwiftUI/Covers.md.
final class CoversModuleTests: XCTestCase {
    private var repository: URL {
        URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
    }

    private func run(_ source: String, name: String) throws {
        let build = try ModuleBuild.made()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let (compiled, program) = try build.compile(source, name: name, with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }

    func testSessionPictureAndTreeHaveEachPartOfSheetsAndCoverAtItsPlace() throws {
        try run("""
            import UIKit
            import SwiftUI
            import ImageIO
            import Observation
            import Foundation
            import Glibc
            \(sessionConnection)
            // What the socket `nashi screenshot` and `nashi tree` use answers to one request byte.
            func request(_ directory: String, _ byte: UInt8) -> [UInt8] {
                let descriptor = open(directory, O_RDONLY | O_DIRECTORY)
                precondition(descriptor >= 0)
                let client = connectSession(descriptor)
                var byte = byte
                precondition(send(client, &byte, 1, 0) == 1)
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
                precondition(response.count > 9 && response[0] == 0, "no answer to \\(byte)")
                return Array(response[9...])
            }
            @Observable final class Model: @unchecked Sendable {
                var height: CGFloat = 300
                var sheet = true
                var cover = false
            }
            struct Parts: View {
                var body: some View {
                    VStack(spacing: 0) {
                        SwiftUI.Color(red: 1, green: 0, blue: 0).frame(height: 100)
                        Text("MMMMMMMM").accessibilityLabel("MMMMMMMM").frame(maxWidth: .infinity, alignment: .leading).frame(height: 40)
                        SwiftUI.Color(red: 0, green: 0, blue: 1)
                    }
                }
            }
            struct Root: View {
                let model: Model
                var body: some View {
                    SwiftUI.Color(red: 0, green: 1, blue: 0).ignoresSafeArea()
                        .sheet(isPresented: Binding(get: { model.sheet }, set: { model.sheet = $0 })) {
                            Parts().presentationDetents([.height(model.height)]).presentationDragIndicator(.visible)
                        }
                        .fullScreenCover(isPresented: Binding(get: { model.cover }, set: { model.cover = $0 })) { Parts() }
                }
            }
            /// The screen's picture, three pixels to a point; `at` takes points.
            struct Picture {
                let bytes: [UInt8]
                let width: Int
                init(_ png: [UInt8]) {
                    let source = CGImageSourceCreateWithData(Data(png) as CFData, nil)!
                    let image = CGImageSourceCreateImageAtIndex(source, 0, nil)!
                    precondition(image.width == 1206 && image.height == 2622)
                    let context = CGContext(data: nil, width: image.width, height: image.height, bitsPerComponent: 8,
                                            bytesPerRow: image.width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.draw(image, in: CGRect(x: 0, y: 0, width: image.width, height: image.height))
                    width = image.width
                    bytes = [UInt8](UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self),
                                                        count: image.width * image.height * 4))
                }
                func at(_ x: Int, _ y: Int) -> [Int] {
                    let start = (y * 3 * width + x * 3) * 4
                    return (0..<3).map { Int(bytes[start + $0]) }
                }
                func ink(_ columns: Range<Int>, _ rows: Range<Int>) -> Int {
                    rows.reduce(0) { sum, y in sum + columns.filter { at($0, y).allSatisfy { $0 < 100 } }.count }
                }
            }
            /// The frame of the element with the text, from a tree document.
            func textFrame(_ tree: [UInt8]) -> [Double] {
                var found: [[Double]] = []
                func visit(_ value: Any) {
                    if let node = value as? [String: Any] {
                        if node["label"] as? String == "MMMMMMMM", let frame = node["frame"] as? [NSNumber] {
                            found.append(frame.map(\\.doubleValue))
                        }
                        for child in node.values { visit(child) }
                    } else if let list = value as? [Any] {
                        for child in list { visit(child) }
                    }
                }
                visit(try! JSONSerialization.jsonObject(with: Data(tree)))
                precondition(found.count == 1, "elements with the text: \\(found)")
                return found[0]
            }
            let red = [255, 0, 0], blue = [0, 0, 255], white = [255, 255, 255], dimmed = [0, 204, 0]
            func script(_ directory: String, _ model: Model) {
                func change(_ body: @escaping @Sendable () -> Void) {
                    DispatchQueue.main.sync(execute: body)
                    usleep(500_000)
                }
                usleep(1_000_000)
                // 300 points and the bottom safe area at 386 of 402, 8 from the bottom: the top is at 545.3.
                let floating = Picture(request(directory, 2))
                precondition(floating.at(201, 620) == red, "red \\(floating.at(201, 620))")
                precondition(floating.at(201, 800) == blue, "blue \\(floating.at(201, 800))")
                precondition(floating.at(201, 850) == white, "safe area \\(floating.at(201, 850))")
                precondition(floating.at(3, 800) != white && floating.at(3, 800)[0] == 0, "beside \\(floating.at(3, 800))")
                precondition(floating.at(201, 542)[1] < floating.at(201, 100)[1], "shadow \\(floating.at(201, 542))")
                precondition(floating.at(9, 864) != white, "bottom corner \\(floating.at(9, 864))")
                precondition(floating.at(201, 552)[0] < 230 && floating.at(150, 552) == red, "indicator")
                precondition(floating.ink(12..<130, 643..<678) > 50, "text \\(floating.ink(12..<130, 643..<678))")
                precondition(floating.ink(250..<380, 643..<678) == 0, "beside the text")
                // The tree's frames are where the picture has the text: scaled, from the card's side.
                _ = request(directory, 8)
                usleep(500_000)
                let scaled = textFrame(request(directory, 1))
                precondition(abs(scaled[0] - 8) < 0.5 && abs(scaled[1] + scaled[3] / 2 - 660.5) < 1, "\\(scaled)")

                change { model.height = 770 }
                // Filling the width, from 70 to the bottom of the screen.
                let full = Picture(request(directory, 2))
                precondition(full.at(201, 66) == dimmed, "above \\(full.at(201, 66))")
                precondition(full.at(1, 71) == dimmed, "top corner \\(full.at(1, 71))")
                precondition(full.at(201, 120) == red, "red \\(full.at(201, 120))")
                precondition(full.at(2, 500) == blue && full.at(399, 500) == blue, "sides \\(full.at(2, 500))")
                precondition(full.at(30, 855) == white, "safe area \\(full.at(30, 855))")
                precondition(full.at(1, 872) != white, "screen corner \\(full.at(1, 872))")
                precondition(full.at(201, 75)[0] < 230, "indicator \\(full.at(201, 75))")
                precondition(full.ink(4..<122, 172..<208) > 50 && full.ink(250..<380, 172..<208) == 0, "text")

                change { model.sheet = false }
                change { model.cover = true }
                let cover = Picture(request(directory, 2))
                precondition(cover.at(201, 120) == red, "red \\(cover.at(201, 120))")
                precondition(cover.at(2, 500) == blue && cover.at(399, 500) == blue, "sides \\(cover.at(2, 500))")
                precondition(cover.at(30, 855) == white, "safe area \\(cover.at(30, 855))")
                precondition(cover.ink(4..<122, 164..<200) > 50 && cover.ink(250..<380, 164..<200) == 0, "text")
                let unscaled = textFrame(request(directory, 1))
                precondition(abs(unscaled[0]) < 0.5 && abs(unscaled[1] + unscaled[3] / 2 - 182) < 1, "\\(unscaled)")
                precondition(abs(scaled[2] / unscaled[2] - 386.0 / 402) < 0.01, "\\(scaled) \\(unscaled)")
            }
            class Delegate: UIResponder, UIApplicationDelegate {
                var window: UIWindow?
                func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let model = Model()
                    window.rootViewController = UIHostingController(rootView: Root(model: model))
                    self.window = window
                    window.makeKeyAndVisible()
                    let directory = String(cString: getenv("NASHI_SESSION_DIRECTORY")!)
                    Thread.detachNewThread {
                        script(directory, model)
                        DispatchQueue.main.async {
                            try! FileManager.default.removeItem(atPath: directory)
                            exit(0)
                        }
                    }
                    return true
                }
            }
            var template = Array("/tmp/nashi-covers-XXXXXX".utf8CString)
            precondition(template.withUnsafeMutableBufferPointer { mkdtemp($0.baseAddress!) != nil })
            setenv("NASHI_SESSION_DIRECTORY", String(decoding: template.dropLast().map { UInt8(bitPattern: $0) }, as: UTF8.self), 1)
            _ = UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(Delegate.self))
            """, name: "covers-picture")
    }

    func testGeometryInAFloatingSheetIsItsLayoutAndOnlyItsGlobalFrameIsScaled() throws {
        try run("""
            import UIKit
            import SwiftUI
            import Foundation

            final class Log: @unchecked Sendable {
                var sizes: [String: CGSize] = [:]
                var local: [String: CGRect] = [:]
                var global: [String: CGRect] = [:]
                func note(_ name: String, _ proxy: GeometryProxy) -> SwiftUI.Color {
                    sizes[name] = proxy.size
                    local[name] = proxy.frame(in: .local)
                    global[name] = proxy.frame(in: .global)
                    return .red
                }
            }
            struct Root: View {
                let log: Log
                var body: some View {
                    SwiftUI.Color.white.sheet(isPresented: .constant(true)) {
                        GeometryReader { outer in
                            let _ = log.note("outer", outer)
                            GeometryReader { log.note("inner", $0) }
                                .frame(width: outer.size.width, height: outer.size.height)
                        }
                        .presentationDetents([.height(300)])
                    }
                }
            }

            @MainActor func verify() {
                let window = UIWindow(frame: UIScreen.main.bounds)
                let log = Log()
                window.rootViewController = UIHostingController(rootView: Root(log: log))
                window.makeKeyAndVisible()
                for _ in 0..<20 {
                    RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                    window.layoutIfNeeded()
                }
                let size = CGSize(width: 402, height: 300)
                for name in ["outer", "inner"] {
                    precondition(log.sizes[name] == size, "\\(name) size \\(log.sizes)")
                    precondition(log.local[name] == CGRect(origin: .zero, size: size), "\\(name) local \\(log.local)")
                    let global = log.global[name]!
                    precondition(abs(global.minX - 8) < 0.01 && abs(global.width - 386) < 0.01
                                 && abs(global.height - 300 * 386.0 / 402) < 0.01, "\\(name) global \\(global)")
                }
                precondition(log.global["inner"] == log.global["outer"], "\\(log.global)")
            }
            MainActor.assumeIsolated { verify() }
            """, name: "covers-geometry")
    }

    func testDragsMoveResizeAndDismissSheetsAndLeaveARefusingOneAndACover() throws {
        try run("""
            import UIKit
            import SwiftUI
            import Foundation

            final class Log: @unchecked Sendable { var events: [String] = []; var detent = PresentationDetent.height(300) }

            struct Root: View {
                let log: Log
                @State var shown = true
                var body: some View {
                    SwiftUI.Color.white.ignoresSafeArea()
                        .sheet(isPresented: Binding(get: { shown }, set: { shown = $0; log.events.append("write:\\($0)") }),
                               onDismiss: { log.events.append("onDismiss") }) {
                            VStack(spacing: 0) {
                                SwiftUI.Color(red: 1, green: 0, blue: 0).frame(height: 100)
                                Text("MMMMMMMM").frame(height: 40)
                                SwiftUI.Color(red: 0, green: 0, blue: 1)
                            }
                            .onDisappear { log.events.append("disappear") }
                            .presentationDetents([.height(300), .height(500)],
                                                 selection: Binding(get: { log.detent }, set: { log.detent = $0 }))
                        }
                }
            }

            enum Kind { case disabled, cover, item, unselected }
            struct Item: Identifiable { let id: Int }
            struct Other: View {
                let kind: Kind
                let log: Log
                @State var shown = true
                @State var item: Item? = Item(id: 1)
                var body: some View {
                    let flag = Binding(get: { shown }, set: { shown = $0; log.events.append("write:\\($0)") })
                    let chosen = Binding(get: { item }, set: { item = $0; log.events.append($0 == nil ? "write:nil" : "write") })
                    let base = SwiftUI.Color.white.ignoresSafeArea()
                    switch kind {
                    case .disabled:
                        base.sheet(isPresented: flag, onDismiss: { log.events.append("onDismiss") }) {
                            content.presentationDetents([.height(300)]).interactiveDismissDisabled()
                        }
                    case .cover:
                        base.fullScreenCover(isPresented: flag, onDismiss: { log.events.append("onDismiss") }) { content }
                    case .item:
                        base.sheet(item: chosen, onDismiss: { log.events.append("onDismiss") }) { _ in
                            content.presentationDetents([.height(300)])
                        }
                    case .unselected:
                        base.sheet(isPresented: flag) { content.presentationDetents([.height(300), .height(500)]) }
                    }
                }
                var content: some View {
                    SwiftUI.Color.blue.onDisappear { log.events.append("disappear") }
                }
            }

            @MainActor func verify() {
                func settle(_ window: UIWindow) {
                    for _ in 0..<20 {
                        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                        window.layoutIfNeeded()
                    }
                }
                let window = UIWindow(frame: UIScreen.main.bounds)
                let log = Log()
                let host = UIHostingController(rootView: Root(log: log))
                window.rootViewController = host
                window.makeKeyAndVisible()
                settle(window)
                let width = Int(window.bounds.width), height = Int(window.bounds.height)
                func picture() -> (Int, Int) -> [Int] {
                    let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                            bytesPerRow: width * 4, space: CGColorSpaceCreateDeviceRGB(),
                                            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)!
                    context.translateBy(x: 0, y: CGFloat(height))
                    context.scaleBy(x: 1, y: -1)
                    window.layer.render(in: context)
                    let bytes = [UInt8](UnsafeBufferPointer(start: context.data!.assumingMemoryBound(to: UInt8.self),
                                                            count: context.bytesPerRow * height))
                    return { x, y in (0..<3).map { Int(bytes[y * width * 4 + x * 4 + $0]) } }
                }
                let pixel = picture()
                let red = [255, 0, 0], white = [255, 255, 255]
                precondition(pixel(201, 620) == red, "red \\(pixel(201, 620))")

                let app = UIApplication.shared
                // Down a little: the sheet returns and nothing is written.
                app.injectDrag(points: [CGPoint(x: 200, y: 600), CGPoint(x: 200, y: 630), CGPoint(x: 200, y: 640)], in: window)
                settle(window)
                precondition(log.events.isEmpty && picture()(201, 620) == red, "short drag \\(log.events)")
                // Up to the other detent: the selection is written.
                app.injectDrag(points: [CGPoint(x: 200, y: 600), CGPoint(x: 200, y: 560), CGPoint(x: 200, y: 420)], in: window)
                settle(window)
                precondition(log.detent == .height(500), "no larger detent")
                precondition(picture()(201, 420) == red && log.events.isEmpty, "\\(log.events)")
                // Far down: dismissed, with one write, then onDismiss and onDisappear.
                app.injectDrag(points: [CGPoint(x: 200, y: 400), CGPoint(x: 200, y: 500), CGPoint(x: 200, y: 860)], in: window)
                settle(window)
                precondition(log.events == ["write:false", "onDismiss", "disappear"], "\\(log.events)")
                precondition(picture()(201, 800) == white, "gone \\(picture()(201, 800))")

                // A sheet that refuses gestures stays and writes nothing, however far it is dragged.
                let far = [CGPoint(x: 200, y: 600), CGPoint(x: 200, y: 700), CGPoint(x: 200, y: 868)]
                func present(_ kind: Kind) -> (Log, UIWindow) {
                    let window = UIWindow(frame: UIScreen.main.bounds)
                    let log = Log()
                    window.rootViewController = UIHostingController(rootView: Other(kind: kind, log: log))
                    window.makeKeyAndVisible()
                    settle(window)
                    return (log, window)
                }
                func drag(_ points: [CGPoint], _ window: UIWindow) {
                    app.injectDrag(points: points, in: window)
                    settle(window)
                }
                for kind in [Kind.disabled, .cover] {
                    let (log, window) = present(kind)
                    let controller = window.rootViewController!.presentedViewController!
                    let frame = controller.view.convert(controller.view.bounds, to: window)
                    drag(far, window)
                    precondition(log.events.isEmpty, "\\(kind) \\(log.events)")
                    precondition(window.rootViewController!.presentedViewController === controller, "\\(kind) left")
                    precondition(controller.view.convert(controller.view.bounds, to: window) == frame, "\\(kind) moved")
                    window.isHidden = true
                }
                let (itemLog, itemWindow) = present(.item)
                drag(far, itemWindow)
                precondition(itemLog.events == ["write:nil", "onDismiss", "disappear"], "\\(itemLog.events)")
                itemWindow.isHidden = true
                // Without a selection the drag still changes the detent.
                let (freeLog, freeWindow) = present(.unselected)
                let sheet = freeWindow.rootViewController!.presentedViewController!
                func top() -> CGFloat { sheet.view.convert(sheet.view.bounds, to: freeWindow).minY }
                precondition(abs(top() - 545.3) < 0.5, "\\(top())")
                drag([CGPoint(x: 200, y: 600), CGPoint(x: 200, y: 560), CGPoint(x: 200, y: 420)], freeWindow)
                precondition(abs(top() - 353.3) < 0.5 && freeLog.events.isEmpty, "\\(top()) \\(freeLog.events)")
                freeWindow.isHidden = true
            }
            MainActor.assumeIsolated { verify() }
            """, name: "covers-drags")
    }

    func testAScrollViewsTintIsTheEnvironmentsAndLeavesWithIt() throws {
        try run("""
            import UIKit
            import SwiftUI
            import Foundation

            @Observable final class Model { var tint: SwiftUI.Color? = SwiftUI.Color(red: 1, green: 0, blue: 0) }
            struct Root: View {
                let model: Model
                var body: some View {
                    VStack {
                        ScrollView { SwiftUI.Color.blue.frame(height: 2000) }
                    }
                    .tint(model.tint)
                }
            }

            @MainActor func verify() {
                let window = UIWindow(frame: UIScreen.main.bounds)
                window.tintColor = UIColor(red: 0, green: 1, blue: 0, alpha: 1)
                let model = Model()
                window.rootViewController = UIHostingController(rootView: Root(model: model))
                window.makeKeyAndVisible()
                func settle() {
                    for _ in 0..<20 {
                        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                        window.layoutIfNeeded()
                    }
                }
                func scroll(_ view: UIView) -> UIScrollView? {
                    view as? UIScrollView ?? view.subviews.lazy.compactMap { scroll($0) }.first
                }
                func rgb(_ color: UIColor) -> [CGFloat] {
                    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
                    _ = color.getRed(&r, green: &g, blue: &b, alpha: &a)
                    return [r, g, b]
                }
                settle()
                let red: [CGFloat] = [1, 0, 0]
                precondition(rgb(scroll(window)!.tintColor) == red, "tinted \\(rgb(scroll(window)!.tintColor))")
                model.tint = nil
                settle()
                precondition(rgb(scroll(window)!.tintColor) == [0, 1, 0], "untinted \\(rgb(scroll(window)!.tintColor))")
            }
            MainActor.assumeIsolated { verify() }
            """, name: "scroll-view-tint")
    }

    func testAListAtItsTopStaysThereWhenItsTopInsetChanges() throws {
        try run("""
            import UIKit
            import SwiftUI
            import Foundation

            @Observable final class Model { var header: CGFloat = 20 }
            struct Root: View {
                let model: Model
                var body: some View {
                    List(0..<40, id: \\.self) { Text("\\($0)") }
                        .safeAreaInset(edge: .top) { SwiftUI.Color.red.frame(height: model.header) }
                }
            }

            @MainActor func verify() {
                let window = UIWindow(frame: UIScreen.main.bounds)
                let model = Model()
                window.rootViewController = UIHostingController(rootView: Root(model: model))
                window.makeKeyAndVisible()
                func settle() {
                    for _ in 0..<20 {
                        RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
                        window.layoutIfNeeded()
                    }
                }
                func scroll(_ view: UIView) -> UIScrollView? {
                    view as? UIScrollView ?? view.subviews.lazy.compactMap { scroll($0) }.first
                }
                for header: CGFloat in [20, 80, 20] {
                    model.header = header
                    settle()
                    let list = scroll(window)!
                    precondition(list.contentOffset.y == -list.adjustedContentInset.top,
                                 "header \\(header): \\(list.contentOffset.y) \\(list.adjustedContentInset.top)")
                }
            }
            MainActor.assumeIsolated { verify() }
            """, name: "list-top-inset")
    }
}
