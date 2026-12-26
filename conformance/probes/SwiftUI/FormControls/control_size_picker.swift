// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: CGRect] = [:]
    var advance: ((ControlSize) -> Void)?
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

private let sizes: [(String, ControlSize)] = [("mini", .mini), ("small", .small), ("regular", .regular),
                                              ("large", .large), ("extraLarge", .extraLarge)]
private let styles: [(String, UIUserInterfaceStyle)] = [("light", .light), ("dark", .dark)]

@MainActor
private func settle(_ window: UIWindow) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
}

// Shows the root in a key window of the given style, with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle, journal: Journal,
                              use: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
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
        journal.advance = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle(window)
    use(window)
}

private func box(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ frames: [String: CGRect]) {
    let values = frames.mapValues(box)
    if values.isEmpty { r.record(key, values) } else { r.record(key, values, as: .geometry) }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

// The shown views of one class in the window, from top to bottom and leading to trailing.
@MainActor
private func views<T: UIView>(_ type: T.Type, _ window: UIWindow) -> [T] {
    descendants(window).compactMap { $0 as? T }
        .sorted {
            let a = $0.convert($0.bounds, to: window), b = $1.convert($1.bounds, to: window)
            return (a.minY, a.minX) < (b.minY, b.minX)
        }
}

private func number(_ value: CGFloat) -> Any {
    value.isFinite ? (Double(value) * 1_000_000).rounded() / 1_000_000 : "notFinite"
}

// Window frame, bounds, transform, corner radius, alpha and visibility of one view.
@MainActor
private func describe(_ r: Recorder, _ key: String, _ view: UIView, _ window: UIWindow) {
    let frame = view.convert(view.bounds, to: window)
    r.record(key + "Frame", box(frame), as: .geometry)
    r.record(key + "Bounds", box(view.bounds), as: .geometry)
    let t = view.transform
    r.record(key + "Transform", [number(t.a), number(t.b), number(t.c), number(t.d)])
    r.record(key + "Layer", [number(view.layer.cornerRadius), number(view.alpha), view.isHidden ? 1 : 0] as [Any])
}

// The control and the views below it whose class is exactly UIView or UIImageView.
@MainActor
private func describeTree(_ r: Recorder, _ key: String, _ control: UIView, _ window: UIWindow) {
    describe(r, key, control, window)
    let parts = descendants(control).dropFirst().filter {
        type(of: $0) == UIView.self || type(of: $0) == UIImageView.self
    }
    r.record(key + "PartCount", parts.count)
    for (index, part) in parts.enumerated() {
        describe(r, key + "Part" + String(index), part, window)
    }
}

// Pixels of an offscreen hierarchy drawing at three pixels per point; points are in points.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func point(_ x: Double, _ y: Double) -> [Double] {
        let px = Int((x * 3).rounded(.down)), py = Int((y * 3).rounded(.down))
        guard px >= 0, px < width, py >= 0, py < height else { return [] }
        let offset = py * stride + px * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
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

@MainActor
private func recordSamples(_ r: Recorder, _ key: String, _ values: [[Double]]) {
    if values.contains(where: { $0.isEmpty }) { r.record(key + "Outside", true) }
    else { r.record(key, values, as: .sample) }
}

// The control of one class whose center lies in the measured frame.
@MainActor
private func control<T: UIView>(_ type: T.Type, _ frame: CGRect?, _ window: UIWindow) -> T? {
    guard let frame else { return nil }
    return views(type, window).first {
        let own = $0.convert($0.bounds, to: window)
        return own.midX >= frame.minX - 1 && own.midX <= frame.maxX + 1
            && own.midY >= frame.minY - 1 && own.midY <= frame.maxY + 1
    }
}

// Segmented pickers with two and three short segments, 300 wide and at the ideal size, at each control size.
@MainActor
func probe_SwiftUI_FormControls_control_size_picker(_ r: Recorder) {
    for (styleName, style) in styles {
        for fitted in [false, true] {
            let journal = Journal()
            let root = VStack(spacing: 2) {
                ForEach(sizes.indices, id: \.self) { index in
                    ForEach([2, 3], id: \.self) { count in
                        let name = sizes[index].0 + "_" + String(count)
                        let picker = Picker("Choice", selection: .constant(0)) {
                            ForEach(0..<count, id: \.self) { option in Text(["A", "B", "C"][option]).tag(option) }
                        }.pickerStyle(.segmented)
                        if fitted {
                            picker.fixedSize().measured(name).controlSize(sizes[index].1)
                        } else {
                            picker.frame(width: 300).measured(name).controlSize(sizes[index].1)
                        }
                    }
                }
            }
            present(root, style: style, journal: journal) { window in
                let prefix = styleName + (fitted ? "_fitted" : "_wide")
                recordFrames(r, prefix + "Frames", journal.frames)
                let canvas = fitted ? nil : draw(window)
                for (sizeName, _) in sizes {
                    for count in [2, 3] {
                        let name = sizeName + "_" + String(count)
                        let key = prefix + "_" + name
                        guard let view = control(UISegmentedControl.self, journal.frames[name], window) else {
                            r.record(key + "Missing", true)
                            continue
                        }
                        describeTree(r, key + "Control", view, window)
                        guard !fitted, let canvas else { continue }
                        let f = view.convert(view.bounds, to: window)
                        let x = Double(f.minX), y = Double(f.minY), w = Double(f.width), h = Double(f.height)
                        let part = w / Double(count)
                        recordSamples(r, key + "Samples", [
                            canvas.point(x + part * 0.5, y + h * 0.18), canvas.point(x + part * 1.5, y + h * 0.18),
                            canvas.point(x + part * Double(count - 1), y + h * 0.5),
                            canvas.point(x + 1, y + 1), canvas.point(x + w - 1.5, y + h - 1.5),
                            canvas.point(x + h * 0.5, y + h * 0.5), canvas.point(x + w * 0.5, y - 2)])
                    }
                }
            }
        }
    }
}
