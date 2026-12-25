// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var events: [String] = []
    var actions: [String: () -> Void] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Marker(journal: journal, name: name) }
    }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.1) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Shows the root in a key window with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, dark: Bool = false, _ use: (UIWindow, UIViewController) -> Void) {
    let controller = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    use(window, controller)
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ journal: Journal) {
    r.record(key, journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
}

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

private let face = Font.custom("BIZUDGothic-Regular", fixedSize: 20)
private let blockFace = Font.custom("BIZUDGothic-Regular", fixedSize: 40)

// The colors at the middle of the named frames, from one drawing of the window at one pixel per point.
@MainActor
private func recordColors(_ r: Recorder, _ key: String, _ window: UIWindow, _ journal: Journal, _ names: [String]) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let size = window.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(key + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for name in names {
        guard let frame = journal.frames[name] else {
            r.record(key + "Missing_" + name, true)
            continue
        }
        let x = Int((frame[0] + frame[2] / 2).rounded(.down))
        let y = Int((frame[1] + frame[3] / 2).rounded(.down))
        guard x >= 0, x < width, y >= 0, y < height else {
            r.record(key + "Outside_" + name, true)
            continue
        }
        let offset = y * context.bytesPerRow + x * 4
        r.record(key + "Color_" + name, (0..<4).map { Double(bytes[offset + $0]) / 255 }, as: .sample)
    }
    withExtendedLifetime(context) {}
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

@MainActor
func probe_SwiftUI_Menus_bordered_button_style_menus(_ r: Recorder) {
    withFace(r) {
        let journal = Journal()
        present(VStack(spacing: 12) {
            Menu("■■■") { Button("A") {} }.buttonStyle(.bordered).measured("menu", journal)
            Button("■■■") {}.buttonStyle(.bordered).measured("button", journal)
            Menu { Button("A") {} } label: { Rectangle().frame(width: 60, height: 24) }.buttonStyle(.borderedProminent).measured("prominent", journal)
            Button(action: {}) { Rectangle().frame(width: 60, height: 24) }.buttonStyle(.borderedProminent).measured("prominentButton", journal)
            Menu("■■■") { Button("A") {} }.buttonStyle(.bordered).disabled(true).measured("disabled", journal)
        }.font(blockFace), dark: false) { window, _ in
            recordFrames(r, "frames", journal)
            recordColors(r, "", window, journal, ["menu", "button", "prominent", "prominentButton", "disabled"])
        }
    }
}
