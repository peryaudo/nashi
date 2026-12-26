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

// The frames of the rows, in the window's points.
@MainActor
private final class Frames {
    var rows: [String: CGRect] = [:]
}

private extension View {
    func noted(_ key: String, _ frames: Frames) -> some View {
        background(GeometryReader { proxy in
            let _ = frames.rows[key] = proxy.frame(in: .global)
            Color.clear
        })
    }
}

extension Canvas {
    private func inked(_ x: Int, _ y: Int) -> Bool {
        let offset = y * stride + x * 4
        let channels = (0..<3).map { Int(bytes[offset + $0]) }
        return channels.min()! < 180 || channels.max()! - channels.min()! > 80
    }

    // The color at the center of the leading run of inked columns in the row's height: its icon.
    func iconCenter(_ row: CGRect) -> [Double] {
        let top = max(Int(row.minY * 3), 0), bottom = min(Int(row.maxY * 3), height)
        guard top < bottom else { return [] }
        func column(_ x: Int) -> Bool { (top..<bottom).contains { inked(x, $0) } }
        guard let left = (0..<width).first(where: column) else { return [] }
        var right = left
        while right + 1 < width, column(right + 1) { right += 1 }
        let rows = (top..<bottom).filter { y in (left...right).contains { inked($0, y) } }
        return unit((left + right) / 2, (rows.first! + rows.last!) / 2)
    }
}

// Records the icon's color of each noted row, in the light style.
@MainActor
private func icons<V: View>(_ r: Recorder, _ keys: [String], _ root: (Frames) -> V) {
    let frames = Frames()
    present(root(frames)) { window in
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        for key in keys {
            guard let row = frames.rows[key] else {
                r.record(key + "Found", false)
                continue
            }
            r.record(key + "Icon", canvas.iconCenter(row), as: .sample)
        }
    }
}

// The icon of a tinted toggle in a form row, and of its untinted sibling row.
@MainActor
func probe_SwiftUI_Tint_toggle_icon_row_tint(_ r: Recorder) {
    icons(r, ["tinted", "plain"]) { frames in
        Form {
            Toggle("Row", systemImage: "circle.fill", isOn: .constant(true))
                .tint(.pink)
                .noted("tinted", frames)
            Toggle("Row", systemImage: "circle.fill", isOn: .constant(true))
                .noted("plain", frames)
        }
    }
}
