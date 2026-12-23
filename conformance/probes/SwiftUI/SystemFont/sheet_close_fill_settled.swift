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

private struct Presenter: View {
    let journal: Journal
    @State private var presented = false

    var body: some View {
        journal.setShown = { presented = $0 }
        return Color.white.sheet(isPresented: $presented) {
            NavigationStack {
                Listed().toolbar {
                    ToolbarItem { Button(action: {}, label: { Text("Close") }) }
                }
            }
        }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_sheet_close_fill_settled(_ r: Recorder) {
    let journal = Journal()
    present(Presenter(journal: journal), journal: journal) { window in
        // A further settling interval before anything is read.
        ProbeRunLoop.run(for: 0.3)
        window.layoutIfNeeded()
        let frames = shapeFrames(window)
        r.record("shapeFrames", frames, as: .geometry)
        guard let canvas = draw(window), let box = frames.max(by: { $0[2] < $1[2] }) else {
            r.record("drawn", false)
            return
        }
        let (x, y, width, height) = (box[0], box[1], box[2], box[3])
        let fill = point(canvas, x + 4, y + height / 2)
        r.record("leadingInside", fill, as: .sample)
        r.record("trailingInside", point(canvas, x + width - 4, y + height / 2), as: .sample)
        r.record("topInside", point(canvas, x + width / 2, y + 4), as: .sample)
        r.record("bottomInside", point(canvas, x + width / 2, y + height - 4), as: .sample)
        let outside = [("leadingDarker", x - 5, y + height / 2), ("trailingDarker", x + width + 5, y + height / 2),
                       ("aboveDarker", x + width / 2, y - 5), ("belowDarker", x + width / 2, y + height + 5)]
        for (key, outsideX, outsideY) in outside {
            r.record(key, point(canvas, outsideX, outsideY)[1] < fill[1] - 0.02)
        }
        r.record("textDarkest", darkest(canvas, [x + 12, y + 12, width - 24, height - 24]), as: .sample)
    }
}
