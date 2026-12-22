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

// Frame, corner radius and clipping flag of every view under `root` that has a corner radius.
@MainActor
private func rounded(_ root: UIView, in window: UIWindow) -> [[Double]] {
    descendants(root).filter { $0.layer.cornerRadius > 0 }.map { view in
        box(view, in: window) + [Double(view.layer.cornerRadius), view.clipsToBounds ? 1 : 0]
    }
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

// Where the drawing with the item differs from the drawing without it, inside the bar.
private func outline(_ r: Recorder, _ label: String, _ with: Canvas, _ without: Canvas) {
    let xs = 540..<1206
    let ys = 150..<354
    var marked = Set<Int>()
    for y in ys {
        for x in xs {
            let a = with.at(x, y)
            let b = without.at(x, y)
            if (0..<3).contains(where: { abs(a[$0] - b[$0]) > 1 }) { marked.insert(y * 1206 + x) }
        }
    }
    r.record(label + "Differs", !marked.isEmpty)
    guard !marked.isEmpty else { return }
    let columns = marked.map { $0 % 1206 }
    let lines = marked.map { $0 / 1206 }
    let left = columns.min()!, right = columns.max()!, top = lines.min()!, bottom = lines.max()!
    r.record(label + "Bounds", [left, top, right + 1, bottom + 1].map { Double($0) / 3 }, as: .geometry)
    r.record(label + "RowEnds", (top...bottom).map { y -> [Double] in
        let found = (left...right).filter { marked.contains(y * 1206 + $0) }
        return found.isEmpty ? [-1, -1] : [Double(found.first!) / 3, Double(found.last! + 1) / 3]
    }, as: .geometry)
    r.record(label + "ColumnEnds", (left...right).map { x -> [Double] in
        let found = (top...bottom).filter { marked.contains($0 * 1206 + x) }
        return found.isEmpty ? [-1, -1] : [Double(found.first!) / 3, Double(found.last! + 1) / 3]
    }, as: .geometry)
}

@MainActor
private func compare<V: View, W: View>(_ r: Recorder, _ label: String, with item: V, without plain: W) {
    var reference: Canvas?
    present(plain) { window in reference = draw(window) }
    present(item) { window in
        let bar = descendants(window).compactMap { $0 as? UINavigationBar }.first
        r.record(label + "HasBar", bar != nil)
        if let bar {
            let parts = descendants(bar).map { box($0, in: window) + [Double($0.layer.cornerRadius)] }
            r.record(label + "BarViews", parts, as: .geometry)
        }
        guard let canvas = draw(window), let reference else {
            r.record(label + "Sampled", false)
            return
        }
        outline(r, label, canvas, reference)
        // Full pixel lines across the trailing part of the bar: two rows and two columns.
        for y in [68, 84] {
            r.record(label + "Row" + String(y), (660..<1206).map { canvas.unit($0, y * 3) }, as: .sample)
        }
        for x in [304, 364] {
            r.record(label + "Column" + String(x), (150..<354).map { canvas.unit(x * 3, $0) }, as: .sample)
        }
    }
}

private struct Listed: View {
    var body: some View {
        List { Color.clear.frame(height: 40) }.navigationTitle(" ")
    }
}

private struct Painted: View {
    let color: UIColor
    var body: some View {
        Color(color).ignoresSafeArea().navigationTitle(" ")
    }
}

@MainActor
func probe_SwiftUI_SystemFont_trailing_medium_caption_capsule_pixels(_ r: Recorder) {
    compare(r, "grouped",
            with: NavigationStack { Listed().toolbar { ToolbarItem { Button("Archive") {} } } },
            without: NavigationStack { Listed() })
    let paint = UIColor(red: 0.20, green: 0.55, blue: 0.31, alpha: 1)
    compare(r, "painted",
            with: NavigationStack { Painted(color: paint).toolbar { ToolbarItem { Button("Archive") {} } } },
            without: NavigationStack { Painted(color: paint) })
}
