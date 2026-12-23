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
private func present<V: View>(_ view: V, style: UIUserInterfaceStyle, direction: LayoutDirection,
                              inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: view
        .environment(\.locale, Locale(identifier: "en_US"))
        .environment(\.layoutDirection, direction))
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
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.3)
    window.layoutIfNeeded()
    inspect(window)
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

// The card around one row, in pixels, read from the drawing: its sides along the row's middle line,
// its top and bottom (up to the lines between rows) along one column that holds no content.
private struct Cell {
    let left: Int
    let right: Int
    let top: Int
    let bottom: Int
    let card: [Int]
    let column: Int
    let middle: Int
}

private func cell(_ canvas: Canvas, frame: [Double], column: Double) -> Cell {
    let x = Int(column * 3)
    let y = Int(((frame[1] + frame[3] / 2) * 3).rounded())
    let card = canvas.at(x, y)
    var left = 0
    while left < x && distance(canvas.at(left, y), card) > 4 { left += 1 }
    var right = canvas.width
    while right > x && distance(canvas.at(right - 1, y), card) > 4 { right -= 1 }
    var top = y
    while top > y - 450 && distance(canvas.at(x, top - 1), card) <= 4 { top -= 1 }
    var bottom = y
    while bottom < y + 450 && distance(canvas.at(x, bottom), card) <= 4 { bottom += 1 }
    return Cell(left: left, right: right, top: top, bottom: bottom, card: card, column: x, middle: y)
}

private struct Mark {
    var minX: Int
    var maxX: Int
    var minY: Int
    var maxY: Int
    var strongest: (x: Int, y: Int, amount: Int)
    var pixels: [(x: Int, y: Int)]
}

private func mark(_ canvas: Canvas, _ pixels: [(x: Int, y: Int)], card: [Int]) -> Mark {
    var found = Mark(minX: Int.max, maxX: 0, minY: Int.max, maxY: 0, strongest: (0, 0, -1), pixels: pixels)
    for pixel in pixels {
        found.minX = min(found.minX, pixel.x)
        found.maxX = max(found.maxX, pixel.x + 1)
        found.minY = min(found.minY, pixel.y)
        found.maxY = max(found.maxY, pixel.y + 1)
        let amount = distance(canvas.at(pixel.x, pixel.y), card)
        if amount > found.strongest.amount { found.strongest = (pixel.x, pixel.y, amount) }
    }
    return found
}

// The side a mark's tip is on: where the middle third of its rows lies against the other two.
private func tip(_ found: Mark) -> String {
    let third = Double(found.maxY - found.minY) / 3
    var inner: [Int] = []
    var outer: [Int] = []
    for pixel in found.pixels {
        let v = Double(pixel.y - found.minY) + 0.5
        if v >= third && v <= 2 * third { inner.append(pixel.x) } else { outer.append(pixel.x) }
    }
    guard !inner.isEmpty, !outer.isEmpty else { return "neither" }
    let innerMean: Double = Double(inner.reduce(0, +)) / Double(inner.count)
    let outerMean: Double = Double(outer.reduce(0, +)) / Double(outer.count)
    let difference = innerMean - outerMean
    return difference > 1 ? "right" : difference < -1 ? "left" : "neither"
}

// Pixels of a region that stand out from the card at least half as much as the strongest one.
private func standingOut(_ canvas: Canvas, xs: Range<Int>, ys: Range<Int>, card: [Int],
                         excluded: [[Double]] = []) -> [(x: Int, y: Int)] {
    var found: [(x: Int, y: Int, amount: Int)] = []
    for y in ys {
        for x in xs {
            let covered = excluded.contains { rect in
                let left: Double = rect[0] * 3 - 1
                let right: Double = (rect[0] + rect[2]) * 3 + 1
                let top: Double = rect[1] * 3 - 1
                let bottom: Double = (rect[1] + rect[3]) * 3 + 1
                return Double(x + 1) > left && Double(x) < right && Double(y + 1) > top && Double(y) < bottom
            }
            let amount = distance(canvas.at(x, y), card)
            if !covered && amount > 12 { found.append((x, y, amount)) }
        }
    }
    let strongest = found.map { $0.amount }.max() ?? 0
    return found.filter { $0.amount * 2 >= strongest }.map { (x: $0.x, y: $0.y) }
}

// One row's mark in the trailing 40 points of its card, placed from the cell's trailing edge, top and bottom.
@MainActor
private func inspectRow(_ r: Recorder, _ canvas: Canvas, _ name: String, frame: [Double], rightToLeft: Bool) {
    let row = cell(canvas, frame: frame, column: Double(canvas.width) / 6)
    r.record(name + "Label", frame, as: .geometry)
    r.record(name + "Cell", [Double(row.left) / 3, Double(row.top) / 3,
                             Double(row.right - row.left) / 3, Double(row.bottom - row.top) / 3], as: .geometry)
    r.record(name + "CardColor", canvas.unit(row.column, row.middle), as: .sample)
    let outside = rightToLeft ? row.left - 24 : row.right + 24
    r.record(name + "GroundColor", canvas.unit(outside, row.middle), as: .sample)
    let xs = rightToLeft ? row.left..<(row.left + 120) : (row.right - 120)..<row.right
    let pixels = standingOut(canvas, xs: xs, ys: (row.top + 1)..<max(row.top + 1, row.bottom - 1), card: row.card)
    r.record(name + "HasMark", !pixels.isEmpty)
    guard !pixels.isEmpty else {
        let inward = rightToLeft ? row.left + 60 : row.right - 60
        r.record(name + "TrailingCardColor", canvas.unit(inward, row.middle), as: .sample)
        return
    }
    let found = mark(canvas, pixels, card: row.card)
    let inset = rightToLeft ? found.minX - row.left : row.right - found.maxX
    r.record(name + "MarkBox", [Double(inset) / 3, Double(found.minY - row.top) / 3, Double(row.bottom - found.maxY) / 3,
                                Double(found.maxX - found.minX) / 3, Double(found.maxY - found.minY) / 3], as: .geometry)
    r.record(name + "MarkColor", canvas.unit(found.strongest.x, found.strongest.y), as: .sample)
    r.record(name + "MarkTip", tip(found))
    let centerX = (found.minX + found.maxX) / 2
    let centerY = (found.minY + found.maxY) / 2
    r.record(name + "AroundColors", [canvas.unit(found.minX - 12, centerY), canvas.unit(found.maxX + 12, centerY),
                                     canvas.unit(centerX, found.minY - 12), canvas.unit(centerX, found.maxY + 12)],
             as: .sample)
}

private struct RowLabel: View {
    let journal: Journal
    let id: Int
    let height: CGFloat
    var body: some View {
        Measured(journal: journal, id: id, content: Color.clear.frame(height: height))
    }
}

@MainActor
func probe_SwiftUI_List_link_mark_inactive_links(_ r: Recorder) {
    let journal = Journal()
    present(NavigationStack {
        List {
            Section {
                Color.clear.frame(height: 20)
                NavigationLink(value: nil as Int?) { RowLabel(journal: journal, id: 0, height: 30) }
                NavigationLink(value: "absent") { RowLabel(journal: journal, id: 1, height: 30) }
                NavigationLink(value: 3) { RowLabel(journal: journal, id: 2, height: 30) }.disabled(true)
                NavigationLink(value: 4) { RowLabel(journal: journal, id: 3, height: 30) }
                Color.clear.frame(height: 20)
            }
        }
        .navigationDestination(for: Int.self) { _ in EmptyView() }
    }, style: .light, direction: .leftToRight) { window in
        let names = ["nilValue", "unmatched", "disabled", "enabled"]
        r.record("rowCount", journal.frames.count)
        guard journal.frames.count == names.count, let canvas = draw(window) else {
            r.record("sampled", false)
            return
        }
        for (index, name) in names.enumerated() {
            guard let frame = journal.frames[index] else { continue }
            inspectRow(r, canvas, name, frame: frame, rightToLeft: false)
        }
    }
}
