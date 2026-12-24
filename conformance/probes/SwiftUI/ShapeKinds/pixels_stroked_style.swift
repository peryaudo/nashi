// SPDX-License-Identifier: Apache-2.0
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

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: 1))
}

// Each point is relative to the top left of the named cell, in points.
@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           frames: [String: [Double]], samples: [(String, [(Int, Int)])]) {
    let format = UIGraphicsImageRendererFormat()
    let scale = view.window?.screen.scale ?? UIScreen.main.scale
    format.scale = scale
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width * scale)
    let height = Int(size.height * scale)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for (name, points) in samples {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let colors = points.map { dx, dy -> [Double] in
            let x = Int(((CGFloat(frame[0].rounded(.down) + Double(dx)) + 0.5) * scale).rounded(.down))
            let y = Int(((CGFloat(frame[1].rounded(.down) + Double(dy)) + 0.5) * scale).rounded(.down))
            guard x >= 0, x < width, y >= 0, y < height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record(label + "Samples_" + name, colors, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func sample<V: View>(_ r: Recorder, _ label: String, _ root: V,
                             samples: [(String, [(Int, Int)])]) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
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
    window.layoutIfNeeded()
    r.record(label + "Frames", journal.frames, as: .geometry)
    capturePixels(r, label, host.view, frames: journal.frames, samples: samples)
}

@MainActor
func probe_SwiftUI_ShapeKinds_pixels_stroked_style(_ r: Recorder) {
    let ink = paint(0.1, 0.6, 0.3)
    let root = VStack(spacing: 20) {
        Circle().stroke(style: StrokeStyle(lineWidth: 10)).frame(width: 80, height: 50).measured("bare")
        Circle().stroke(style: StrokeStyle(lineWidth: 10)).fill(ink).frame(width: 80, height: 50).measured("filled")
        Circle().stroke(style: StrokeStyle(lineWidth: 10)).fill(ink, style: FillStyle(eoFill: true)).frame(width: 80, height: 50).measured("evenOdd")
        Capsule().stroke(style: StrokeStyle(lineWidth: 10, dash: [18, 14])).fill(ink).frame(width: 80, height: 50).measured("dashed")
    }
    let points: [(Int, Int)] = [(12, 25), (17, 25), (22, 25), (30, 25), (40, 25), (57, 25), (62, 25), (68, 25), (40, -3), (40, 2), (40, 7), (40, 13), (40, 42), (40, 47), (40, 52)]
    sample(r, "shot", root, samples: [("bare", points), ("filled", points), ("evenOdd", points), ("dashed", points)])
    let pen = StrokeStyle(lineWidth: 60)
    let wide = VStack(spacing: 90) {
        Circle().stroke(style: pen).foregroundStyle(ink).frame(width: 80, height: 50).measured("bare")
        Circle().stroke(style: pen).fill(ink).frame(width: 80, height: 50).measured("filled")
        Circle().stroke(style: pen).fill(ink, style: FillStyle(eoFill: true)).frame(width: 80, height: 50).measured("evenOdd")
    }
    let inside: [(Int, Int)] = [(40, 25), (45, 25), (40, 15), (58, 25), (75, 25), (40, -20), (40, 70)]
    sample(r, "wide", wide, samples: [("bare", inside), ("filled", inside), ("evenOdd", inside)])
    let outline = Circle().stroke(style: pen).path(in: CGRect(x: 0, y: 0, width: 50, height: 50))
    let places: [CGPoint] = [CGPoint(x: 25, y: 25), CGPoint(x: 28, y: 27), CGPoint(x: 25, y: 12), CGPoint(x: 60, y: 25)]
    r.record("wideWinding", places.map { outline.contains($0) })
    r.record("wideEvenOdd", places.map { outline.contains($0, eoFill: true) })
}
