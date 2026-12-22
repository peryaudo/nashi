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

// For one corner of a cell: how far in from the cell's edge the card color starts, in points,
// for each pixel row, each pixel column and the diagonal, out to 40 points.
private func corner(_ canvas: Canvas, cell: [Double], right: Bool, bottom: Bool,
                    card: [Int], ground: [Int]) -> [String: [Double]] {
    let originX = Int(((right ? cell[0] + cell[2] : cell[0]) * 3).rounded())
    let originY = Int(((bottom ? cell[1] + cell[3] : cell[1]) * 3).rounded())
    func covered(_ u: Int, _ v: Int) -> Bool {
        let pixel = canvas.at(right ? originX - 1 - u : originX + u, bottom ? originY - 1 - v : originY + v)
        return distance(pixel, card) < distance(pixel, ground)
    }
    func first(_ test: (Int) -> Bool) -> Double {
        for step in -30..<150 where test(step) { return Double(step) / 3 }
        return -100
    }
    return ["rows": (0..<120).map { k in first { covered($0, k) } },
            "columns": (0..<120).map { k in first { covered(k, $0) } },
            "diagonal": [first { covered($0, $0) }]]
}

@MainActor
private func inspectCard(_ r: Recorder, _ window: UIWindow,
                         corners: [(String, Int, Bool, Bool)], expected: Int) {
    let cells = descendants(window).compactMap { $0 as? UICollectionViewCell }
        .map { box($0, in: window) }.sorted { $0[1] < $1[1] }
    r.record("cellCount", cells.count)
    r.record("cellFrames", cells, as: cells.isEmpty ? .value : .geometry)
    let shapes = rounded(window, in: window)
    r.record("roundedViews", shapes, as: shapes.isEmpty ? .value : .geometry)
    guard cells.count == expected, let canvas = draw(window) else {
        r.record("sampled", false)
        return
    }
    // The ground is read in the empty lower part of the list, left of where cards stand.
    let ground = canvas.at(12, 1800)
    r.record("groundColor", canvas.unit(12, 1800), as: .sample)
    for (name, index, right, bottom) in corners {
        let cell = cells[index]
        let x = Int((cell[0] + 100) * 3)
        let y = Int((cell[1] + cell[3] / 2) * 3)
        r.record(name + "CardColor", canvas.unit(x, y), as: .sample)
        r.record(name, corner(canvas, cell: cell, right: right, bottom: bottom,
                              card: canvas.at(x, y), ground: ground), as: .geometry)
    }
}

// Each row's opaque fill is larger than the row on every side.
private struct Row: View {
    let height: CGFloat
    var body: some View {
        Color.clear.frame(height: height)
            .background { Color(UIColor(red: 0.13, green: 0.41, blue: 0.77, alpha: 1)).padding(-40) }
    }
}

@MainActor
func probe_SwiftUI_List_card_corner_clips_fill(_ r: Recorder) {
    present(List {
        Section {
            Row(height: 40)
            Row(height: 40)
            Row(height: 40)
        }
        Section {
            Row(height: 40)
        }
    }) { window in
        inspectCard(r, window, corners: [
            ("threeRowsTopLeft", 0, false, false), ("threeRowsBottomRight", 2, true, true),
            ("oneRowTopLeft", 3, false, false), ("oneRowBottomRight", 3, true, true),
            ("innerUpperBottomRight", 0, true, true), ("innerLowerTopLeft", 1, false, false)], expected: 4)
    }
}
