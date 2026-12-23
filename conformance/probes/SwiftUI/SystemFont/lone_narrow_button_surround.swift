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

    func unit(_ x: Int, _ y: Int) -> [Double] { at(x, y).map { Double($0) / 255 } }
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
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func box(_ view: UIView, in window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func present<V: View>(_ root: V, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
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
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.15)
    window.layoutIfNeeded()
    inspect(window)
}

private func point(_ canvas: Canvas, _ x: Double, _ y: Double) -> [Double] {
    canvas.unit(Int(x * 3), Int(y * 3))
}

private struct Listed: View {
    var body: some View {
        List { Color.clear.frame(height: 40) }.navigationTitle(" ")
    }
}

@MainActor
func probe_SwiftUI_SystemFont_lone_narrow_button_surround(_ r: Recorder) {
    let root = NavigationStack {
        Listed().toolbar {
            ToolbarItem { Button(action: {}, label: { Text("I") }) }
        }
    }
    present(root) { window in
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        r.record("above60", point(canvas, 364, 60), as: .sample)
        r.record("above56", point(canvas, 364, 56), as: .sample)
        r.record("above52", point(canvas, 364, 52), as: .sample)
        r.record("below108", point(canvas, 364, 108), as: .sample)
        r.record("below112", point(canvas, 364, 112), as: .sample)
        r.record("below118", point(canvas, 364, 118), as: .sample)
        r.record("below126", point(canvas, 364, 126), as: .sample)
        r.record("below136", point(canvas, 364, 136), as: .sample)
        r.record("beside338", point(canvas, 338, 84), as: .sample)
        r.record("beside332", point(canvas, 332, 84), as: .sample)
        r.record("beside324", point(canvas, 324, 84), as: .sample)
        r.record("beside312", point(canvas, 312, 84), as: .sample)
    }
}
