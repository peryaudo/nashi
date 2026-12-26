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

// Pixels of an offscreen hierarchy drawing at two pixels per point.
private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    // What holds at every instant of the turn: whether the frame has a pixel far from gray, and
    // whether red is the largest component of every pixel that is not gray.
    func hue(_ frame: CGRect) -> (colored: Bool, onlyRed: Bool) {
        let left = max(Int(frame.minX * 2), 0), right = min(Int(frame.maxX * 2), width)
        let top = max(Int(frame.minY * 2), 0), bottom = min(Int(frame.maxY * 2), height)
        var colored = false
        var onlyRed = true
        guard left < right, top < bottom else { return (colored, onlyRed) }
        for y in top..<bottom {
            for x in left..<right {
                let offset: Int = y * stride + x * 4
                let red = Int(bytes[offset])
                let green = Int(bytes[offset + 1])
                let blue = Int(bytes[offset + 2])
                let spread: Int = max(red, max(green, blue)) - min(red, min(green, blue))
                if spread > 50 { colored = true }
                if spread > 25 && (red < green || red < blue) { onlyRed = false }
            }
        }
        return (colored, onlyRed)
    }
}

@MainActor
private func draw(_ view: UIView) -> Canvas? {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 2
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width) * 2
    let height = Int(size.height) * 2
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

// Image views whose center lies in the frame, with the tint each reports.
@MainActor
private func describeImages(_ r: Recorder, _ key: String, _ frame: CGRect, _ window: UIWindow) {
    let found = views(UIImageView.self, window).filter {
        let own = $0.convert($0.bounds, to: window)
        return frame.contains(CGPoint(x: own.midX, y: own.midY))
    }
    r.record(key + "ImageCount", found.count)
    for (index, view) in found.enumerated() {
        let own = key + "Image" + String(index)
        describe(r, own, view, window)
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        view.tintColor.resolvedColor(with: view.traitCollection).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        let tint: [Double] = [Double(red), Double(green), Double(blue), Double(alpha)]
        r.record(own + "Tint", tint, as: .color)
    }
}

// A red indicator at each control size, and the circular style set under the small size. The
// indicator turns, so no single point of it is recorded.
@MainActor
func probe_SwiftUI_FormControls_control_size_spinner_red(_ r: Recorder) {
    for (styleName, style) in styles {
        let journal = Journal()
        let root = VStack(spacing: 12) {
            ForEach(sizes.indices, id: \.self) { index in
                ProgressView().tint(Color.red).controlSize(sizes[index].1).measured(sizes[index].0)
            }
            ProgressView().progressViewStyle(.circular).tint(Color.red).controlSize(.small).measured("circularSmall")
        }
        present(root, style: style, journal: journal) { window in
            recordFrames(r, styleName + "Frames", journal.frames)
            guard let canvas = draw(window) else {
                r.record(styleName + "Drawn", false)
                return
            }
            for name in sizes.map({ $0.0 }) + ["circularSmall"] {
                let key = styleName + "_" + name
                guard let frame = journal.frames[name] else {
                    r.record(key + "Missing", true)
                    continue
                }
                describeImages(r, key, frame, window)
                let found = canvas.hue(frame)
                r.record(key + "Colored", found.colored)
                r.record(key + "OnlyRed", found.onlyRed)
            }
        }
    }
}
