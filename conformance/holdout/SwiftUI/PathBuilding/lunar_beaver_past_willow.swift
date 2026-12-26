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

// Each point is relative to the top left of the measured cell, in points.
@MainActor
private func capture(_ r: Recorder, _ view: UIView, cells: [String], frames: [String: [Double]], points: [(Int, Int)]) {
    let scale = view.window?.screen.scale ?? 1
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: cg.width, height: cg.height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record("pixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: cg.width, height: cg.height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for name in cells {
        guard let frame = frames[name] else {
            r.record("missing_" + name, true)
            continue
        }
        let samples = points.map { dx, dy -> [Double] in
            let x = Int((CGFloat(frame[0] + Double(dx)) * scale).rounded(.down))
            let y = Int((CGFloat(frame[1] + Double(dy)) * scale).rounded(.down))
            guard x >= 0, x < cg.width, y >= 0, y < cg.height else { return [] }
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        r.record("samples_" + name, samples, as: .sample)
    }
    withExtendedLifetime(context) {}
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, cells: [String], points: [(Int, Int)]) {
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
    r.record("frames", journal.frames, as: .geometry)
    capture(r, host.view, cells: cells, frames: journal.frames, points: points)
}

@MainActor
func probe_SwiftUI_PathBuilding_lunar_beaver_past_willow(_ r: Recorder) {
    func ring(_ fraction: CGFloat, _ cap: CGLineCap, _ name: String) -> some View {
        Circle().trim(from: 0, to: fraction)
            .stroke(paint(0.6, 0.2, 0.5), style: StrokeStyle(lineWidth: 14, lineCap: cap))
            .frame(width: 90, height: 120).measured(name)
    }
    let root = VStack(spacing: 30) {
        ring(0.3, .round, "short")
        ring(0.85, .butt, "long")
    }
    observe(r, root, cells: ["short", "long"],
            points: [(77, 92), (13, 92), (13, 28), (77, 28), (89, 60), (88, 54), (88, 66), (45, 105), (45, 15), (45, 60)])
}
