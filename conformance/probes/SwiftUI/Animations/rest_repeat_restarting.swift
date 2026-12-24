// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

/// A value behind a lock: an animation may be asked from any thread.
private final class Cell<T>: @unchecked Sendable {
    private let lock = ProbeLock()
    private var stored: T
    init(_ value: T) { stored = value }
    var value: T {
        get { lock.lock(); defer { lock.unlock() }; return stored }
        set { lock.lock(); defer { lock.unlock() }; stored = newValue }
    }
}

@MainActor
private final class Driver {
    var steps: [() -> Void] = []
}

/// Puts the content at the top left of a white full-screen window and hands the window over.
@MainActor
private func mounted<V: View>(_ content: V, _ body: (UIWindow) -> Void) {
    let page = ZStack(alignment: .topLeading) {
        Color(UIColor.white)
        content
    }
    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    .ignoresSafeArea()
    let host = UIHostingController(rootView: page)
    let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    body(window)
}

/// The top left 200 by 300 points of the window, drawn at three pixels per point.
private struct Canvas {
    let bytes: [UInt8]
    let rowBytes: Int

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 3
        format.opaque = false
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: CGSize(width: 200, height: 300), format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: 600, height: 900, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: 600, height: 900))
        rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: context.bytesPerRow * 900))
        withExtendedLifetime(context) {}
    }

    /// RGBA of the pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        let offset = Int(y * 3) * rowBytes + Int(x * 3) * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }

    /// The rectangle, in points, around the pixels of a band of rows that are far from white.
    func ink(from top: Int = 0, to bottom: Int = 300) -> [Double] {
        var left = 600, right = -1, first = 900, last = -1
        for row in (top * 3)..<(bottom * 3) {
            for column in 0..<600 {
                let offset = row * rowBytes + column * 4
                let distance = 765 - Int(bytes[offset]) - Int(bytes[offset + 1]) - Int(bytes[offset + 2])
                if distance > 255 {
                    if column < left { left = column }
                    if column > right { right = column }
                    if row < first { first = row }
                    if row > last { last = row }
                }
            }
        }
        if right < 0 { return [] }
        return [Double(left) / 3, Double(first) / 3, Double(right + 1 - left) / 3, Double(last + 1 - first) / 3]
    }
}

private func ink(_ r: Recorder, _ key: String, _ canvas: Canvas?, from top: Int = 0, to bottom: Int = 300) {
    let found = canvas?.ink(from: top, to: bottom) ?? []
    if found.isEmpty { r.record(key, found) } else { r.record(key, found, as: .geometry) }
}

private func dot(_ r: Recorder, _ key: String, _ canvas: Canvas?, _ x: Double, _ y: Double) {
    if let canvas { r.record(key, canvas.color(x, y), as: .sample) }
    else { r.record(key, "not drawn") }
}

private struct Subject: View {
    let driver: Driver
    let measured: Cell<[Double]>
    @State private var changed = false
    var body: some View {
        driver.steps = [{ withAnimation(.linear(duration: 0.1).repeatCount(3, autoreverses: false)) { changed = true } }]
        return VStack(alignment: .leading, spacing: 20) {
            Color(UIColor.red).frame(width: 30, height: 30).opacity(changed ? 0.4 : 1)
            Color(UIColor.red).frame(width: 30, height: 30).offset(x: changed ? 70 : 0)
            Color(UIColor.red).frame(width: 30, height: 30).scaleEffect(changed ? 1.5 : 1, anchor: .topLeading)
            (changed ? Color(UIColor.blue) : Color(UIColor.red))
                .background {
                    GeometryReader { proxy in
                        let _ = measured.value = [Double(proxy.size.width), Double(proxy.size.height)]
                        Color.clear
                    }
                }
                .frame(width: changed ? 110 : 30, height: 30)
        }.padding(20)
    }
}

@MainActor
func probe_SwiftUI_Animations_rest_repeat_restarting(_ r: Recorder) {
    let measured = Cell<[Double]>([0])
    let driver = Driver()
    mounted(Subject(driver: driver, measured: measured)) { window in
        driver.steps.first?()
        ProbeRunLoop.run(for: 0.6)
        let canvas = Canvas(window)
        dot(r, "opacity", canvas, 35, 35)
        ink(r, "offset", canvas, from: 68, to: 102)
        ink(r, "scale", canvas, from: 118, to: 168)
        ink(r, "frame", canvas, from: 169, to: 215)
        dot(r, "color", canvas, 35, 185)
    }
    r.record("measured", measured.value, as: .geometry)
}
