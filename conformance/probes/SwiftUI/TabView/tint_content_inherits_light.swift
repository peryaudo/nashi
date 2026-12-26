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

private struct Measured: ViewModifier {
    let journal: Journal
    let name: String
    func body(content: Content) -> some View {
        content.background {
            GeometryReader { proxy in
                let _ = journal.frames[name] = proxy.frame(in: .global)
                Color.clear
            }
        }
    }
}

private struct Controls: View {
    let journal: Journal
    let name: String

    var body: some View {
        VStack(spacing: 30) {
            Button("Press here") {}
                .modifier(Measured(journal: journal, name: name + "Button"))
            Toggle("Flag", isOn: .constant(true))
                .frame(width: 200)
            Rectangle().fill(.tint).frame(width: 40, height: 40)
                .modifier(Measured(journal: journal, name: name + "Shape"))
            Text("Inked words").foregroundStyle(.tint)
                .modifier(Measured(journal: journal, name: name + "Text"))
        }
    }
}

private struct Root: View {
    let journal: Journal
    let first: Color
    let second: Color
    let own: Color
    @State private var selection = 1
    @State private var swapped = false

    var body: some View {
        journal.select = { selection = $0 }
        journal.swap = { swapped = true }
        return ZStack {
            TabView(selection: $selection) {
                Tab("Alpha", systemImage: "star", value: 1) { Controls(journal: journal, name: "one") }
                Tab("Bravo", systemImage: "gear", value: 2) { Controls(journal: journal, name: "two").tint(own) }
                Tab("Delta", systemImage: "heart", value: 3) { Controls(journal: journal, name: "three") }
            }
        }
        .tint(swapped ? second : first)
    }
}

@MainActor
private func recordContent(_ r: Recorder, _ key: String, _ name: String, _ journal: Journal, _ window: UIWindow) {
    // The controls stand in the middle of the screen.
    let middle = CGRect(x: 0, y: window.bounds.midY - 180, width: window.bounds.width, height: 300)
    guard let canvas = draw(window, middle) else {
        r.record(key + "Drawn", false)
        return
    }
    for part in ["Button", "Text"] {
        guard let frame = journal.frames[name + part] else {
            r.record(key + part + "Missing", true)
            continue
        }
        r.record(key + part, canvas.ink(frame), as: .sample)
    }
    if let frame = journal.frames[name + "Shape"] {
        r.record(key + "Shape", canvas.point(Double(frame.midX), Double(frame.midY)), as: .sample)
    } else {
        r.record(key + "ShapeMissing", true)
    }
    if let control = subtree(window).compactMap({ $0 as? UISwitch }).first {
        let frame = control.convert(control.bounds, to: window)
        r.record(key + "Track", canvas.point(Double(frame.minX + frame.width * 0.15), Double(frame.midY)), as: .sample)
    } else {
        r.record(key + "TrackMissing", true)
    }
}

// What a button's title, a switch that is on and views drawn with the tint take in each tab's content.
@MainActor
func probe_SwiftUI_TabView_tint_content_inherits_light(_ r: Recorder) {
    let journal = Journal()
    present(Root(journal: journal, first: paint(0.75, 0.15, 0.3), second: paint(0.15, 0.45, 0.45), own: paint(0.4, 0.25, 0.8)), style: .light) { window in
        defer { journal.select = nil; journal.swap = nil }
        @MainActor func visit(_ tab: Int, _ key: String, _ content: String) {
            journal.select?(tab)
            settle(window)
            recordContent(r, key, content, journal, window)
        }
        recordContent(r, "selected", "one", journal, window)
        visit(3, "later", "three")
        visit(2, "own", "two")
        journal.swap?()
        settle(window)
        recordContent(r, "ownRetinted", "two", journal, window)
        visit(1, "againRetinted", "one")
    }
}
