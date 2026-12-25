// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import CoreText
import Observation
import ProbeKit

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var counts: [String: Int] = [:]
}

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

private struct Measured: ViewModifier {
    let journal: Journal
    let name: String
    func body(content: Content) -> some View {
        content
            .background {
                GeometryReader { proxy in
                    let rect = proxy.frame(in: .global)
                    Color.clear.preference(key: Frames.self, value: [name: [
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

private extension View {
    @MainActor func measured(_ name: String, _ journal: Journal) -> some View {
        modifier(Measured(journal: journal, name: name))
    }
}

private func block(_ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height)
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

private func topThenLeft(_ a: [Double], _ b: [Double]) -> Bool {
    a[1] == b[1] ? a[0] < b[0] : a[1] < b[1]
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ journal: Journal) {
    r.record(key + "Count", journal.frames.count)
    if !journal.frames.isEmpty { r.record(key, journal.frames, as: .geometry) }
}

@MainActor
private func recordSwitches(_ r: Recorder, _ key: String, _ window: UIWindow) {
    let found = descendants(window).compactMap { $0 as? UISwitch }
    r.record(key + "SwitchCount", found.count)
    if !found.isEmpty {
        r.record(key + "SwitchFrames", found.map { box($0, in: window) }.sorted(by: topThenLeft), as: .geometry)
        r.record(key + "SwitchValues", found.map { $0.isOn })
    }
}

@MainActor
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light, wait: TimeInterval = 0.12,
                              inspect: (UIWindow) -> Void) {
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
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: wait)
    window.layoutIfNeeded()
    inspect(window)
}

@MainActor
private func settle(_ window: UIWindow) {
    ProbeRunLoop.run(for: 0.08)
    window.layoutIfNeeded()
}

private struct Canvas {
    let width: Int
    let height: Int
    let stride: Int
    let bytes: [UInt8]

    func at(_ x: Int, _ y: Int) -> [Int] {
        let column = min(max(x, 0), width - 1)
        let row = min(max(y, 0), height - 1)
        let offset = row * stride + column * 4
        return (0..<4).map { Int(bytes[offset + $0]) }
    }

    // The color at a point of the window.
    func color(_ x: Double, _ y: Double) -> [Double] {
        at(Int(x * 3), Int(y * 3)).map { Double($0) / 255 }
    }
}

private extension Canvas {
    // The sum of the channel differences of a pixel from a color, without making an array.
    func far(_ x: Int, _ y: Int, from color: [Int]) -> Int {
        let offset = y * stride + x * 4
        return abs(Int(bytes[offset]) - color[0]) + abs(Int(bytes[offset + 1]) - color[1]) + abs(Int(bytes[offset + 2]) - color[2])
    }

    // The first and last column of a row that differ from a color, when at least `samples` of
    // every twelfth column differ; read coarsely first so that empty rows cost little.
    func span(_ y: Int, _ left: Int, _ right: Int, from color: [Int], over limit: Int, samples: Int) -> (Int, Int)? {
        var count = 0
        var x = left
        while x < right {
            if far(x, y, from: color) > limit { count += 1 }
            x += 12
        }
        guard count >= samples else { return nil }
        var first = left
        while far(first, y, from: color) <= limit && first < right - 1 { first += 1 }
        var last = right - 1
        while far(last, y, from: color) <= limit && last > first { last -= 1 }
        return (first, last)
    }
}

// The filled cards on the background: runs of pixel rows in which something about 200 points
// wide or more differs from the color at the left edge of the window. A card is [x, y, width, height].
private func cards(_ canvas: Canvas) -> [[Double]] {
    var result: [[Double]] = []
    var found: [(Int, Int)] = []
    var top = 0
    func close(_ bottom: Int) {
        if found.count >= 24 {
            let middle = found[found.count / 2]
            result.append([Double(middle.0) / 3, Double(top) / 3, Double(middle.1 - middle.0 + 1) / 3,
                           Double(bottom - top) / 3])
        }
        found = []
    }
    for y in 0..<canvas.height {
        if let run = canvas.span(y, 0, canvas.width, from: canvas.at(1, y), over: 10, samples: 50) {
            if found.isEmpty { top = y }
            found.append(run)
        } else if !found.isEmpty {
            close(y)
        }
    }
    close(canvas.height)
    return result
}

// The separators inside a card: rows with a run of at least 150 points that differs from the
// card's fill, read beside the content. Each is [x, y, width].
private func separators(_ canvas: Canvas, _ card: [Double]) -> [[Double]] {
    let left = Int((card[0] * 3).rounded())
    let right = min(Int(((card[0] + card[2]) * 3).rounded()), canvas.width)
    let top = Int((card[1] * 3).rounded())
    let bottom = min(Int(((card[1] + card[3]) * 3).rounded()), canvas.height)
    var result: [[Double]] = []
    var last = -10
    guard bottom - top > 60 else { return result }
    for y in (top + 30)..<(bottom - 30) {
        if let run = canvas.span(y, left, right, from: canvas.at(left + 18, y), over: 12, samples: 37) {
            if y - last > 2 { result.append([Double(run.0) / 3, Double(y) / 3, Double(run.1 - run.0 + 1) / 3]) }
            last = y
        }
    }
    return result
}

@MainActor
private func recordCards(_ r: Recorder, _ key: String, _ canvas: Canvas) -> [[Double]] {
    let found = cards(canvas)
    r.record(key + "CardCount", found.count)
    if !found.isEmpty { r.record(key + "Cards", found, as: .geometry) }
    let lines = found.flatMap { separators(canvas, $0) }
    r.record(key + "SeparatorCount", lines.count)
    if !lines.isEmpty { r.record(key + "Separators", lines, as: .geometry) }
    return found
}

@MainActor
private func recordRows(_ r: Recorder, _ key: String, _ window: UIWindow) {
    guard let canvas = draw(window) else {
        r.record(key + "Drawn", false)
        return
    }
    _ = recordCards(r, key, canvas)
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

// The runs of pixel rows inside a rectangle (in points) that differ from the color at its top left.
// Each run is its bounding box in points and the color in it that differs most.
private func bands(_ canvas: Canvas, _ rect: [Double]) -> (boxes: [[Double]], colors: [[Double]]) {
    let left = max(Int((rect[0] * 3).rounded()), 0)
    let top = max(Int((rect[1] * 3).rounded()), 0)
    let right = min(Int(((rect[0] + rect[2]) * 3).rounded()), canvas.width)
    let bottom = min(Int(((rect[1] + rect[3]) * 3).rounded()), canvas.height)
    var boxes: [[Double]] = []
    var colors: [[Double]] = []
    guard right > left, bottom > top else { return (boxes, colors) }
    let ground = canvas.at(left, top)
    var current: (minX: Int, maxX: Int, minY: Int, maxY: Int, strongest: [Int], far: Int)?
    func close() {
        guard let found = current else { return }
        boxes.append([Double(found.minX) / 3, Double(found.minY) / 3,
                      Double(found.maxX - found.minX + 1) / 3, Double(found.maxY - found.minY + 1) / 3])
        colors.append(found.strongest.map { Double($0) / 255 })
        current = nil
    }
    for y in top..<bottom {
        var minX = Int.max
        var maxX = Int.min
        var strongest: [Int] = ground
        var far = 0
        for x in left..<right {
            let d = canvas.far(x, y, from: ground)
            if d > 40 {
                minX = min(minX, x)
                maxX = max(maxX, x)
                if d > far { far = d; strongest = canvas.at(x, y) }
            }
        }
        if far == 0 {
            if let found = current, y - found.maxY > 3 { close() }
            continue
        }
        if let found = current {
            current = (min(found.minX, minX), max(found.maxX, maxX), found.minY, y,
                       far > found.far ? strongest : found.strongest, max(far, found.far))
        } else {
            current = (minX, maxX, y, y, strongest, far)
        }
    }
    close()
    return (boxes, colors)
}

@MainActor
private func recordInk(_ r: Recorder, _ key: String, _ canvas: Canvas, _ rect: [Double], colors: Bool = true) {
    let found = bands(canvas, rect)
    r.record(key + "BandCount", found.boxes.count)
    if !found.boxes.isEmpty {
        r.record(key + "Bands", found.boxes, as: .geometry)
        if colors { r.record(key + "BandColors", found.colors, as: .sample) }
    }
}

// The ink of the middle band of the window, where this view's parts stand, in window points. Only
// that band is drawn and read.
@MainActor
private func middleInk(_ window: UIWindow) -> (boxes: [[Double]], colors: [[Double]])? {
    let top: CGFloat = 300
    let size = CGSize(width: window.bounds.width, height: 300)
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.opaque = false
    format.preferredRange = .standard
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        _ = window.drawHierarchy(in: CGRect(origin: CGPoint(x: 0, y: -top), size: window.bounds.size),
                                 afterScreenUpdates: true)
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
    let canvas = Canvas(width: width, height: height, stride: stride, bytes: bytes)
    let found = bands(canvas, [0, 0, Double(size.width), Double(size.height)])
    return (found.boxes.map { [$0[0], $0[1] + Double(top), $0[2], $0[3]] }, found.colors)
}

@MainActor
private func picture(_ r: Recorder, _ key: String, _ view: some View) -> [[Double]] {
    var result: [[Double]] = []
    present(view, wait: 0.15) { window in
        #if !NASHI_TARGET_PROBE_HOST
        r.screenshot(key, window)
        #endif
        guard let found = middleInk(window) else { return }
        result = found.boxes
        r.record(key + "BandCount", found.boxes.count)
        if !found.boxes.isEmpty {
            r.record(key + "Bands", found.boxes, as: .geometry)
            r.record(key + "BandColors", found.colors, as: .sample)
        }
    }
    return result
}

@MainActor
func probe_SwiftUI_FormParts_unavailable_search_empty_string(_ r: Recorder) {
    let query = ""
    let search = picture(r, "search", ContentUnavailableView.search(text: query))
    let quoted = picture(r, "candidate", ContentUnavailableView {
        Label("No Results for \u{201C}\(query)\u{201D}", systemImage: "magnifyingglass")
    } description: {
        Text("Check the spelling or try a new search.")
    })
    r.record("equalsQuotedCandidate", !search.isEmpty && search == quoted)
    let plain = picture(r, "plain", ContentUnavailableView {
        Label("No Results", systemImage: "magnifyingglass")
    } description: {
        Text("Check the spelling or try a new search.")
    })
    r.record("equalsPlainCandidate", !search.isEmpty && search == plain)
}
