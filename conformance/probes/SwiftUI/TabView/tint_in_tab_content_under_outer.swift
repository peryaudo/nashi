// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

// Pixels of an offscreen drawing of one region of a hierarchy at three pixels per point; rects and
// points are in points of the whole view.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]
    let origin: CGPoint

    func unit(_ x: Int, _ y: Int) -> [Double] {
        guard x >= 0, x < width, y >= 0, y < height else { return [] }
        let offset = y * stride + x * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }

    func point(_ x: Double, _ y: Double) -> [Double] {
        unit(Int((x - Double(origin.x)) * 3), Int((y - Double(origin.y)) * 3))
    }

    // The first pixel of the box with the greatest score.
    private func extreme(_ whole: CGRect, _ score: (Int, Int, Int) -> Int) -> [Double] {
        let rect = whole.offsetBy(dx: -origin.x, dy: -origin.y)
        var found = (score: Int.min, x: -1, y: -1)
        let left = max(Int(rect.minX * 3), 0), right = min(Int(rect.maxX * 3), width)
        let top = max(Int(rect.minY * 3), 0), bottom = min(Int(rect.maxY * 3), height)
        guard left < right, top < bottom else { return [] }
        bytes.withUnsafeBufferPointer { pixels in
            var y = top
            while y < bottom {
                var offset = y * stride + left * 4
                var x = left
                while x < right {
                    let value = score(Int(pixels[offset]), Int(pixels[offset + 1]), Int(pixels[offset + 2]))
                    if value > found.score { found = (value, x, y) }
                    offset += 4
                    x += 1
                }
                y += 1
            }
        }
        return unit(found.x, found.y)
    }

    private func far(_ rect: CGRect, from other: [Double]) -> [Double] {
        guard other.count == 4 else { return [] }
        let red = Int((other[0] * 255).rounded()), green = Int((other[1] * 255).rounded())
        let blue = Int((other[2] * 255).rounded())
        return extreme(rect) { abs($0 - red) + abs($1 - green) + abs($2 - blue) }
    }

    // The color drawn in a box: the pixel farthest from the box's top leading corner.
    func ink(_ rect: CGRect) -> [Double] { far(rect, from: point(Double(rect.minX) + 0.5, Double(rect.minY) + 0.5)) }

    // A badge's plate (the most saturated pixel) and its text (farthest from it, in the middle of the box).
    func badge(_ rect: CGRect) -> [[Double]] {
        let plate = extreme(rect) { max($0, $1, $2) - min($0, $1, $2) }
        return [plate, far(rect.insetBy(dx: rect.width / 4, dy: rect.height / 4), from: plate)]
    }
}

@MainActor
private func draw(_ view: UIView, _ region: CGRect) -> Canvas? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = true
    format.preferredRange = .standard
    let size = region.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds.offsetBy(dx: -region.minX, dy: -region.minY), afterScreenUpdates: true)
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
    return Canvas(width: width, height: height, stride: stride, bytes: bytes, origin: region.origin)
}

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, use: (UIWindow) -> Void) {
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

@MainActor
private func subtree(_ view: UIView) -> [UIView] {
    if view.isHidden || view.alpha < 0.01 { return [] }
    return [view] + view.subviews.flatMap { subtree($0) }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var select: ((Int) -> Void)?
    var swap: (() -> Void)?
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: 1))
}

// The colors of the bar's three titles and images, from the leading edge, and of its two badges.
@MainActor
private func recordBar(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let low = window.bounds.height - 130
    guard let canvas = draw(window, CGRect(x: 0, y: low, width: window.bounds.width, height: 130)) else {
        r.record(key + "Drawn", false)
        return
    }
    let views = subtree(window)
    func rect(_ view: UIView) -> CGRect { view.convert(view.bounds, to: window) }
    func label(_ text: String) -> CGRect? {
        views.compactMap { view -> CGRect? in
            guard let label = view as? UILabel, label.text == text else { return nil }
            let frame = rect(label)
            return frame.midY > low ? frame : nil
        }.first
    }
    var images: [Int: CGRect] = [:]
    for view in views {
        guard let imageView = view as? UIImageView, imageView.image != nil else { continue }
        let frame = rect(imageView)
        // Pictures of an item's size only, one for each place.
        if frame.midY > low, frame.width < 60, frame.height < 60 { images[Int((frame.midX / 20).rounded())] = frame }
    }
    let places = images.keys.sorted().compactMap { images[$0] }
    r.record(key + "ImageCount", places.count)
    for (name, frame) in zip(["first", "second", "third"], places) {
        r.record(key + name + "Image", canvas.ink(frame), as: .sample)
    }
    for (name, text) in [("first", "Alpha"), ("second", "Bravo"), ("third", "Delta")] {
        if let frame = label(text) {
            r.record(key + name + "Title", canvas.ink(frame), as: .sample)
        } else {
            r.record(key + name + "TitleMissing", true)
        }
    }
    for (name, text) in [("number", "3"), ("word", "New")] {
        if let frame = label(text) {
            r.record(key + name + "Badge", canvas.badge(frame), as: .sample)
        } else {
            r.record(key + name + "BadgeMissing", true)
        }
    }
}

private struct Inner: View {
    var body: some View {
        VStack {
            Rectangle().fill(.tint).frame(width: 40, height: 40)
                .tint(paint(0.6, 0.4, 0.0))
        }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var selection = 1

    var body: some View {
        journal.select = { selection = $0 }
        return ZStack {
            TabView(selection: $selection) {
                Tab("Alpha", systemImage: "star", value: 1) {
                    Color.clear.tint(paint(0.45, 0.2, 0.75))
                }
                Tab("Bravo", systemImage: "gear", value: 2) { Inner() }.badge(3)
                Tab("Delta", systemImage: "heart", value: 3) { Color.clear }.badge("New")
            }
        }
        .tint(paint(0.8, 0.1, 0.15))
    }
}

// The same as tint_in_tab_content_alone with another tint around the tab view.
@MainActor
func probe_SwiftUI_TabView_tint_in_tab_content_under_outer(_ r: Recorder) {
    let journal = Journal()
    present(Root(journal: journal), style: .light) { window in
        defer { journal.select = nil }
        recordBar(r, "ownContent", window)
        journal.select?(2)
        settle(window)
        recordBar(r, "innerView", window)
        journal.select?(3)
        settle(window)
        recordBar(r, "plain", window)
    }
}
