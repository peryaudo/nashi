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

private struct Pushed: View {
    var body: some View {
        NavigationStack(path: .constant([1])) {
            Color.clear.navigationDestination(for: Int.self) { _ in Listed() }
        }
    }
}

@MainActor
func probe_SwiftUI_SystemFont_return_circle_fill_points(_ r: Recorder) {
    present(Pushed(), journal: Journal()) { window in
        guard let canvas = draw(window) else {
            r.record("drawn", false)
            return
        }
        let fill = point(canvas, 20, 84)
        r.record("leadingInside", fill, as: .sample)
        r.record("trailingInside", point(canvas, 54, 84), as: .sample)
        r.record("topInside", point(canvas, 38, 66), as: .sample)
        r.record("bottomInside", point(canvas, 38, 102), as: .sample)
        // Outside the circle only whether it is darker than the fill: the shadow there is the material's.
        r.record("cornerDarker", point(canvas, 18, 64)[1] < fill[1] - 0.02)
        r.record("besideDarker", point(canvas, 64, 84)[1] < fill[1] - 0.02)
    }
}
