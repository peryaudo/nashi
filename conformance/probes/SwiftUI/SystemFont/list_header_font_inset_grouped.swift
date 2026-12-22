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

// The screen's scale: drawing at it keeps glyph samples free of resampling.
private let scale = 3

/// Draws only the given region of the view, in whole points.
@MainActor
private func render(_ view: UIView, x: Int, y: Int, width: Int, height: Int) -> Pixels? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = CGFloat(scale)
    format.opaque = false
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: CGSize(width: width, height: height), format: format).image { _ in
        view.drawHierarchy(in: CGRect(x: CGFloat(-x), y: CGFloat(-y), width: view.bounds.width,
                                      height: view.bounds.height), afterScreenUpdates: true)
    }
    let columns = width * scale
    let rows = height * scale
    var bytes = [UInt8](repeating: 0, count: columns * rows * 4)
    guard let cg = output.cgImage else { return nil }
    let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
        guard let context = CGContext(data: buffer.baseAddress, width: columns, height: rows, bitsPerComponent: 8,
                                      bytesPerRow: columns * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: columns, height: rows))
        return true
    }
    return drawn ? Pixels(bytes: bytes, width: columns, height: rows) : nil
}

/// Records the box of what differs from the background within a region, its darkest point
/// (lightest in the dark style), and a background point at the same height beside it.
@MainActor
private func inspect(_ r: Recorder, _ key: String, _ view: UIView, left: Double, top: Double,
                     right: Double, bottom: Double, dark: Bool) {
    let originX = max(0, Int(left.rounded(.down)))
    let originY = max(0, Int(top.rounded(.down)))
    let endX = min(Int(view.bounds.width), Int(right.rounded(.up)))
    let endY = min(Int(view.bounds.height), Int(bottom.rounded(.up)))
    guard originX < endX, originY < endY else { r.record(key + "Ink", "no region"); return }
    guard let pixels = render(view, x: originX, y: originY, width: endX - originX, height: endY - originY) else {
        r.record(key + "PixelsAvailable", false)
        return
    }
    let x0 = 0, x1 = pixels.width, y0 = 0, y1 = pixels.height
    var minX = x1, maxX = x0, minY = y1, maxY = y0
    var extreme: (value: Double, x: Int, y: Int)?
    pixels.bytes.withUnsafeBufferPointer { bytes in
        let background = luminance(bytes, (y1 / 2 * pixels.width) * 4)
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
            if count > 0 && last - first <= 300 * scale {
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
    r.record(key + "Ink", [Double(originX) + Double(minX) / unit, Double(originY) + Double(minY) / unit,
                           Double(maxX - minX) / unit, Double(maxY - minY) / unit], as: .geometry)
    let beside = min(pixels.width - 1, maxX + 12 * scale)
    r.record(key + "Colors", [pixels.rgba(extreme.x, extreme.y), pixels.rgba(beside, (minY + maxY) / 2)], as: .sample)
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ prefix: String, _ root: V, dark: Bool, height: CGFloat,
                              read: (Recorder, String, UIView, [String: CGRect], Double) -> Void) {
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
    read(r, prefix, host.view, journal.frames, Double(window.safeAreaInsets.top))
}

/// Inspects the header region that lies between two measured rows.
@MainActor
private func header(_ r: Recorder, _ key: String, _ view: UIView, _ frames: [String: CGRect],
                    after: String?, before: String, safeTop: Double, dark: Bool) {
    guard let next = frames[before] else { r.record(key + "Ink", "row missing"); return }
    var top = safeTop
    if let after {
        guard let previous = frames[after] else { r.record(key + "Ink", "row missing"); return }
        top = Double(previous.maxY) + 22
    }
    inspect(r, key, view, left: 8, top: top, right: Double(view.bounds.width) - 8,
            bottom: Double(next.minY) - 2, dark: dark)
}

@MainActor
func probe_SwiftUI_SystemFont_list_header_font_inset_grouped(_ r: Recorder) {
    let title: String = "Highly Jumbled Fig"
    let list = List {
        Section(title) {
            Text(verbatim: title).font(.body).measured("body")
            Text(verbatim: title).font(.headline).measured("headline")
            Text(verbatim: title).font(.subheadline).measured("subheadline")
            Text(verbatim: title).font(.footnote).measured("footnote")
            Text(verbatim: title).font(.system(size: 17, weight: .regular)).measured("regular17")
            Text(verbatim: title).font(.system(size: 17, weight: .semibold)).measured("semibold17")
            Text(verbatim: title).font(.system(size: 13, weight: .regular)).measured("regular13")
            Text(verbatim: title).font(.system(size: 13, weight: .semibold)).measured("semibold13")
        }
        Section {
            Text(verbatim: "Row").measured("last")
        } header: {
            Text(verbatim: title).measured("textHeader")
        }
    }
    .listStyle(.insetGrouped)
    observe(r, "light", list, dark: false, height: 680) { r, prefix, view, frames, safeTop in
        header(r, prefix + "StringHeader", view, frames, after: nil, before: "body", safeTop: safeTop, dark: false)
        header(r, prefix + "TextHeader", view, frames, after: "semibold13", before: "last", safeTop: safeTop, dark: false)
        for name in ["body", "headline", "subheadline", "footnote", "regular17", "semibold17", "regular13", "semibold13"] {
            guard let frame = frames[name] else { r.record(prefix + name + "Ink", "row missing"); continue }
            inspect(r, prefix + name, view, left: Double(frame.minX) - 2, top: Double(frame.minY),
                    right: Double(frame.maxX) + 2, bottom: Double(frame.maxY), dark: false)
        }
    }
}
