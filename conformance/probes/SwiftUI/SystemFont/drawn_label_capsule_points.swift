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

private func point(_ canvas: Canvas, _ x: Double, _ y: Double) -> [Double] {
    canvas.unit(Int(x * 3), Int(y * 3))
}

private func rounded(_ rect: CGRect) -> [Double] {
    [rect.minX, rect.minY, rect.width, rect.height].map { (Double($0) * 1_000_000).rounded() / 1_000_000 }
}

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
}

// Notes the global frame of the view it lies behind.
private struct Marker: View {
    let journal: Journal
    let name: String

    var body: some View {
        GeometryReader { proxy in note(proxy) }
    }

    private func note(_ proxy: GeometryProxy) -> Color {
        journal.frames[name] = rounded(proxy.frame(in: .global))
        return Color.clear
    }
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

// The distinct frames, leading first, of bar views that are 44 points high and narrower than the screen.
@MainActor
private func shapeFrames(_ window: UIWindow) -> [[Double]] {
    var found: [[Double]] = []
    for view in shown(window, inBar: false) {
        let frame = rounded(view.convert(view.bounds, to: window))
        if abs(frame[3] - 44) < 0.5 && frame[2] > 0 && frame[2] < 390 && !found.contains(frame) { found.append(frame) }
    }
    return found.sorted { ($0[0], $0[2]) < ($1[0], $1[2]) }
}

// Presents one screen and records, under keys that start with `prefix`, the shape frames, the noted
// frames, the fill inside each shape and the fill above and below the middle of each noted frame.
@MainActor
private func observe<V: View>(_ r: Recorder, _ prefix: String, _ journal: Journal, _ root: V) {
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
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
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
    let shapes = shapeFrames(window)
    r.record(prefix + "ShapeFrames", shapes, as: shapes.isEmpty ? .value : .geometry)
    let noted = journal.frames
    r.record(prefix + "ContentFrames", noted, as: noted.isEmpty ? .value : .geometry)
    guard let canvas = draw(window) else {
        r.record(prefix + "Drawn", false)
        return
    }
    for (index, box) in shapes.enumerated() {
        let (x, y, width, height) = (box[0], box[1], box[2], box[3])
        r.record(prefix + "TopInside\(index)", point(canvas, x + width / 2, y + 4), as: .sample)
        r.record(prefix + "LeadingInside\(index)", point(canvas, x + 3, y + height / 2), as: .sample)
        r.record(prefix + "TrailingInside\(index)", point(canvas, x + width - 3, y + height / 2), as: .sample)
    }
    // The bar's row of shapes spans 62 to 106 points from the top.
    for (name, frame) in noted.sorted(by: { $0.key < $1.key }) {
        let middle = frame[0] + frame[2] / 2
        r.record(prefix + "Above_" + name, point(canvas, middle, 66), as: .sample)
        r.record(prefix + "Below_" + name, point(canvas, middle, 102), as: .sample)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_drawn_label_capsule_points(_ r: Recorder) {
    let format = UIGraphicsImageRendererFormat()
    format.scale = 3
    format.preferredRange = .standard
    let picture = UIGraphicsImageRenderer(size: CGSize(width: 30, height: 20), format: format).image { context in
        UIColor(red: 0.6, green: 0.2, blue: 0.4, alpha: 1).setFill()
        context.fill(CGRect(x: 0, y: 0, width: 30, height: 20))
    }
    let pictured = Journal()
    observe(r, "image", pictured, NavigationStack {
        Listed().toolbar { ToolbarItem {
            Button(action: {}, label: { Image(uiImage: picture.withRenderingMode(.alwaysOriginal)).background { Marker(journal: pictured, name: "label") } })
        } }
    })
    let narrow = Journal()
    observe(r, "narrow", narrow, NavigationStack {
        Listed().toolbar { ToolbarItem {
            Button(action: {}, label: {
                Path { $0.addRect(CGRect(x: 0, y: 0, width: 40, height: 20)) }
                    .frame(width: 40, height: 20)
                    .background { Marker(journal: narrow, name: "label") }
            })
        } }
    })
    let wide = Journal()
    observe(r, "wide", wide, NavigationStack {
        Listed().toolbar { ToolbarItem {
            Button(action: {}, label: {
                Path { $0.addRect(CGRect(x: 0, y: 0, width: 100, height: 20)) }
                    .frame(width: 100, height: 20)
                    .background { Marker(journal: wide, name: "label") }
            })
        } }
    })
    let stacked = Journal()
    observe(r, "stack", stacked, NavigationStack {
        Listed().toolbar { ToolbarItem {
            Button(action: {}, label: {
                HStack {
                    Text("Go")
                    Color(UIColor(red: 0.2, green: 0.5, blue: 0.3, alpha: 1)).frame(width: 20, height: 20)
                }
                .background { Marker(journal: stacked, name: "label") }
            })
        } }
    })
}
