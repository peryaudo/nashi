// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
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
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light,
                              inspect: (UIWindow, [String: [Double]]) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated { journal.frames = found }
        })
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
    inspect(window, journal.frames)
}

@MainActor
private func record(_ r: Recorder, _ key: String, _ frames: [String: [Double]]) {
    r.record(key + "Count", frames.count)
    if !frames.isEmpty { r.record(key, frames, as: .geometry) }
}

// The hierarchy drawn at three pixels per point.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func at(_ x: Int, _ y: Int) -> [Int] {
        guard x >= 0, x < width, y >= 0, y < height else { return [0, 0, 0, 0] }
        let offset = y * stride + x * 4
        return [Int(bytes[offset]), Int(bytes[offset + 1]), Int(bytes[offset + 2]), Int(bytes[offset + 3])]
    }
}

@MainActor
private func draw(_ view: UIView) -> Canvas? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return nil }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let stride = context.bytesPerRow
    let pointer = data.assumingMemoryBound(to: UInt8.self)
    let bytes = Array(UnsafeBufferPointer(start: pointer, count: stride * height))
    withExtendedLifetime(context) {}
    return Canvas(width: width, height: height, stride: stride, bytes: bytes)
}

// The pixel of a frame that differs most from the ground beside it: on a light ground the darkest
// point of dark content. The ground is read above the frame; no shape of the drawing is recorded.
@MainActor
private func strongest(_ r: Recorder, _ key: String, _ canvas: Canvas, _ frame: [Double]) {
    let left = Int(frame[0] * 3)
    let top = Int(frame[1] * 3)
    let right = Int((frame[0] + frame[2]) * 3)
    let bottom = Int((frame[1] + frame[3]) * 3)
    let ground = canvas.at((left + right) / 2, top - 9)
    var best = ground
    var amount = 0
    var y = top
    while y < bottom {
        var x = left
        while x < right {
            let pixel = canvas.at(x, y)
            let found = abs(pixel[0] - ground[0]) + abs(pixel[1] - ground[1]) + abs(pixel[2] - ground[2])
            if found > amount {
                amount = found
                best = pixel
            }
            x += 1
        }
        y += 1
    }
    r.record(key + "Ground", ground.map { Double($0) / 255 }, as: .sample)
    r.record(key + "HasInk", amount > 12)
    r.record(key + "Color", best.map { Double($0) / 255 }, as: .sample)
}

// The bar's trailing end with one tinted symbol button, drawn after the bar has settled.
@MainActor
private func barDrawing(_ tint: Color, _ style: UIUserInterfaceStyle,
                        _ inspect: (Canvas, [Double]) -> Void) {
    present(NavigationStack {
        Color.clear.toolbar {
            ToolbarItem(placement: .automatic) {
                Button(action: {}) { Image(systemName: "circle.fill") }.tint(tint)
            }
        }
    }, style: style) { window, _ in
        ProbeRunLoop.run(for: 0.2)
        guard let canvas = draw(window) else { return }
        let top = Double(window.safeAreaInsets.top)
        let width = Double(window.bounds.width)
        inspect(canvas, [width - 110, top, 110, 54])
    }
}

// The pixel at the symbol's middle. A drawing of the same layout in a color far from the bar's
// (white on the dark bar, black on the light one) says where that is, so that a tint close to the
// bar's color is read from the symbol too.
@MainActor
private func sampleTint(_ r: Recorder, _ tint: Color, _ style: UIUserInterfaceStyle) {
    let contrast = Color(style == .dark ? UIColor.white : UIColor.black)
    var middle: (Int, Int)?
    barDrawing(contrast, style) { canvas, area in
        let ground = canvas.at(Int(area[0] * 3) + 3, Int(area[1] * 3) - 9)
        var xs: [Int] = []
        var ys: [Int] = []
        for y in Int(area[1] * 3)..<Int((area[1] + area[3]) * 3) {
            for x in Int(area[0] * 3)..<Int((area[0] + area[2]) * 3) {
                let pixel = canvas.at(x, y)
                if abs(pixel[0] - ground[0]) + abs(pixel[1] - ground[1]) + abs(pixel[2] - ground[2]) > 450 {
                    xs.append(x)
                    ys.append(y)
                }
            }
        }
        if let left = xs.min(), let right = xs.max(), let upper = ys.min(), let lower = ys.max() {
            middle = ((left + right) / 2, (upper + lower) / 2)
        }
    }
    r.record("located", middle != nil)
    barDrawing(tint, style) { canvas, area in
        if let middle {
            r.record("middleColor", canvas.at(middle.0, middle.1).map { Double($0) / 255 }, as: .sample)
        }
        strongest(r, "item", canvas, area)
    }
}

@MainActor
func probe_SwiftUI_SymbolImages_toolbar_tint_custom_light(_ r: Recorder) {
    sampleTint(r, Color(UIColor(red: 0.6, green: 0.35, blue: 0.15, alpha: 1)), .light)
}
