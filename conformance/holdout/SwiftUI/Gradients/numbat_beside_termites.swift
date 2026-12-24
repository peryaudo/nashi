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
private func fit<V: View>(_ view: V, _ size: CGSize) -> [Double] {
    let host = UIHostingController(rootView: view)
    let result = host.sizeThatFits(in: size)
    return [Double(result.width), Double(result.height)]
}

@MainActor
func probe_SwiftUI_Gradients_numbat_beside_termites(_ r: Recorder) {
    let linear = LinearGradient(colors: [Color.black, Color.white], startPoint: .top, endPoint: .bottom)
    let radial = RadialGradient(colors: [Color.black, Color.white], center: .center, startRadius: 0, endRadius: 40)
    let proposals: [(String, CGSize)] = [("finite", CGSize(width: 45, height: 210)), ("zero", .zero),
                                         ("unbounded", CGSize(width: CGFloat.infinity, height: CGFloat.infinity))]
    for (name, proposal) in proposals {
        r.record(name + "Linear", fit(linear, proposal).map { $0.isFinite ? $0 : -1 })
        r.record(name + "Radial", fit(radial, proposal).map { $0.isFinite ? $0 : -1 })
        r.record(name + "Color", fit(Color.black, proposal).map { $0.isFinite ? $0 : -1 })
    }
    let journal = Journal()
    let root = HStack(spacing: 4) {
        linear.measured("linear")
        radial.measured("radial")
        Color.black.measured("color")
        linear.frame(width: 36, height: 64).measured("fixed")
    }
    .frame(width: 300, height: 100)
    observe(r, root, journal: journal, cells: [("fixed", [(5, 5), (18, 32)]), ("radial", [(10, 50)])])
    let host = UIHostingController(rootView: linear.frame(width: 36, height: 64))
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.snapshotCurrent("linearTree", host.view)
    let colorHost = UIHostingController(rootView: Color.black.frame(width: 36, height: 64))
    window.rootViewController = colorHost
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    r.snapshotCurrent("colorTree", colorHost.view)
}
