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

    func unit(_ x: Int, _ y: Int) -> [Double] {
        at(x, y).map { (Double($0) / 255 * 1_000_000).rounded() / 1_000_000 }
    }

    /// The pixel that holds the point.
    func point(_ x: Double, _ y: Double) -> [Double] { unit(Int(x * 3), Int(y * 3)) }

    /// The pixel with the largest sum of color components in a box given in points.
    func brightest(_ x: Double, _ y: Double, _ w: Double, _ h: Double) -> [Double] {
        var found = (sum: -1, x: 0, y: 0)
        for row in Int(y * 3)..<max(Int(y * 3) + 1, Int((y + h) * 3)) {
            for column in Int(x * 3)..<max(Int(x * 3) + 1, Int((x + w) * 3)) {
                let pixel = at(column, row)
                let sum = pixel[0] + pixel[1] + pixel[2]
                if sum > found.sum { found = (sum, column, row) }
            }
        }
        return unit(found.x, found.y)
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

// Shows the view in a window of the dark style and hands the settled window over.
@MainActor
private func present<V: View>(_ root: V, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .dark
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
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func observe(_ r: Recorder, _ name: String, query: String) {
    let root = NavigationStack {
        List { Color.clear.frame(height: 40) }
            .navigationTitle("Root")
            .searchable(text: .constant(query), prompt: Text("Find"))
    }
    present(root) { window in
        let fields = descendants(window).compactMap { $0 as? UISearchTextField }
        r.record(name + "FieldCount", fields.count)
        guard let field = fields.first, let canvas = draw(window) else { return }
        let frame = field.convert(field.bounds, to: window)
        let left = Double(frame.minX)
        let right = Double(frame.maxX)
        let middle = Double(frame.midY)
        r.record(name + "FillTrailing", canvas.point(right - 60, middle), as: .sample)
        r.record(name + "FillCenterRight", canvas.point(Double(frame.midX) + 40, middle), as: .sample)
        r.record(name + "MagnifierBrightest", canvas.brightest(left + 8, middle - 10, 24, 20), as: .sample)
        r.record(name + "TextBrightest", canvas.brightest(left + 36, middle - 10, 60, 20), as: .sample)
        r.record(name + "ClearBrightest", canvas.brightest(right - 34, middle - 10, 26, 20), as: .sample)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_dark_search_field_points(_ r: Recorder) {
    observe(r, "empty", query: "")
    observe(r, "typed", query: "query")
}
