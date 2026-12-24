// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// Pixels of an offscreen hierarchy drawing at three pixels per point; rects and points are in points.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func unit(_ x: Int, _ y: Int) -> [Double] {
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * stride + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }

    func point(_ x: Double, _ y: Double) -> [Double] { unit(Int(x * 3), Int(y * 3)) }

    // The first pixel of the box with the greatest score.
    private func extreme(_ rect: CGRect, _ score: (Int, Int, Int) -> Int) -> [Double] {
        var found = (score: Int.min, x: -1, y: -1)
        let left = max(Int(rect.minX * 3), 0), right = min(Int(rect.maxX * 3), width)
        let top = max(Int(rect.minY * 3), 0), bottom = min(Int(rect.maxY * 3), height)
        guard left < right, top < bottom else { return [] }
        for y in top..<bottom {
            for x in left..<right {
                let offset = y * stride + x * 4
                let value = score(Int(bytes[offset]), Int(bytes[offset + 1]), Int(bytes[offset + 2]))
                if value > found.score { found = (value, x, y) }
            }
        }
        return unit(found.x, found.y)
    }

    func darkest(_ rect: CGRect) -> [Double] { extreme(rect) { -($0 + $1 + $2) } }
    func lightest(_ rect: CGRect) -> [Double] { extreme(rect) { $0 + $1 + $2 } }
    func vivid(_ rect: CGRect) -> [Double] { extreme(rect) { max($0, $1, $2) - min($0, $1, $2) } }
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

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

// Navigation links in list rows: title ink, unfilled shape and the disclosure mark, without and with a tint.
@MainActor
func probe_SwiftUI_SystemFont_link_label_in_list(_ r: Recorder) {
    let tint = paint(0.8, 0.2, 0.5)
    let root = NavigationStack {
        List {
            NavigationLink(value: 1) { Text(verbatim: "MMMM").measured("plainText") }
            NavigationLink(value: 2) { Rectangle().frame(width: 40, height: 40).measured("plainShape") }
            NavigationLink(value: 3) { Text(verbatim: "MMMM").measured("tintedText") }.tint(tint)
            NavigationLink(value: 4) { Rectangle().frame(width: 40, height: 40).measured("tintedShape") }.tint(tint)
        }
    }
    let journal = Journal()
    present(root.onPreferenceChange(Frames.self) { journal.frames = $0 }) { window in
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        for name in ["plainText", "plainShape", "tintedText", "tintedShape"] {
            guard let frame = journal.frames[name] else {
                r.record(name + "Missing", true)
                continue
            }
            r.record(name, name.hasSuffix("Text") ? canvas.darkest(frame) : canvas.point(Double(frame.midX), Double(frame.midY)), as: .sample)
            let mark = CGRect(x: window.bounds.width - 60, y: frame.minY, width: 44, height: frame.height)
            r.record(name + "Mark", canvas.darkest(mark), as: .sample)
        }
    }
}
