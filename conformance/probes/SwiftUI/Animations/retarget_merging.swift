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

/// An animation that stays at a fraction of the change for as long as the dial holds one.
private struct Freeze: CustomAnimation {
    let id: Int
    let dial: Cell<Double?>
    let asked: Cell<Bool>
    var consulted = Cell(false)
    static func == (lhs: Freeze, rhs: Freeze) -> Bool { lhs.id == rhs.id }
    func hash(into hasher: inout Hasher) { hasher.combine(id) }
    nonisolated func animate<V: VectorArithmetic>(value: V, time: TimeInterval, context: inout AnimationContext<V>) -> V? {
        asked.value = true
        guard let fraction = dial.value else { return nil }
        var part = value
        part.scale(by: fraction)
        return part
    }
    nonisolated func shouldMerge<V: VectorArithmetic>(previous: Animation, value: V, time: TimeInterval, context: inout AnimationContext<V>) -> Bool {
        consulted.value = true
        return true
    }
}

private struct Subject: View {
    let driver: Driver
    let first: Animation
    let second: Animation
    @State private var step = 0
    var body: some View {
        driver.steps = [{ withAnimation(first) { step = 1 } }, { withAnimation(second) { step = 2 } }]
        return Color(UIColor.red).frame(width: 30, height: 30)
            .offset(x: CGFloat([0, 80, 140, 0][step])).padding(20)
    }
}

@MainActor
func probe_SwiftUI_Animations_retarget_merging(_ r: Recorder) {
    let early = Cell<Double?>(0.5)
    let late = Cell<Double?>(0)
    let earlyAsked = Cell(false)
    let lateAsked = Cell(false)
    let consulted = Cell(false)
    let driver = Driver()
    let first = Animation(Freeze(id: 1, dial: early, asked: earlyAsked))
    let second = Animation(Freeze(id: 2, dial: late, asked: lateAsked, consulted: consulted))
    mounted(Subject(driver: driver, first: first, second: second)) { window in
        @MainActor func look(_ name: String) {
            ProbeRunLoop.run(for: 0.08)
            ink(r, name, Canvas(window))
        }
        driver.steps[0]()
        look("underWay")
        driver.steps[1]()
        look("secondAtStart")
        late.value = 0.5
        look("secondAtHalf")
        early.value = 1
        look("firstComplete")
        late.value = nil
        early.value = nil
        look("ended")
    }
    r.record("secondAsked", lateAsked.value)
    r.record("consulted", consulted.value)
}
