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
        .onPreferenceChange(Frames.self) { journal.frames.merge($0, uniquingKeysWith: { _, new in new }) })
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

// Four solid quadrants: top left, top right, bottom left, bottom right, straight alpha.
private func bitmap(_ width: Int, _ height: Int, scale: CGFloat = 1,
                    _ colors: [[Int]] = [[210, 60, 20, 255], [30, 180, 90, 255],
                                         [40, 70, 220, 255], [180, 100, 20, 255]]) -> UIImage {
    var bytes = [UInt8]()
    for y in 0..<height {
        for x in 0..<width {
            let c = colors[(y < height / 2 ? 0 : 2) + (x < width / 2 ? 0 : 1)]
            bytes += [UInt8(c[0] * c[3] / 255), UInt8(c[1] * c[3] / 255), UInt8(c[2] * c[3] / 255), UInt8(c[3])]
        }
    }
    let cg = CGImage(width: width, height: height, bitsPerComponent: 8, bitsPerPixel: 32,
                     bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                     bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue),
                     provider: CGDataProvider(data: Data(bytes) as CFData)!, decode: nil,
                     shouldInterpolate: false, intent: .defaultIntent)!
    return UIImage(cgImage: cg, scale: scale, orientation: .up)
}

@MainActor
func probe_SwiftUI_AssetImages_named_template_and_original(_ r: Recorder) {
    let tint = Color(UIColor(red: 0.9, green: 0.5, blue: 0.1, alpha: 1))
    // No explicit mode: does a control's label draw the pixels, or a template of them? A template shows
    // the tint in the buttons and the accent color in the links.
    let automatic = Image(uiImage: bitmap(40, 40)).resizable()
    let original = Image(uiImage: bitmap(40, 40).withRenderingMode(.alwaysOriginal)).resizable()
    let journal = Journal()
    let root = NavigationStack {
        VStack(spacing: 10) {
            automatic.frame(width: 60, height: 60).measured("outside")
            Button(action: {}) { automatic.frame(width: 60, height: 60) }.tint(tint).measured("button")
            Button(action: {}) { automatic.renderingMode(nil).frame(width: 60, height: 60) }.tint(tint).measured("buttonNil")
            Button(action: {}) { original.frame(width: 60, height: 60) }.tint(tint).measured("buttonAlwaysOriginal")
            NavigationLink(value: 1) { automatic.frame(width: 60, height: 60) }.measured("link")
            NavigationLink(value: 2) { original.frame(width: 60, height: 60) }.measured("linkAlwaysOriginal")
        }
        .navigationDestination(for: Int.self) { _ in EmptyView() }
        .onPreferenceChange(Frames.self) { journal.frames.merge($0, uniquingKeysWith: { _, new in new }) }
    }
    observe(r, root, journal: journal,
            cells: ["outside", "button", "buttonNil", "buttonAlwaysOriginal", "link", "linkAlwaysOriginal"],
            points: [(0.25, 0.25), (0.75, 0.25), (0.25, 0.75), (0.75, 0.75)])
}
