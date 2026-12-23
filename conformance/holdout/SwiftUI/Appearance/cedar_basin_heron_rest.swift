// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// Pixels of an offscreen hierarchy drawing at three pixels per point.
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

    func unit(_ x: Int, _ y: Int) -> [Double] {
        at(x, y).map { (Double($0) / 255 * 1_000_000).rounded() / 1_000_000 }
    }

    /// The pixel that holds the point.
    func point(_ x: Double, _ y: Double) -> [Double] { unit(Int(x * 3), Int(y * 3)) }

    /// The pixel with the largest sum of color components in a box given in points.
    func brightest(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> [Double] {
        var found = (sum: -1, x: 0, y: 0)
        for row in Int(y * 3)..<max(Int(y * 3) + 1, Int((y + h) * 3)) {
            for column in Int(x * 3)..<max(Int(x * 3) + 1, Int((x + w) * 3)) {
                let pixel = at(column, row)
                let sum = pixel[0] + pixel[1] + pixel[2]
                if sum > found.sum { found = (sum, column, row) }
            }
        }
        return unit(found.x, found.y)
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

// Shows the view in a window of the dark style and hands the settled window over.
@MainActor
private func present<V: View>(_ root: V, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .dark
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    inspect(window)
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
}

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private extension View {
    // Keeps the view's frame in the window under the name.
    func measured(_ name: String, _ journal: Journal) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated {
                for (key, value) in found { journal.frames[key] = value }
            }
        }
    }
}

@MainActor
func probe_SwiftUI_Appearance_cedar_basin_heron_rest(_ r: Recorder) {
    let journal = Journal()
    let root = VStack(spacing: 40) {
        Toggle(isOn: .constant(true)) { Text("On") }.frame(width: 300).measured("on", journal)
        Toggle(isOn: .constant(false)) { Text("Off") }.frame(width: 300).measured("off", journal)
        Slider(value: .constant(0.25)).frame(width: 300).measured("slider", journal)
    }
    present(root) { window in
        guard let on = journal.frames["on"], let off = journal.frames["off"], let slider = journal.frames["slider"],
              let canvas = draw(window) else {
            r.record("sampled", false)
            return
        }
        // Points 12, 32 and 50 before the trailing end of each switch: track or thumb by the state.
        for (name, frame) in [("on", on), ("off", off)] {
            for inset in [12, 32, 50] {
                r.record(name + "Before" + String(inset),
                         canvas.point(Double(frame.maxX) - Double(inset), Double(frame.midY)), as: .sample)
            }
        }
        r.record("sliderThumb", canvas.point(Double(slider.minX) + 84, Double(slider.midY)), as: .sample)
        r.record("sliderFilled", canvas.point(Double(slider.minX) + 30, Double(slider.midY)), as: .sample)
        r.record("sliderUnfilled", canvas.point(Double(slider.maxX) - 90, Double(slider.midY)), as: .sample)
    }
}
