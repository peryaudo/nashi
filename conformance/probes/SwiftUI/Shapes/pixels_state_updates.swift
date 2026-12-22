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

private struct Drawn: Shape {
    let text: String
    func path(in rect: CGRect) -> Path { Path(text) ?? Path() }
}

private struct Root: View {
    let journal: Journal
    @State private var changed = false

    var body: some View {
        journal.advance = { changed.toggle() }
        let blue = paint(0.1, 0.2, 0.8)
        let dynamic = Color(UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.9, green: 0.6, blue: 0.1, alpha: 1)
                : UIColor(red: 0.2, green: 0.6, blue: 0.2, alpha: 1)
        })
        return VStack(spacing: 30) {
            HStack(spacing: 30) {
                Rectangle().inset(by: changed ? 20 : 0).fill(blue)
                    .frame(width: 80, height: 80).measured("shape")
                Rectangle().fill(changed ? paint(0.8, 0.1, 0.1) : blue)
                    .frame(width: 80, height: 80).measured("color")
            }
            HStack(spacing: 30) {
                Nested(margin: 6, hole: 24).fill(blue, style: FillStyle(eoFill: changed))
                    .frame(width: 80, height: 80).measured("rule")
                Rectangle().stroke(blue, style: StrokeStyle(lineWidth: changed ? 24 : 8))
                    .frame(width: 80, height: 80).measured("width")
            }
            HStack(spacing: 30) {
                Drawn(text: "4 40 m 76 40 l")
                    .stroke(blue, style: StrokeStyle(lineWidth: 12, dash: [16, 12], dashPhase: changed ? 14 : 0))
                    .frame(width: 80, height: 80).measured("phase")
                Rectangle().fill(dynamic).frame(width: 80, height: 80)
                    .environment(\.colorScheme, changed ? .dark : .light)
                    .measured("scheme")
            }
        }
    }
}

@MainActor
func probe_SwiftUI_Shapes_pixels_state_updates(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal,
            cells: ["shape", "color", "rule", "width", "phase", "scheme"],
            points: [(2, 40), (14, 40), (8, 8), (26, 40), (40, 40), (-8, 40), (10, 40), (22, 40)],
            moved: ["width": [(0, 40), (14, 40), (8, 8), (26, 40), (40, 40), (-8, 40), (8, 40), (22, 40)]],
            steps: 2)
}
