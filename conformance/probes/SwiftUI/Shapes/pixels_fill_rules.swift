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

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

// Each point is relative to the top left of every measured cell, in points.
@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [String], frames: [String: [Double]], points: [(Int, Int)]) {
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
    for name in cells {
        guard let frame = frames[name] else {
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
                              cells: [String], points: [(Int, Int)], steps: Int = 0) {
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
        let label = "step" + String(step)
        r.record(label + "Frames", journal.frames, as: .geometry)
        r.snapshotCurrent(label + "Tree", host.view)
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames, points: points)
    }
}

private struct Nested: Shape {
    let margin: CGFloat
    let hole: CGFloat
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.addRect(rect.insetBy(dx: margin, dy: margin))
        path.addRect(rect.insetBy(dx: hole, dy: hole))
        return path
    }
}

@MainActor
func probe_SwiftUI_Shapes_pixels_fill_rules(_ r: Recorder) {
    let blue = paint(0.1, 0.3, 0.8)
    let outline = Path { path in
        path.addRect(CGRect(x: 6, y: 6, width: 68, height: 68))
        path.addRect(CGRect(x: 24, y: 24, width: 32, height: 32))
    }
    let root = VStack(spacing: 20) {
        HStack(spacing: 20) {
            Nested(margin: 6, hole: 24).fill(blue, style: FillStyle(eoFill: false))
                .frame(width: 80, height: 80).measured("shapeNonzero")
            Nested(margin: 6, hole: 24).fill(blue, style: FillStyle(eoFill: true))
                .frame(width: 80, height: 80).measured("shapeEvenOdd")
        }
        HStack(spacing: 20) {
            outline.fill(blue, style: FillStyle(eoFill: false))
                .frame(width: 80, height: 80).measured("pathNonzero")
            outline.fill(blue, style: FillStyle(eoFill: true))
                .frame(width: 80, height: 80).measured("pathEvenOdd")
        }
    }
    observe(r, root, cells: ["shapeNonzero", "shapeEvenOdd", "pathNonzero", "pathEvenOdd"],
            points: [(2, 2), (2, 40), (10, 10), (12, 40), (40, 12), (68, 40), (40, 68),
                     (40, 40), (28, 28), (50, 50), (77, 77)])
}
