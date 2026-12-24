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

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// The shown views of one class in the window, from top to bottom and leading to trailing.
@MainActor
private func views<T: UIView>(_ type: T.Type, _ window: UIWindow) -> [T] {
    descendants(window).compactMap { $0 as? T }
        .filter { !$0.isHidden && $0.alpha > 0 }
        .sorted {
            let a = $0.convert($0.bounds, to: window), b = $1.convert($1.bounds, to: window)
            return (a.minY, a.minX) < (b.minY, b.minX)
        }
}

private func box(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func components(_ color: UIColor?, _ view: UIView) -> [Double] {
    guard let color else { return [] }
    var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
    color.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
    return [red, green, blue, alpha].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
}

@MainActor
private final class Writer {
    var turnOn: (() -> Void)?
}

private struct Switches: View {
    let writer: Writer
    @State private var late = false
    var body: some View {
        VStack(spacing: 30) {
            Toggle(isOn: .constant(true)) { EmptyView() }
            Toggle(isOn: $late) { EmptyView() }
            Toggle(isOn: .constant(false)) { EmptyView() }
        }
        .padding(30)
        .onAppear { writer.turnOn = { late = true } }
    }
}

// The track of a tinted toggle: on from the start, turned on after it showed, and off.
@MainActor
func probe_SwiftUI_Tint_toggle_track_tinted(_ r: Recorder) {
    let tint = paint(0.8, 0.2, 0.5)
    for (label, style) in [("light", UIUserInterfaceStyle.light), ("dark", UIUserInterfaceStyle.dark)] {
        let writer = Writer()
        present(Switches(writer: writer).tint(tint), style: style) { window in
            writer.turnOn?()
            settle(window)
            let switches = views(UISwitch.self, window)
            r.record(label + "Count", switches.count)
            guard let canvas = draw(window) else {
                r.record(label + "Drawn", false)
                return
            }
            for (name, control) in zip(["onFromStart", "turnedOn", "off"], switches) {
                let frame = control.convert(control.bounds, to: window)
                r.record(label + name + "Frame", box(frame), as: .geometry)
                r.record(label + name + "Samples", [0.15, 0.32, 0.68, 0.85].map {
                    canvas.point(Double(frame.minX + frame.width * $0), Double(frame.midY))
                }, as: .sample)
                // A switch may keep no tint color of its own; its container then holds the inherited one.
                let own: UIColor? = control.tintColor
                r.record(label + name + "HasTint", own != nil)
                if let own {
                    r.record(label + name + "Tint", components(own, control), as: .color)
                }
                if let container = control.superview {
                    r.record(label + name + "ContainerTint", components(container.tintColor, container), as: .color)
                }
            }
            writer.turnOn = nil
        }
    }
}
