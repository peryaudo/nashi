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

// The darkest pixel inside a box given in points.
private func darkest(_ canvas: Canvas, _ rect: [Double]) -> [Double] {
    var found = (sum: Int.max, x: 0, y: 0)
    for y in Int(rect[1] * 3)..<Int((rect[1] + rect[3]) * 3) {
        for x in Int(rect[0] * 3)..<Int((rect[0] + rect[2]) * 3) {
            let pixel = canvas.at(x, y)
            let sum = pixel[0] + pixel[1] + pixel[2]
            if sum < found.sum { found = (sum, x, y) }
        }
    }
    return canvas.unit(found.x, found.y)
}

private func point(_ canvas: Canvas, _ x: Double, _ y: Double) -> [Double] {
    canvas.unit(Int(x * 3), Int(y * 3))
}

@MainActor
private final class Journal {
    var setShown: ((Bool) -> Void)?
}

@MainActor
private func present<V: View>(_ root: V, journal: Journal, inspect: (UIWindow) -> Void) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    let settle = {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.15)
        window.layoutIfNeeded()
    }
    defer {
        journal.setShown?(false)
        settle()
        journal.setShown = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    if let setShown = journal.setShown {
        setShown(true)
        settle()
    }
    inspect(window)
}

private struct Listed: View {
    var body: some View {
        List { Color.clear.frame(height: 40) }.navigationTitle(" ")
    }
}

// The views of the window's navigation bars that are not hidden.
@MainActor
private func shown(_ view: UIView, inBar: Bool) -> [UIView] {
    if view.isHidden || view.alpha == 0 { return [] }
    let bar = inBar || view is UINavigationBar
    return (bar ? [view] : []) + view.subviews.flatMap { shown($0, inBar: bar) }
}

// The distinct frames, leading first, of bar views that are 44 points high and narrower than half the screen.
@MainActor
private func shapeFrames(_ window: UIWindow) -> [[Double]] {
    var found: [[Double]] = []
    for view in shown(window, inBar: false) {
        let frame = view.convert(view.bounds, to: window)
        let box = [frame.minX, frame.minY, frame.width, frame.height].map {
            (Double($0) * 1_000_000).rounded() / 1_000_000
        }
        if abs(box[3] - 44) < 0.5 && box[2] > 0 && box[2] < 200 && !found.contains(box) { found.append(box) }
    }
    return found.sorted { ($0[0], $0[2]) < ($1[0], $1[2]) }
}

@MainActor
func probe_SwiftUI_SystemFont_swatch_label_capsule_points(_ r: Recorder) {
    let root = NavigationStack {
        Listed()
            .toolbar { ToolbarItem { Button(action: {}, label: { Color(UIColor(red: 0.2, green: 0.5, blue: 0.3, alpha: 1)).frame(width: 30, height: 20) }) } }
    }
    present(root, journal: Journal()) { window in
        let frames = shapeFrames(window)
        r.record("shapeFrames", frames, as: .geometry)
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        for (index, box) in frames.enumerated() {
            let (x, y, width, height) = (box[0], box[1], box[2], box[3])
            let fill = point(canvas, x + width / 2, y + 4)
            r.record("topInside\(index)", fill, as: .sample)
            r.record("bottomInside\(index)", point(canvas, x + width / 2, y + height - 4), as: .sample)
            r.record("belowDarker\(index)", point(canvas, x + width / 2, y + height + 5)[1] < fill[1] - 0.02)
        }
        if let box = frames.max(by: { $0[2] < $1[2] }) {
            r.record("swatchMiddle", point(canvas, box[0] + box[2] / 2, box[1] + box[3] / 2), as: .sample)
        }
    }
}
