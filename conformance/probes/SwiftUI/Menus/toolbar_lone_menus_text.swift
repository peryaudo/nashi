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

// Runs of whole points along a row that pass the test, gaps of one point closed.
private func runs(_ count: Int, _ test: (Int) -> Bool) -> [[Double]] {
    var found: [[Int]] = []
    for point in 0..<count where test(point) {
        if let last = found.last, point - last[1] <= 2 {
            found[found.count - 1][1] = point
        } else {
            found.append([point, point])
        }
    }
    return found.map { [Double($0[0]), Double($0[1])] }
}

// Across the middle of the bar, from a drawing at three pixels per point: where the shapes over the red
// backdrop start and end, and where the black ink of the labels does.
@MainActor
private func recordRow(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let size = CGSize(width: window.bounds.width, height: 130)
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(key + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    let stride = context.bytesPerRow
    func pixel(_ point: Int) -> [Double] {
        let offset = 84 * 3 * stride + (point * 3 + 1) * 4
        return (0..<3).map { Double(bytes[offset + $0]) / 255 }
    }
    let shapes = runs(Int(size.width)) { point in
        let color = pixel(point)
        return abs(color[0] - 1) + color[1] + color[2] > 0.15
    }
    let ink = runs(Int(size.width)) { point in pixel(point).allSatisfy { $0 < 0.4 } }
    r.record(key + "ShapeSpans", shapes, as: shapes.isEmpty ? .value : .geometry)
    r.record(key + "InkSpans", ink, as: ink.isEmpty ? .value : .geometry)
    withExtendedLifetime(context) {}
}

// A screen with one item at each end of the bar and nothing else in it.
@MainActor
private func observeBar<Leading: View, Trailing: View>(_ r: Recorder, _ key: String,
                                                        @ViewBuilder leading: (Journal) -> Leading,
                                                        @ViewBuilder trailing: (Journal) -> Trailing) {
    // A journal for each mount: the labels of a window taken down are evaluated once more.
    let journal = Journal()
    let first = leading(journal)
    let last = trailing(journal)
    present(NavigationStack {
        Color(.sRGB, red: 1, green: 0, blue: 0).ignoresSafeArea()
            .navigationTitle("").navigationBarTitleDisplayMode(.inline).toolbar {
                ToolbarItem(placement: .topBarLeading) { first }
                ToolbarItem(placement: .topBarTrailing) { last }
            }
    }) { window, _ in
        recordRow(r, key, window)
        if !journal.frames.isEmpty { r.record(key + "Frames", journal.frames, as: .geometry) }
    }
}

@MainActor
func probe_SwiftUI_Menus_toolbar_lone_menus_text(_ r: Recorder) {
    withFace(r) {
        for count in [1, 5] {
            let title = String(repeating: "■", count: count)
            observeBar(r, "bare\(count * 20)") { _ in
                Menu { Button("A") {} } label: { Text(title).font(face) }
            } trailing: { _ in
                Menu { Button("A") {} } label: { Text(title).font(face) }
            }
            observeBar(r, "modified\(count * 20)") { journal in
                Menu { Button("A") {} } label: { Text(title).font(face).measured("leading", journal) }
            } trailing: { journal in
                Menu { Button("A") {} } label: { Text(title).font(face).measured("trailing", journal) }
            }
        }
    }
}
