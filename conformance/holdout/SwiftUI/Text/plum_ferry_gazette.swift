// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
import CoreText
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
    // The sum of the channel differences of a pixel from a color.
    func far(_ x: Int, _ y: Int, from color: [Int]) -> Int {
        let offset = y * stride + x * 4
        return abs(Int(bytes[offset]) - color[0]) + abs(Int(bytes[offset + 1]) - color[1]) + abs(Int(bytes[offset + 2]) - color[2])
    }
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

@MainActor
private func withTestFace(_ r: Recorder, _ observe: () -> Void) {
    let file = "LiberationSans-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: file, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + file + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: "LiberationSans", size: 17) != nil else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

// Each text stands alone at the top left of a fixed width, in the test font; its lines are read
// as the bounding boxes of the ink of its picture, one box for each line.
@MainActor
private func lines(_ r: Recorder, _ key: String, _ text: String, width: CGFloat) {
    let journal = Journal()
    present(VStack {
        Text(verbatim: text)
            .font(.custom("LiberationSans", fixedSize: 20))
            .measured("text", journal)
            .frame(width: width, alignment: .leading)
    }) { window in
        guard let frame = journal.frames["text"], let canvas = draw(window) else {
            r.record(key + "Sampled", false)
            return
        }
        r.record(key + "Frame", frame, as: .geometry)
        let found = bands(canvas, [frame[0] - 4, frame[1] - 2, frame[2] + 8, frame[3] + 4])
        r.record(key + "LineCount", found.boxes.count)
        if !found.boxes.isEmpty { r.record(key + "Lines", found.boxes, as: .geometry) }
    }
}

@MainActor
func probe_SwiftUI_Text_plum_ferry_gazette(_ r: Recorder) {
    withTestFace(r) {
        lines(r, "mark", "mono mono mauve nemo ?", width: 200)
        lines(r, "wider", "moon moon moon ox evermore", width: 215)
        lines(r, "pair", "room room remove me so", width: 200)
    }
}
