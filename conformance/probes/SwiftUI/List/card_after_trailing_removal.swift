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
private func inspectCard(_ r: Recorder, _ window: UIWindow, _ journal: Journal,
                         corners: [(String, Int, Bool, Bool)], expected: Int) {
    let rows = journal.frames.keys.sorted().compactMap { journal.frames[$0] }
    r.record("rowCount", rows.count)
    r.record("rowFrames", rows, as: rows.isEmpty ? .value : .geometry)
    let cells = rows.map(cellRect)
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

private struct Frames: PreferenceKey {
    static let defaultValue: [Int: [Double]] = [:]
    static func reduce(value: inout [Int: [Double]], nextValue: () -> [Int: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [Int: [Double]] = [:]
    var remove: (() -> Void)?
}

private struct Measured<Content: View>: View {
    let journal: Journal
    let id: Int
    let content: Content
    var body: some View {
        content
            .background {
                GeometryReader { proxy in
                    let rect = proxy.frame(in: .global)
                    Color.clear.preference(key: Frames.self, value: [id: [
                        Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                    ]])
                }
            }
            .onPreferenceChange(Frames.self) { [journal] found in
                MainActor.assumeIsolated {
                    for (key, value) in found { journal.frames[key] = value }
                }
            }
    }
}

// The row's cell around a content frame, with the default insets of a row of this height.
private func cellRect(_ content: [Double]) -> [Double] {
    [content[0] - 16, content[1] - 15, content[2] + 32, content[3] + 30]
}

// Each row's opaque fill is larger than the row on every side.
private struct Row: View {
    let height: CGFloat
    var body: some View {
        Color.clear.frame(height: height)
            .background { Color(UIColor(red: 0.13, green: 0.41, blue: 0.77, alpha: 1)).padding(-40) }
    }
}

private struct Rows: View {
    let journal: Journal
    let dropped: Int
    @State private var ids = [0, 1, 2]

    var body: some View {
        journal.remove = { ids.removeAll { $0 == dropped } }
        return List {
            Section {
                ForEach(ids, id: \.self) { id in
                    Measured(journal: journal, id: id, content: Row(height: CGFloat(40 + 10 * id)))
                }
            }
        }
    }
}

// Colors four and fourteen points in from each corner of the card, and around a removed edge.
@MainActor
private func sampleCard(_ r: Recorder, _ window: UIWindow, top: [Double], bottom: [Double], edge: Double) {
    guard let canvas = draw(window) else {
        r.record("sampled", false)
        return
    }
    func color(_ x: Double, _ y: Double) -> [Double] { canvas.unit(Int(x * 3), Int(y * 3)) }
    let left = top[0]
    let right = top[0] + top[2]
    let upper = top[1]
    let lower = bottom[1] + bottom[3]
    r.record("groundColor", color(4, 600), as: .sample)
    for inset in [4.0, 14.0] {
        r.record("cornerColors" + String(Int(inset)), [
            color(left + inset, upper + inset), color(right - inset, upper + inset),
            color(left + inset, lower - inset), color(right - inset, lower - inset)
        ], as: .sample)
    }
    r.record("insideColors", [color(left + 100, (upper + lower) / 2), color(left + 100, upper + 8),
                              color(left + 100, lower - 8)], as: .sample)
    r.record("removedEdgeColors", [
        color(left + 4, edge - 4), color(left + 4, edge + 4),
        color(left + 100, edge - 4), color(left + 100, edge + 4)
    ], as: .sample)
}

@MainActor
func probe_SwiftUI_List_card_after_trailing_removal(_ r: Recorder) {
    let journal = Journal()
    present(Rows(journal: journal, dropped: 2)) { window in
        let before = [0, 1, 2].compactMap { journal.frames[$0] }
        r.record("beforeFrames", before, as: before.isEmpty ? .value : .geometry)
        guard before.count == 3, let remove = journal.remove else {
            r.record("removed", false)
            return
        }
        let edge = cellRect(before[2])[1] + cellRect(before[2])[3]
        remove()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.3)
        window.layoutIfNeeded()
        journal.remove = nil
        let after = [0, 1, 2].filter { $0 != 2 }.compactMap { journal.frames[$0] }
        r.record("afterFrames", after, as: after.isEmpty ? .value : .geometry)
        guard after.count == 2 else { return }
        sampleCard(r, window, top: cellRect(after[0]), bottom: cellRect(after[1]), edge: edge)
    }
}
