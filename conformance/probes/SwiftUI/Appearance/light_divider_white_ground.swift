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

// Shows the view in a window of the given style and hands the settled window over.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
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

// Records a line across its direction: the pixel of the measured frame that differs most from the
// ground, a ground pixel six pixels before the frame, and how many pixels around it are not ground.
@MainActor
private func sample(_ r: Recorder, _ key: String, _ canvas: Canvas, _ frame: CGRect, horizontal: Bool) {
    let along = Int((horizontal ? frame.midX : frame.midY) * 3)
    let low = Int(((horizontal ? frame.minY : frame.minX) * 3).rounded(.down))
    let high = max(low + 1, Int(((horizontal ? frame.maxY : frame.maxX) * 3).rounded(.up)))
    func read(_ across: Int) -> [Int] {
        horizontal ? canvas.at(along, across) : canvas.at(across, along)
    }
    func unit(_ across: Int) -> [Double] {
        horizontal ? canvas.unit(along, across) : canvas.unit(across, along)
    }
    let ground = read(low - 6)
    func distance(_ across: Int) -> Int {
        zip(read(across), ground).reduce(0) { $0 + abs($1.0 - $1.1) }
    }
    var line = low
    for across in low..<high where distance(across) > distance(line) { line = across }
    r.record(key + "Pixel", unit(line), as: .sample)
    r.record(key + "Ground", unit(low - 6), as: .sample)
    r.record(key + "PixelsAcross", ((low - 6)..<(high + 6)).filter { distance($0) > 0 }.count)
    r.record(key + "Frame", [frame.minX, frame.minY, frame.width, frame.height].map {
        (Double($0) * 1_000_000).rounded() / 1_000_000
    }, as: .geometry)
}

@MainActor
func probe_SwiftUI_Appearance_light_divider_white_ground(_ r: Recorder) {
    let journal = Journal()
    // Each line is centered in an even frame, which puts its third of a point between two pixels.
    let lines = VStack(spacing: 0) {
        VStack { Divider().measured("horizontal", journal) }.frame(width: 200, height: 100)
        HStack { Divider().measured("vertical", journal) }.frame(width: 200, height: 100)
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background { Color.white.ignoresSafeArea() }
    present(lines, style: .light) { window in
        guard let across = journal.frames["horizontal"], let down = journal.frames["vertical"],
              let canvas = draw(window) else {
            r.record("lightSampled", false)
            return
        }
        sample(r, "horizontal", canvas, across, horizontal: true)
        sample(r, "vertical", canvas, down, horizontal: false)
    }
    present(lines, style: .dark) { window in
        guard let across = journal.frames["horizontal"], let canvas = draw(window) else {
            r.record("darkSampled", false)
            return
        }
        sample(r, "darkHorizontal", canvas, across, horizontal: true)
    }
}
