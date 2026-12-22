// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]
}

private extension View {
    func measured(_ name: String) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

private struct Pixels {
    let bytes: [UInt8]
    let width: Int
    let height: Int

    func rgba(_ x: Int, _ y: Int) -> [Double] {
        let offset = (y * width + x) * 4
        return [Double(bytes[offset]) / 255, Double(bytes[offset + 1]) / 255,
                Double(bytes[offset + 2]) / 255, Double(bytes[offset + 3]) / 255]
    }
}

private func luminance(_ bytes: UnsafeBufferPointer<UInt8>, _ offset: Int) -> Double {
    (0.299 * Double(bytes[offset]) + 0.587 * Double(bytes[offset + 1]) + 0.114 * Double(bytes[offset + 2])) / 255
}

private let scale = 2

@MainActor
private func render(_ view: UIView) -> Pixels? {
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
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    guard width > 0, height > 0, let cg = output.cgImage else { return nil }
    let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
        guard let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8,
                                      bytesPerRow: width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
        return true
    }
    return drawn ? Pixels(bytes: bytes, width: width, height: height) : nil
}

/// Records the box of what differs from the background within a region, its darkest point
/// (lightest in the dark style), and a background point at the same height beside it.
@MainActor
private func inspect(_ r: Recorder, _ key: String, _ pixels: Pixels, left: Double, top: Double,
                     right: Double, bottom: Double, dark: Bool) {
    let x0 = max(0, Int(left * Double(scale)))
    let x1 = min(pixels.width, Int(right * Double(scale)))
    let y0 = max(0, Int(top * Double(scale)))
    let y1 = min(pixels.height, Int(bottom * Double(scale)))
    guard x0 < x1, y0 < y1 else { r.record(key + "Ink", "no region"); return }
    var minX = x1, maxX = x0, minY = y1, maxY = y0
    var extreme: (value: Double, x: Int, y: Int)?
    pixels.bytes.withUnsafeBufferPointer { bytes in
        let background = luminance(bytes, ((y0 + y1) / 2 * pixels.width + 2 * scale) * 4)
        var y = y0
        while y < y1 {
            var count = 0, first = x1, last = x0
            var best = 0.0, bestX = 0
            var offset = (y * pixels.width + x0) * 4
            var x = x0
            while x < x1 {
                let value = luminance(bytes, offset)
                if abs(value - background) > 0.15 {
                    if count == 0 || (dark ? value > best : value < best) {
                        best = value
                        bestX = x
                    }
                    count += 1
                    first = min(first, x)
                    last = x + 1
                }
                x += 1
                offset += 4
            }
            // A line across most of the screen is a separator, not text.
            if count > 0 && count <= 300 * scale {
                minX = min(minX, first)
                maxX = max(maxX, last)
                minY = min(minY, y)
                maxY = max(maxY, y + 1)
                if extreme == nil || (dark ? best > extreme!.value : best < extreme!.value) {
                    extreme = (best, bestX, y)
                }
            }
            y += 1
        }
    }
    guard let extreme else { r.record(key + "Ink", "none"); return }
    let unit = Double(scale)
    r.record(key + "Ink", [Double(minX) / unit, Double(minY) / unit,
                           Double(maxX - minX) / unit, Double(maxY - minY) / unit], as: .geometry)
    let beside = min(pixels.width - 1, maxX + 12 * scale)
    r.record(key + "Colors", [pixels.rgba(extreme.x, extreme.y), pixels.rgba(beside, (minY + maxY) / 2)], as: .sample)
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ prefix: String, _ root: V, dark: Bool, height: CGFloat,
                              read: (Recorder, String, Pixels, [String: CGRect], Double) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: height))
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
    let frames = journal.frames.mapValues { [Double($0.minX), Double($0.minY), Double($0.width), Double($0.height)] }
    r.record(prefix + "Frames", frames, as: frames.isEmpty ? .value : .geometry)
    guard let pixels = render(host.view) else { r.record(prefix + "PixelsAvailable", false); return }
    read(r, prefix, pixels, journal.frames, Double(window.safeAreaInsets.top))
}

/// Inspects the header region that lies between two measured rows.
@MainActor
private func header(_ r: Recorder, _ key: String, _ pixels: Pixels, _ frames: [String: CGRect],
                    after: String?, before: String, safeTop: Double, dark: Bool) {
    guard let next = frames[before] else { r.record(key + "Ink", "row missing"); return }
    var top = safeTop
    if let after {
        guard let previous = frames[after] else { r.record(key + "Ink", "row missing"); return }
        top = Double(previous.maxY) + 2
    }
    inspect(r, key, pixels, left: 8, top: top, right: Double(pixels.width / scale) - 8,
            bottom: Double(next.minY) - 2, dark: dark)
}

@MainActor
func probe_SwiftUI_SystemFont_saffron_otter_winter_basin(_ r: Recorder) {
    let title: String = "Lively Bright Depth"
    let own = List {
        Section {
            Text(verbatim: "One").measured("first")
        } header: {
            Text(verbatim: title).font(.title2).foregroundStyle(.blue).measured("textHeader")
        }
    }
    .listStyle(PlainListStyle())
    observe(r, "own", own, dark: false, height: 220) { r, prefix, pixels, frames, safeTop in
        header(r, prefix + "TextHeader", pixels, frames, after: nil, before: "first", safeTop: safeTop, dark: false)
    }
    let sections = List {
        Section(title) {
            Text(verbatim: "One").measured("first")
        }
        Section {
            Text(verbatim: "Two").measured("second")
        } header: {
            Text(verbatim: title).measured("textHeader")
        }
    }
    .listStyle(PlainListStyle())
    let read: (Recorder, String, Pixels, [String: CGRect], Double) -> Void = { r, prefix, pixels, frames, safeTop in
        header(r, prefix + "StringHeader", pixels, frames, after: nil, before: "first", safeTop: safeTop, dark: false)
        header(r, prefix + "TextHeader", pixels, frames, after: "first", before: "second", safeTop: safeTop, dark: false)
    }
    observe(r, "listFont", sections.font(.title2), dark: false, height: 360, read: read)
    observe(r, "listColor", sections.foregroundStyle(.blue), dark: false, height: 360, read: read)
}
