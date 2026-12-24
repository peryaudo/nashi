// SPDX-License-Identifier: Apache-2.0
import CoreText
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

private func box(_ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height)
}

@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "LiberationSans-Bold"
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

// Whether the edges along a row are narrow, which a resampled enlargement would not leave.
@MainActor
private func edges(_ r: Recorder, _ key: String, _ view: UIView, row: Int, from: Int, to: Int) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.preferredRange = .standard
    let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(view.bounds.width)
    let height = Int(view.bounds.height)
    guard let cg = image.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0,
                                  space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(key + "Available", false)
        return
    }
    context.draw(cg, in: CGRect(origin: .zero, size: view.bounds.size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    var dark = 0
    var middle = 0
    for x in from..<to {
        let value = bytes[row * context.bytesPerRow + x * 4]
        if value < 40 { dark += 1 } else if value < 215 { middle += 1 }
    }
    r.record(key + "Inked", dark > 0)
    r.record(key + "Sharp", middle <= 5)
    withExtendedLifetime(context) {}
}

@MainActor
func probe_SwiftUI_ViewEffects_scale_text_sharpness(_ r: Recorder) {
    withFace(r) {
        let root = ZStack(alignment: .topLeading) {
            Text(verbatim: "I").font(.custom("LiberationSans-Bold", fixedSize: 10))
                .foregroundStyle(paint(0, 0, 0))
                .scaleEffect(12, anchor: .topLeading)
                .padding(.leading, 60).padding(.top, 100)
        }.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).ignoresSafeArea()
        let host = UIHostingController(rootView: root)
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.overrideUserInterfaceStyle = .light
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        edges(r, "stem", host.view, row: 160, from: 50, to: 120)
    }
}
