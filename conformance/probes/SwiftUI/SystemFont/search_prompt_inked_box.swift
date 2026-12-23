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

private func distance(_ a: [Int], _ b: [Int]) -> Int {
    abs(a[0] - b[0]) + abs(a[1] - b[1]) + abs(a[2] - b[2])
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

@MainActor
func probe_SwiftUI_SystemFont_search_prompt_inked_box(_ r: Recorder) {
    let root = NavigationStack {
        List { Color.clear.frame(height: 40) }
            .navigationTitle("Root")
            .searchable(text: .constant(""), prompt: "Search products")
    }
    present(root) { window in
        let fields = descendants(window).compactMap { $0 as? UISearchTextField }
        r.record("fieldCount", fields.count)
        guard let field = fields.first, let canvas = draw(window) else { return }
        let label = descendants(field).compactMap { $0 as? UILabel }.first { $0.text == "Search products" }
        r.record("labelFound", label != nil)
        guard let label else { return }
        let frame = box(field, in: window)
        let area = box(label, in: window)
        r.record("fieldFrame", frame, as: .geometry)
        r.record("labelFrame", area, as: .geometry)
        // The field ground on the label's middle row, 60 points before the field's trailing end.
        let ground = canvas.at(Int((frame[0] + frame[2] - 60) * 3), Int((area[1] + area[3] / 2) * 3))
        var left = Int.max, top = Int.max, right = Int.min, bottom = Int.min
        for y in Int(area[1] * 3)..<Int((area[1] + area[3]) * 3) {
            for x in Int(area[0] * 3)..<Int((area[0] + area[2]) * 3) where distance(canvas.at(x, y), ground) > 60 {
                left = min(left, x)
                top = min(top, y)
                right = max(right, x + 1)
                bottom = max(bottom, y + 1)
            }
        }
        r.record("inked", right > left)
        if right > left {
            r.record("inkBounds", [left, top, right, bottom].map { Double($0) / 3 }, as: .geometry)
        }
    }
}
