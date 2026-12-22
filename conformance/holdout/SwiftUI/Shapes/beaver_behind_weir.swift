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

private struct Drawn: Shape {
    let text: String
    func path(in rect: CGRect) -> Path { Path(text) ?? Path() }
}

@MainActor
func probe_SwiftUI_Shapes_beaver_behind_weir(_ r: Recorder) {
    func stroked(_ text: String, _ style: StrokeStyle, _ name: String) -> some View {
        Drawn(text: text).stroke(paint(0.2, 0.5, 0.7), style: style)
            .frame(width: 80, height: 80).measured(name)
    }
    let bend = "60 60 m 60 24 l 20 24 l"
    let line = "16 40 m 64 40 l"
    let root = VStack(spacing: 20) {
        HStack(spacing: 20) {
            stroked(line, StrokeStyle(lineWidth: 20, lineCap: .square), "squared")
            stroked(line, StrokeStyle(lineWidth: 20, lineCap: .round), "domed")
        }
        HStack(spacing: 20) {
            stroked(bend, StrokeStyle(lineWidth: 20, lineJoin: .bevel), "cut")
            stroked(bend, StrokeStyle(lineWidth: 20, lineJoin: .miter), "sharp")
        }
        HStack(spacing: 20) {
            stroked(line, StrokeStyle(lineWidth: 10, dash: [12, 12]), "broken")
            stroked(line, StrokeStyle(lineWidth: 10, dash: [12, 12], dashPhase: 12), "offset")
        }
    }
    observe(r, root, cells: ["squared", "domed", "cut", "sharp", "broken", "offset"],
            points: [(9, 40), (7, 32), (22, 40), (34, 40), (46, 40), (58, 40), (71, 40), (40, 24),
                     (40, 55), (60, 45), (68, 16), (64, 20), (40, 40)],
            moved: ["squared": [(9, 40), (9, 33), (22, 40), (34, 40), (46, 40), (58, 40), (70, 40), (40, 24), (40, 55), (60, 45), (68, 16), (64, 20), (40, 40)],
                    "domed": [(9, 40), (5, 31), (22, 40), (34, 40), (46, 40), (58, 40), (70, 40), (40, 24), (40, 55), (60, 45), (68, 16), (64, 20), (40, 40)],
                    "cut": [(9, 40), (7, 32), (22, 40), (34, 40), (46, 40), (58, 40), (73, 40), (40, 24), (40, 55), (60, 45), (68, 16), (62, 21), (40, 40)],
                    "sharp": [(9, 40), (7, 32), (22, 40), (34, 40), (46, 40), (58, 40), (73, 40), (40, 24), (40, 55), (60, 45), (66, 17), (64, 20), (40, 40)],
                    "broken": [(9, 40), (7, 32), (22, 40), (34, 40), (46, 40), (58, 40), (71, 40), (40, 24), (40, 55), (60, 45), (68, 16), (64, 20), (43, 40)],
                    "offset": [(9, 40), (7, 32), (22, 40), (34, 40), (46, 40), (58, 40), (71, 40), (40, 24), (40, 55), (60, 48), (68, 16), (64, 20), (43, 40)]])
}
