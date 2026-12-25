// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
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
    var values: [String: String] = [:]
    var log: [String] = []
    var advance: (() -> Void)?
    var fire: (() -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

// A sample point: a fraction of the measured frame's side plus an offset in points.
private struct Spot {
    let fx: Double, ox: Double, fy: Double, oy: Double
    static let middle = Spot(fx: 0.5, ox: 0, fy: 0.5, oy: 0)
    static let leadingInset = Spot(fx: 0, ox: 4, fy: 0.5, oy: 0)
}

@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [(String, [Spot])], frames: [String: [Double]]) {
    if cells.isEmpty { return }
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width)
    let height = Int(size.height)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(origin: .zero, size: size))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for (name, spots) in cells {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let values = spots.map { spot -> [Double] in
            let x = Int((frame[0] + spot.fx * frame[2] + spot.ox).rounded(.down))
            let y = Int((frame[1] + spot.fy * frame[3] + spot.oy).rounded(.down))
            guard x >= 0, x < width, y >= 0, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label + "Samples_" + name, values, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              cells: [(String, [Spot])] = [], steps: Int = 0,
                              dark: Bool = false, tag: String = "") {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
        journal.fire = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let label = tag + "step" + String(step)
        if journal.frames.isEmpty { r.record(label + "Frames", journal.frames) }
        else { r.record(label + "Frames", journal.frames, as: .geometry) }
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !journal.values.isEmpty { r.record(label + "Values", journal.values) }
        if !journal.log.isEmpty { r.record(label + "Log", journal.log) }
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames)
    }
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


@MainActor
private func picture(_ width: Int, _ height: Int, _ mode: UIImage.RenderingMode) -> UIImage {
    var bytes: [UInt8] = []
    for _ in 0..<(width * height) { bytes += [40, 120, 210, 255] }
    let provider = CGDataProvider(data: Data(bytes) as CFData)!
    let image = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                        bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                        bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                        provider: provider, decode: nil, shouldInterpolate: false, intent: .defaultIntent)!
    return UIImage(cgImage: image, scale: 1, orientation: .up).withRenderingMode(mode)
}

@MainActor
func probe_SwiftUI_Buttons_image_label_unbordered_states(_ r: Recorder) {
    let names = ["plainOwn", "plainMasked", "plainDisabled", "plainDestructive", "borderlessOwn", "borderlessMasked",
                 "borderlessDisabled", "borderlessDestructive", "borderedDisabled", "borderedDestructive"]
    observe(r, VStack(spacing: 10) {
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysOriginal)) }.buttonStyle(.plain).measured("plainOwn")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }.buttonStyle(.plain).measured("plainMasked")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysOriginal)) }.buttonStyle(.plain).disabled(true)
            .measured("plainDisabled")
        Button(role: .destructive, action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }.buttonStyle(.plain)
            .measured("plainDestructive")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysOriginal)) }.buttonStyle(.borderless)
            .measured("borderlessOwn")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }.buttonStyle(.borderless)
            .measured("borderlessMasked")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }.buttonStyle(.borderless).disabled(true)
            .measured("borderlessDisabled")
        Button(role: .destructive, action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }
            .buttonStyle(.borderless).measured("borderlessDestructive")
        Button(action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }.buttonStyle(.bordered).disabled(true)
            .measured("borderedDisabled")
        Button(role: .destructive, action: {}) { Image(uiImage: picture(44, 26, .alwaysTemplate)) }
            .buttonStyle(.bordered).measured("borderedDestructive")
    }, cells: names.map { ($0, [.middle]) })
}
