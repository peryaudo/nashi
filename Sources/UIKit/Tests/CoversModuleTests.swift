// SPDX-License-Identifier: Apache-2.0

import XCTest

// The session's picture of a floating sheet and the target's own drags: docs/spec/SwiftUI/Covers.md.
final class CoversModuleTests: XCTestCase {
    func testFloatingSheetPictureHasEachPartAtItsPlaceAndDragsMoveAndDismissIt() throws {
        let build = try ModuleBuild.made()
        let repository = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
            .deletingLastPathComponent().deletingLastPathComponent()
        var flags = try Flags.read(repository.appendingPathComponent(".build/nashi-target"))
        flags.swiftc_flags += ["-package-name", "NashiUI"]
        let source = """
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
                // 300 points and the bottom safe area, scaled to 386 of 402, 8 from the bottom: the top is at 545.3.
                let pixel = picture()
                let red = [255, 0, 0], blue = [0, 0, 255], white = [255, 255, 255]
                precondition(pixel(201, 620) == red, "red \\(pixel(201, 620))")
                precondition(pixel(201, 800) == blue, "blue \\(pixel(201, 800))")
                let beside = pixel(3, 800), far = pixel(201, 100), above = pixel(201, 542)
                precondition(beside[0] < 210 && beside[0] > 150 && beside[2] == beside[0], "floats beside \\(beside)")
                precondition(above[0] < far[0], "soft shadow \\(above) \\(far)")
                // The indicator takes from the red under it; 5 points below the top.
                precondition(pixel(201, 552)[0] < 230, "indicator \\(pixel(201, 552))")
                precondition(pixel(150, 552) == red, "beside the indicator \\(pixel(150, 552))")
                // The text: ink on the band from 641 to 680, none in the white at its left.
                let ink = (643..<678).flatMap { y in (120..<282).map { x in pixel(x, y) } }.filter { $0[0] < 100 }
                precondition(ink.count > 100, "text \\(ink.count)")
                precondition((643..<678).allSatisfy { pixel(30, $0) == white }, "beside the text")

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
            }
            MainActor.assumeIsolated { verify() }
            """
        let (compiled, program) = try build.compile(source, name: "covers-picture", with: flags)
        XCTAssertTrue(compiled.silentSuccess, compiled.everything)
        guard compiled.silentSuccess else { return }
        let fonts = repository.appendingPathComponent("ThirdParty/liberation-fonts")
        let ended = try execute(["/usr/bin/env",
                                 "NASHI_SYSTEM_FONT_REGULAR=\(fonts.appendingPathComponent("LiberationSans-Regular.ttf").path)",
                                 "NASHI_SYSTEM_FONT_BOLD=\(fonts.appendingPathComponent("LiberationSans-Bold.ttf").path)",
                                 program.path])
        XCTAssertTrue(ended.silentSuccess, ended.everything)
    }
}
