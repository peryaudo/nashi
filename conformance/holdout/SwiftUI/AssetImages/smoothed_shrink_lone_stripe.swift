// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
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

@MainActor
private func capturePixels(_ r: Recorder, _ label: String, _ view: UIView,
                           cells: [String], frames: [String: [Double]], points: [(Double, Double)]) {
    let scale = 3
    let format = UIGraphicsImageRendererFormat()
    format.scale = CGFloat(scale)
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * scale
    let height = Int(size.height) * scale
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
    for name in cells {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let values = points.map { fx, fy -> [Double] in
            let x = Int(((frame[0] + fx * frame[2]) * Double(scale)).rounded(.down))
            let y = Int(((frame[1] + fy * frame[3]) * Double(scale)).rounded(.down))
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
                              cells: [String] = [], points: [(Double, Double)] = [], steps: Int = 0,
                              dark: Bool = false, fit: CGSize? = nil) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = dark ? .dark : .light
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
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !cells.isEmpty {
            capturePixels(r, label, host.view, cells: cells, frames: journal.frames, points: points)
        }
    }
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record("fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_AssetImages_smoothed_shrink_lone_stripe(_ r: Recorder) {
    let journal = Journal()
    var bytes = [UInt8]()
    for _ in 0..<84 {
        for x in 0..<84 {
            let v: UInt8 = x == 41 ? 230 : 25
            bytes += [v, v, v, 255]
        }
    }
    let cg = CGImage(width: 84, height: 84, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: 336,
                     space: CGColorSpace(name: CGColorSpace.sRGB)!,
                     bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                     provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                     shouldInterpolate: true, intent: .defaultIntent)!
    let image = Image(uiImage: UIImage(cgImage: cg, scale: 1, orientation: .up)).interpolation(.high).resizable()
    let root = VStack(alignment: .leading, spacing: 5) {
        image.frame(width: 8, height: 8).measured("wider")
        image.frame(width: 4, height: 4).measured("narrower")
    }.frame(width: 200, height: 100, alignment: .topLeading)
    observe(r, root, journal: journal, cells: ["wider", "narrower"],
            points: (0..<24).map { ((Double($0) + 0.5) / 24, 0.5) })
}
