// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: 1))
}

@MainActor
private func present<V: View>(_ root: V, _ body: (UIView) -> Void) {
    let host = UIHostingController(rootView: root)
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    host.view.backgroundColor = UIColor(red: 1, green: 1, blue: 1, alpha: 1)
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    body(host.view)
}

// For each shape: the first and last pixel row that is not white, as rows of the whole view,
// in the pixel column through the middle of the shape, and the colors of the two outermost
// painted rows at each end.
@MainActor
private func recordRows(_ r: Recorder, _ label: String, _ view: UIView, scale: CGFloat,
                        frames: [String: [Double]], names: [String]) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = scale
    format.opaque = false
    format.preferredRange = .standard
    let size = view.bounds.size
    let output = UIGraphicsImageRenderer(size: size, format: format).image { _ in
        view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
    }
    let width = Int(size.width * scale)
    let height = Int(size.height * scale)
    guard let cg = output.cgImage,
          let context = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8,
                                  bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                  bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
          let data = context.data else {
        r.record(label + "PixelsAvailable", false)
        return
    }
    context.setBlendMode(.copy)
    context.draw(cg, in: CGRect(x: 0, y: 0, width: width, height: height))
    let bytes = data.assumingMemoryBound(to: UInt8.self)
    for name in names {
        guard let frame = frames[name] else {
            r.record(label + "Missing_" + name, true)
            continue
        }
        let x = Int(((CGFloat(frame[0]) + CGFloat(frame[2]) / 2) * scale).rounded(.down))
        // Seven points beyond the frame hold a stroke of width ten and no neighbor.
        let top = max(0, Int(((CGFloat(frame[1]) - 7) * scale).rounded(.down)))
        let bottom = min(height - 1, Int(((CGFloat(frame[1] + frame[3]) + 7) * scale).rounded(.up)))
        guard x >= 0, x < width, top <= bottom else {
            r.record(label + "Outside_" + name, true)
            continue
        }
        func color(_ y: Int) -> [Double] {
            let offset = y * context.bytesPerRow + x * 4
            return (0..<4).map { Double(bytes[offset + $0]) / 255 }
        }
        let painted = (top...bottom).filter { y in
            let offset = y * context.bytesPerRow + x * 4
            return (0..<3).contains { bytes[offset + $0] < 251 }
        }
        guard let first = painted.first, let last = painted.last, last > first else {
            r.record(label + "Unpainted_" + name, true)
            continue
        }
        r.record(label + "Rows_" + name, [first, last])
        r.record(label + "Colors_" + name, [color(first), color(first + 1), color(last - 1), color(last)], as: .sample)
    }
    withExtendedLifetime(context) {}
}

// The column is centered in the safe area. A clear view below the shapes sets the column's
// height so that its top lies 40 points below the safe area, moved to the given part of a pixel.
@MainActor
private func column(_ r: Recorder, _ label: String, part: CGFloat, insets: UIEdgeInsets,
                    viewHeight: CGFloat, scale: CGFloat) {
    let ink = paint(0, 0, 0)
    let spacing: CGFloat = 20
    let target = (((insets.top + 40) * scale).rounded(.down) + part) / scale
    let safeHeight = viewHeight - insets.top - insets.bottom
    let ninth: CGFloat = 80 + 2.0 / 9
    let heights: [CGFloat] = [90.5, ninth, 120.5, 40.5, ninth]
    let shapesHeight: CGFloat = heights.reduce(0, +)
    let filler = safeHeight - 2 * (target - insets.top) - shapesHeight - spacing * 5
    let journal = Journal()
    let root = VStack(alignment: .center, spacing: spacing) {
            Circle().fill(ink).frame(width: 90.5, height: 90.5).measured("circleHalf")
            Rectangle().fill(ink).frame(width: ninth, height: ninth).measured("rectangleNinth")
            Circle().fill(ink).frame(width: 120.5, height: 120.5).measured("circleLarge")
            Rectangle().fill(ink).frame(width: 90.5, height: 40.5).measured("rectangleHalf")
            Circle().fill(ink).frame(width: ninth, height: ninth).measured("circleNinth")
        Color.clear.frame(width: 1, height: filler)
    }
    .measured("column")
    .environment(\.locale, Locale(identifier: "en_US"))
    .onPreferenceChange(Frames.self) { journal.frames = $0 }
    present(root) { view in
        r.record(label + "Filler", Double(filler))
        r.record(label + "Frames", journal.frames)
        recordRows(r, label, view, scale: scale, frames: journal.frames, names: ["circleHalf", "rectangleNinth", "circleLarge", "rectangleHalf", "circleNinth"])
    }
}

@MainActor
func probe_SwiftUI_ShapeKinds_column_rows_fractional_sizes(_ r: Recorder) {
    var insets = UIEdgeInsets.zero
    var viewHeight: CGFloat = 0
    var scale: CGFloat = 1
    present(Color.clear) { view in
        insets = view.safeAreaInsets
        viewHeight = view.bounds.height
        scale = view.window?.screen.scale ?? UIScreen.main.scale
    }
    r.record("insets", [Double(insets.top), Double(insets.left), Double(insets.bottom), Double(insets.right)])
    r.record("viewHeight", Double(viewHeight))
    r.record("scale", Double(scale))
    column(r, "whole", part: 0, insets: insets, viewHeight: viewHeight, scale: scale)
    column(r, "half", part: 0.5, insets: insets, viewHeight: viewHeight, scale: scale)
    column(r, "third", part: 1.0 / 3, insets: insets, viewHeight: viewHeight, scale: scale)
}
