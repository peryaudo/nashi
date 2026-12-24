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

// Records the measured frames and the pixels at the given window points.
@MainActor
private func display<V: View>(_ r: Recorder, _ root: V, points: [(Int, Int)],
                              style: UIUserInterfaceStyle = .light, label: String = "shown") {
    let journal = Journal()
    let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = style
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    if journal.frames.isEmpty { r.record(label + "Frames", journal.frames) }
    else { r.record(label + "Frames", journal.frames, as: .geometry) }
    let size = host.view.bounds.size
    let format = UIGraphicsImageRendererFormat()
    format.scale = 1
    format.opaque = false
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        host.view.drawHierarchy(in: host.view.bounds, afterScreenUpdates: true)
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
    let values = points.map { x, y -> [Double] in
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * context.bytesPerRow + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
    r.record(label + "Samples", values, as: .sample)
    withExtendedLifetime(context) {}
}

private func adaptive(_ light: (CGFloat, CGFloat, CGFloat), _ dark: (CGFloat, CGFloat, CGFloat)) -> UIColor {
    UIColor { traits in
        let value = traits.userInterfaceStyle == .dark ? dark : light
        return UIColor(red: value.0, green: value.1, blue: value.2, alpha: 1)
    }
}

@MainActor
func probe_SwiftUI_Color_view_adaptive_pixels(_ r: Recorder) {
    for (name, style) in [("light", UIUserInterfaceStyle.light), ("dark", UIUserInterfaceStyle.dark)] {
        display(r, VStack(spacing: 20) {
            Color(uiColor: adaptive((0.1, 0.5, 0.9), (0.9, 0.6, 0.1))).frame(width: 60, height: 60).measured("provider")
            Color.blue.frame(width: 60, height: 60).measured("blue")
            Color.primary.frame(width: 60, height: 60).measured("primary")
        }.padding(.leading, 70).padding(.top, 90)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading).ignoresSafeArea(),
            points: [(100, 120), (100, 200), (100, 280)], style: style, label: name)
    }
}
