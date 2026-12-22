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
                           cells: [String], frames: [String: [Double]], points: [(Int, Int)],
                           moved: [String: [(Int, Int)]]) {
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
        let values = (moved[name] ?? points).map { dx, dy -> [Double] in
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
                              cells: [String], points: [(Int, Int)], moved: [String: [(Int, Int)]] = [:],
                              steps: Int = 0) {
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
        capturePixels(r, label, host.view, cells: cells, frames: journal.frames,
                      points: points, moved: moved)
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
func probe_SwiftUI_Shapes_kestrel_above_orchard(_ r: Recorder) {
    let ink = paint(0.7, 0.4, 0.1)
    let root = VStack(spacing: 24) {
        HStack(spacing: 24) {
            Nested(margin: 4, hole: 30).fill(ink, style: FillStyle(eoFill: true))
                .frame(width: 90, height: 90).measured("evenOdd")
            Nested(margin: 4, hole: 30).fill(ink)
                .frame(width: 90, height: 90).measured("standard")
        }
        HStack(spacing: 24) {
            RoundedRectangle(cornerRadius: 36, style: .circular).inset(by: 12).fill(ink)
                .frame(width: 90, height: 90).measured("rounded")
            Rectangle().inset(by: 15).fill(ink).frame(width: 90, height: 90).measured("narrowed")
        }
    }
    observe(r, root, cells: ["evenOdd", "standard", "rounded", "narrowed"],
            points: [(1, 45), (8, 45), (16, 16), (21, 21), (25, 25), (45, 8), (45, 20), (45, 45), (72, 72),
                     (82, 45), (87, 87)],
            moved: ["evenOdd": [(0, 45), (8, 45), (16, 16), (21, 21), (25, 25), (45, 8), (45, 20), (45, 45), (72, 72), (82, 45), (88, 87)],
                    "standard": [(0, 45), (8, 45), (16, 16), (21, 21), (25, 25), (45, 8), (45, 20), (45, 45), (72, 72), (82, 45), (88, 87)],
                    "rounded": [(1, 45), (8, 45), (16, 16), (21, 21), (25, 25), (45, 8), (45, 20), (45, 45), (73, 73), (82, 45), (87, 87)],
                    "narrowed": [(1, 45), (8, 45), (18, 18), (21, 21), (25, 25), (45, 8), (45, 20), (45, 45), (71, 71), (82, 45), (87, 87)]])
}
