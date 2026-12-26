// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

// Border pixels and dot places of a secure field with six characters.

// Premultiplied sRGB pixels of a view's drawing at three pixels to a point.
private struct Picture {
    var width = 0
    var height = 0
    var bytes: [UInt8] = []

    @MainActor
    init?(_ view: UIView, hierarchy: Bool) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: view.bounds.size, format: format).image { output in
            if hierarchy {
                _ = view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
            } else {
                view.layer.render(in: output.cgContext)
            }
        }
        guard let drawn = image.cgImage,
              let context = CGContext(data: nil, width: drawn.width, height: drawn.height, bitsPerComponent: 8,
                                      bytesPerRow: drawn.width * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else {
            return nil
        }
        context.setBlendMode(.copy)
        context.draw(drawn, in: CGRect(x: 0, y: 0, width: drawn.width, height: drawn.height))
        width = drawn.width
        height = drawn.height
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: drawn.width * drawn.height * 4))
        withExtendedLifetime(context) {}
    }

    // Column and row are counted in pixels from the top left.
    func color(_ column: Int, _ row: Int) -> [Double] {
        guard column >= 0, column < width, row >= 0, row < height else { return [0, 0, 0, 0] }
        let offset = (row * width + column) * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }
}

// The stretches of pixel columns, or rows, that hold a painted pixel, in points.
private func runs(_ flags: [Bool], from first: Int) -> [[Double]] {
    var found: [[Double]] = []
    var start: Int?
    for index in 0...flags.count {
        let painted = index < flags.count && flags[index]
        if painted, start == nil { start = index }
        if !painted, let begun = start {
            found.append([Double(first + begun) / 3, Double(first + index) / 3])
            start = nil
        }
    }
    return found
}

private func recordPainted(_ r: Recorder, _ key: String, _ picture: Picture, columns: Range<Int>, rows: Range<Int>,
                           _ painted: ([Double]) -> Bool) {
    let x = runs(columns.map { column in rows.contains { painted(picture.color(column, $0)) } }, from: columns.lowerBound)
    let y = runs(rows.map { row in columns.contains { painted(picture.color($0, row)) } }, from: rows.lowerBound)
    r.record(key + ".columnRuns", x.count)
    r.record(key + ".rowRuns", y.count)
    if !x.isEmpty { r.record(key + ".columns", x, as: .geometry) }
    if !y.isEmpty { r.record(key + ".rows", y, as: .geometry) }
}

private struct FieldFrame: PreferenceKey {
    static let defaultValue: [Double] = []
    static func reduce(value: inout [Double], nextValue: () -> [Double]) {
        let next = nextValue()
        if !next.isEmpty { value = next }
    }
}

@MainActor
private final class Journal {
    var frame: [Double] = []
}

// Hosts a field 150 points wide at (10, 10) on a plain background and records the border's pixels.
@MainActor
private func report<V: View>(_ r: Recorder, _ content: V, style: UIUserInterfaceStyle, dots: Bool = false) {
    let journal = Journal()
    let root = content
        .textFieldStyle(.roundedBorder)
        .frame(width: 150)
        .background(GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: FieldFrame.self, value: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ])
        })
        .padding(.leading, 10).padding(.top, 10)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(style == .dark ? Color.black : Color.white)
        .ignoresSafeArea()
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(FieldFrame.self) { journal.frame = $0 }
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 170, height: 70))
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.isHidden = false
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    let frame = journal.frame
    guard frame.count == 4, let picture = Picture(host.view, hierarchy: true) else {
        r.record("pixelsAvailable", false)
        return
    }
    r.record("frame", frame, as: .geometry)
    let left = Int((frame[0] * 3).rounded())
    let top = Int((frame[1] * 3).rounded())
    let middle = Int(((frame[0] + frame[2] / 2) * 3).rounded())
    let center = Int(((frame[1] + frame[3] / 2) * 3).rounded())
    // From 2 points outside the edge to 4 points inside it, one sample a pixel.
    r.record("top", (top - 6..<top + 12).map { picture.color(middle, $0) }, as: .sample)
    r.record("left", (left - 6..<left + 12).map { picture.color($0, center) }, as: .sample)
    r.record("inside", [picture.color(middle, center)], as: .sample)
    if dots {
        // Dark pixels inside the field, clear of its border.
        let columns = left + 9..<left + Int((frame[2] * 3).rounded()) - 9
        let rows = top + 6..<top + Int((frame[3] * 3).rounded()) - 6
        recordPainted(r, "dots", picture, columns: columns, rows: rows) { $0[0] + $0[1] + $0[2] < 1.2 }
    }
}

@MainActor
func probe_SwiftUI_TextFields_look_rounded_border_secure(_ r: Recorder) {
    report(r, SecureField("", text: .constant("abcdef")), style: .light, dots: true)
}
