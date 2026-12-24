// SPDX-License-Identifier: Apache-2.0
import Foundation
import Observation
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

/// An animation that stays at a fraction of the change for as long as the dial holds one.
private struct Freeze: CustomAnimation {
    let id: Int
    let dial: Cell<Double?>
    let asked: Cell<Bool>
    static func == (lhs: Freeze, rhs: Freeze) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        asked.value = true
        guard let fraction = dial.value else { return nil }
        var part = value
        part.scale(by: fraction)
        return part
    }
}

private struct Subject: View {
    let driver: Driver
    let hold: Animation
    @State private var upper = false
    @State private var lower = false
    var body: some View {
        driver.steps = [{ withAnimation(hold) { upper = true; withAnimation(nil) { lower = true } } }]
        return VStack(spacing: 0) {
            Color(UIColor.red).frame(width: 60, height: 60).opacity(upper ? 0.25 : 1)
            Color(UIColor.red).frame(width: 60, height: 60).opacity(lower ? 0.25 : 1)
        }
    }
}

@Observable
private final class Model {
    var upper = false
}

private struct Modelled: View {
    let driver: Driver
    let hold: Animation
    let model: Model
    @State private var lower = false
    var body: some View {
        driver.steps = [{ withAnimation(hold) { lower = true }; model.upper = true }]
        return VStack(spacing: 0) {
            Color(UIColor.red).frame(width: 60, height: 60).opacity(model.upper ? 0.25 : 1)
            Color(UIColor.red).frame(width: 60, height: 60).opacity(lower ? 0.25 : 1)
        }
    }
}

@MainActor
func probe_SwiftUI_Animations_held_nil_nested_after_write(_ r: Recorder) {
    let dial = Cell<Double?>(0)
    let asked = Cell(false)
    let driver = Driver()
    mounted(Subject(driver: driver, hold: Animation(Freeze(id: 1, dial: dial, asked: asked)))) { window in
        driver.steps.first?()
        ProbeRunLoop.run(for: 0.2)
        let canvas = Canvas(window)
        dot(r, "upper", canvas, 30, 30)
        dot(r, "lower", canvas, 30, 90)
    }
    r.record("asked", asked.value)
    let modelDial = Cell<Double?>(0)
    let modelAsked = Cell(false)
    let modelled = Driver()
    let model = Model()
    mounted(Modelled(driver: modelled, hold: Animation(Freeze(id: 2, dial: modelDial, asked: modelAsked)), model: model)) { window in
        modelled.steps.first?()
        ProbeRunLoop.run(for: 0.2)
        let canvas = Canvas(window)
        dot(r, "modelAfter", canvas, 30, 30)
        dot(r, "stateInside", canvas, 30, 90)
    }
    r.record("modelledAsked", modelAsked.value)
}
