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

@MainActor
func probe_SwiftUI_SystemFont_search_prompt_drawing(_ r: Recorder) {
    let root = NavigationStack {
        List { Color.clear.frame(height: 40) }
            .navigationTitle("Root")
            .searchable(text: .constant(""), prompt: "Search products")
    }
    present(root) { window in
        let fields = descendants(window).compactMap { $0 as? UISearchTextField }
        r.record("fieldCount", fields.count)
        guard let field = fields.first, let canvas = draw(window) else { return }
        let frame = box(field, in: window)
        r.record("fieldFrame", frame, as: .geometry)
        r.record("placeholder", field.placeholder ?? "")
        let labels = descendants(field).compactMap { $0 as? UILabel }
        r.record("labelTexts", labels.map { $0.text ?? "" })
        r.record("labelFrames", labels.map { box($0, in: window) }, as: labels.isEmpty ? .value : .geometry)
        r.record("labelColors", labels.map { label -> [Double] in
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            label.textColor.resolvedColor(with: label.traitCollection)
                .getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            return [Double(red), Double(green), Double(blue), Double(alpha)]
        }, as: labels.isEmpty ? .value : .color)
        let middle = Int((frame[1] + frame[3] / 2) * 3)
        let end = Int((frame[0] + frame[2]) * 3)
        let ground = canvas.at(end - 180, middle)
        r.record("besideColors", [canvas.unit(end - 180, middle), canvas.unit(end - 300, middle),
                                  canvas.unit(end - 180, Int((frame[1] + 4) * 3))], as: .sample)
        let xs = Int((frame[0] + 10) * 3)..<(end - 30)
        let ys = (middle - 33)..<(middle + 33)
        var ink: [[Double]] = []
        var darkest: (sum: Int, x: Int, y: Int)?
        var bounds: [Int]?
        for x in xs {
            var rows: [Int] = []
            for y in ys {
                let pixel = canvas.at(x, y)
                if distance(pixel, ground) > 12 { rows.append(y) }
                let sum = pixel[0] + pixel[1] + pixel[2]
                if darkest == nil || sum < darkest!.sum { darkest = (sum, x, y) }
            }
            if let first = rows.first, let last = rows.last {
                ink.append([Double(first) / 3, Double(last + 1) / 3])
                let old = bounds ?? [x, first, x + 1, last + 1]
                bounds = [min(old[0], x), min(old[1], first), max(old[2], x + 1), max(old[3], last + 1)]
            } else {
                ink.append([-1, -1])
            }
        }
        r.record("inkColumns", ink, as: ink.isEmpty ? .value : .geometry)
        r.record("inked", bounds != nil)
        if let bounds { r.record("inkBounds", bounds.map { Double($0) / 3 }, as: .geometry) }
        if let darkest {
            r.record("darkestPoint", [Double(darkest.x) / 3, Double(darkest.y) / 3], as: .geometry)
            r.record("darkestColor", canvas.unit(darkest.x, darkest.y), as: .sample)
        }
        r.record("middleRow", xs.map { canvas.unit($0, middle) }, as: .sample)
    }
}
