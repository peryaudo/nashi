// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// Pixels of an offscreen hierarchy drawing at three pixels per point.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func at(_ x: Int, _ y: Int) -> [Int] {
        guard x >= 0, x < width, y >= 0, y < height else { return [0, 0, 0, 0] }
        let offset = y * stride + x * 4
        return [Int(bytes[offset]), Int(bytes[offset + 1]), Int(bytes[offset + 2]), Int(bytes[offset + 3])]
    }
}

@MainActor
private func draw(_ view: UIView) -> Canvas? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 3
    let height = Int(size.height) * 3
    guard let image = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else { return nil }
    context.setBlendMode(.copy)
    context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
    let stride = context.bytesPerRow
    let pointer = data.assumingMemoryBound(to: UInt8.self)
    let bytes = Array(UnsafeBufferPointer(start: pointer, count: stride * height))
    withExtendedLifetime(context) {}
    return Canvas(width: width, height: height, stride: stride, bytes: bytes)
}

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var events: [String] = []
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated {
                for (key, value) in found { journal.frames[key] = value }
            }
        }
    }
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light, use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = style
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func numbers(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ journal: Journal) {
    let frames = journal.frames.mapValues(numbers)
    r.record(key, frames, as: frames.isEmpty ? .value : .geometry)
}

// The box of the pixels inside the rectangle that differ from the pixel at its left top, in points.
private func ink(_ canvas: Canvas, _ rect: CGRect) -> [Double] {
    let left = Int((rect.minX * 3).rounded()), right = Int((rect.maxX * 3).rounded())
    let top = Int((rect.minY * 3).rounded()), bottom = Int((rect.maxY * 3).rounded())
    guard left < right, top < bottom else { return [] }
    let ground = canvas.at(left, top)
    var box = (minX: right, minY: bottom, maxX: left - 1, maxY: top - 1)
    for y in top..<bottom {
        for x in left..<right where zip(canvas.at(x, y), ground).contains(where: { abs($0 - $1) > 24 }) {
            box = (min(box.minX, x), min(box.minY, y), max(box.maxX, x), max(box.maxY, y))
        }
    }
    guard box.maxX >= box.minX else { return [] }
    return [Double(box.minX) / 3, Double(box.minY) / 3,
            Double(box.maxX - box.minX + 1) / 3, Double(box.maxY - box.minY + 1) / 3]
}

// The font of a text footer with no font set, beside the same string in rows of three text styles.
@MainActor
func probe_SwiftUI_SystemFont_list_footer_default_font(_ r: Recorder) {
    for (prefix, plain) in [("insetGrouped", false), ("plain", true)] {
        let journal = Journal()
        let words = "Changes are saved"
        let list = List {
            Section {
                Text(words).font(.body).measured("body", journal)
                Text(words).font(.footnote).measured("footnote", journal)
                Text(words).font(.subheadline).measured("subheadline", journal)
            } footer: {
                Text(words).measured("footer", journal)
            }
        }
        let inspect: (UIWindow) -> Void = { window in
            recordFrames(r, prefix + "Frames", journal)
            guard let canvas = draw(window) else {
                r.record(prefix + "Drawn", false)
                return
            }
            for name in ["body", "footnote", "subheadline", "footer"] {
                guard let frame = journal.frames[name] else { continue }
                let box = ink(canvas, frame)
                r.record(prefix + "Ink" + name, box, as: box.isEmpty ? .value : .geometry)
            }
        }
        if plain {
            present(list.listStyle(.plain), use: inspect)
        } else {
            present(list, use: inspect)
        }
    }
}
