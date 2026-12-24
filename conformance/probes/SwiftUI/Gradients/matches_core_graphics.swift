// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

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
    var advance: (() -> Void)?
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

// Each point is relative to the top left of its measured cell, in points. A cell named
// "screen" is the hosting view itself.
@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [(String, [(Int, Int)])], frames: [String: [Double]]) {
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
    for (name, points) in cells {
        guard let frame = name == "screen" ? [0, 0, 0, 0] : frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let values = points.map { dx, dy -> [Double] in
            let x = Int(frame[0].rounded(.down)) + dx
            let y = Int(frame[1].rounded(.down)) + dy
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
                              cells: [(String, [(Int, Int)])], steps: Int = 0,
                              prefix: String = "", counts: Bool = false) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let label = prefix + "step" + String(step)
        r.record(label + "Frames", journal.frames, as: .geometry)
        if counts { r.record(label + "Counts", journal.counts) }
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames)
    }
}

@MainActor
func probe_SwiftUI_Gradients_matches_core_graphics(_ r: Recorder) {
    let first: [CGFloat] = [0, 0, 0, 1]
    let second: [CGFloat] = [1, 1, 1, 1]
    let start = paint(first[0], first[1], first[2])
    let end = paint(second[0], second[1], second[2])
    let root = VStack(spacing: 10) {
        Rectangle().fill(LinearGradient(colors: [start, end], startPoint: .leading, endPoint: .trailing))
            .frame(width: 320, height: 20).measured("linear")
        Rectangle().fill(RadialGradient(colors: [start, end], center: .leading, startRadius: 0, endRadius: 320))
            .frame(width: 320, height: 20).measured("radial")
    }
    observe(r, root, cells: [("linear", [(1, 10), (3, 10), (7, 10), (12, 10), (18, 10), (25, 10), (33, 10), (41, 10), (80, 10), (106, 10), (160, 10), (213, 10), (240, 10), (279, 10), (295, 10), (308, 10), (318, 10)]), ("radial", [(1, 10), (3, 10), (7, 10), (12, 10), (18, 10), (25, 10), (33, 10), (41, 10), (80, 10), (106, 10), (160, 10), (213, 10), (240, 10), (279, 10), (295, 10), (308, 10), (318, 10)])])

    let width = 320
    let height = 20
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let gradient = CGGradient(colorSpace: space, colorComponents: first + second,
                                    locations: [0, 1], count: 2) else {
        r.record("gradientCreated", false)
        return
    }
    for radial in [false, true] {
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(data: buffer.baseAddress, width: width, height: height,
                                          bitsPerComponent: 8, bytesPerRow: width * 4, space: space,
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return }
            if radial {
                let middle = CGPoint(x: 0, y: 10)
                context.drawRadialGradient(gradient, startCenter: middle, startRadius: 0,
                                           endCenter: middle, endRadius: 320, options: [])
            } else {
                context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: 10),
                                           end: CGPoint(x: 320, y: 10), options: [])
            }
        }
        let samples = [1, 3, 7, 12, 18, 25, 33, 41, 80, 106, 160, 213, 240, 279, 295, 308, 318].map { x -> [Double] in
            let offset = ((height - 1 - 10) * width + x) * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(radial ? "coreRadial" : "coreLinear", samples, as: .sample)
    }
}
