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

// The darkest pixel inside a box given in points.
private func darkest(_ canvas: Canvas, _ rect: [Double]) -> [Double] {
    var found = (sum: Int.max, x: 0, y: 0)
    for y in Int(rect[1] * 3)..<Int((rect[1] + rect[3]) * 3) {
        for x in Int(rect[0] * 3)..<Int((rect[0] + rect[2]) * 3) {
            let pixel = canvas.at(x, y)
            let sum = pixel[0] + pixel[1] + pixel[2]
            if sum < found.sum { found = (sum, x, y) }
        }
    }
    return canvas.unit(found.x, found.y)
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
func probe_SwiftUI_SystemFont_lone_text_button_resampled(_ r: Recorder) {
    let root = NavigationStack {
        Listed().toolbar {
            ToolbarItem { Button(action: {}, label: { Text("Allow Push") }) }
        }
    }
    present(root) { window in
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        // The text's box: 14 points inside each end of the recorded shape.
        r.record("besideText", point(canvas, 277, 84), as: .sample)
        r.record("textDarkest", darkest(canvas, [284.666667, 74, 87.333333, 20]), as: .sample)
        r.record("leadingInside", point(canvas, 273, 84), as: .sample)
        r.record("leadingOutside", point(canvas, 268, 84), as: .sample)
        r.record("trailingInside", point(canvas, 383.666667, 84), as: .sample)
        r.record("trailingOutside", point(canvas, 388.666667, 84), as: .sample)
    }
}
