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

private struct Hold {
    let dial = Cell<Double?>(0)
    let asked = Cell(false)
    let id: Int
    init(_ id: Int) { self.id = id }
    var animation: Animation { Animation(Freeze(id: id, dial: dial, asked: asked)) }
}

@MainActor
private final class Driver {
    var show: (Int) -> Void = { _ in }
    var tint: (Int) -> Void = { _ in }
}

@MainActor
private final class Log {
    var entries: [String] = []
}

/// Two numbers of state that the probe sets from outside, and the views made of them.
private struct Stage<Content: View>: View {
    let driver: Driver
    @State private var shown: Int
    @State private var color = 0
    let content: (Int, Int) -> Content
    init(_ driver: Driver, start: Int, @ViewBuilder content: @escaping (Int, Int) -> Content) {
        self.driver = driver
        self.content = content
        _shown = State(initialValue: start)
    }
    var body: some View {
        driver.show = { shown = $0 }
        driver.tint = { color = $0 }
        return content(shown, color)
    }
}

/// A container 200 by 220 at (100, 100) whose content starts at (140, 130).
private struct Spot<Content: View>: View {
    @ViewBuilder let content: () -> Content
    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear
            content()
        }
        .padding(.leading, 40)
        .padding(.top, 30)
        .frame(width: 200, height: 220, alignment: .topLeading)
        .padding(.leading, 100)
        .padding(.top, 100)
    }
}

private func block(_ color: UIColor, _ width: CGFloat, _ height: CGFloat) -> some View {
    Color(color).frame(width: width, height: height)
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

/// The top left 402 by 400 points of the window, drawn at two pixels per point.
private struct Canvas {
    let bytes: [UInt8]
    let rowBytes: Int

    @MainActor
    init?(_ window: UIWindow) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = false
        format.preferredRange = .standard
        let image = UIGraphicsImageRenderer(size: CGSize(width: 402, height: 400), format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        guard let cg = image.cgImage,
              let context = CGContext(data: nil, width: 804, height: 800, bitsPerComponent: 8,
                                      bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue),
              let data = context.data else { return nil }
        context.setBlendMode(.copy)
        context.draw(cg, in: CGRect(x: 0, y: 0, width: 804, height: 800))
        rowBytes = context.bytesPerRow
        let start = data.assumingMemoryBound(to: UInt8.self)
        bytes = Array(UnsafeBufferPointer(start: start, count: context.bytesPerRow * 800))
        withExtendedLifetime(context) {}
    }

    /// RGBA of the pixel that holds the point.
    func color(_ x: Double, _ y: Double) -> [Double] {
        let offset = Int(y * 2) * rowBytes + Int(x * 2) * 4
        return (0..<4).map { Double(bytes[offset + $0]) / 255 }
    }

    /// For red, green and blue (0, 1, 2), the rectangle, in points, around the pixels in which that one leads.
    func inks() -> [[Double]] {
        var left = [804, 804, 804], right = [-1, -1, -1], first = [800, 800, 800], last = [-1, -1, -1]
        bytes.withUnsafeBufferPointer { data in
            for row in 0..<800 {
                var offset = row * rowBytes
                for column in 0..<804 {
                    let r = data[offset], g = data[offset &+ 1], b = data[offset &+ 2]
                    offset &+= 4
                    if r == g && g == b { continue }
                    let parts = (Int(r), Int(g), Int(b))
                    let hue: Int
                    if parts.0 - parts.1 > 8 && parts.0 - parts.2 > 8 { hue = 0 }
                    else if parts.1 - parts.0 > 8 && parts.1 - parts.2 > 8 { hue = 1 }
                    else if parts.2 - parts.0 > 8 && parts.2 - parts.1 > 8 { hue = 2 }
                    else { continue }
                    if column < left[hue] { left[hue] = column }
                    if column > right[hue] { right[hue] = column }
                    if row < first[hue] { first[hue] = row }
                    last[hue] = row
                }
            }
        }
        return (0..<3).map { hue in
            if right[hue] < 0 { return [] }
            return [Double(left[hue]) / 2, Double(first[hue]) / 2,
                    Double(right[hue] + 1 - left[hue]) / 2, Double(last[hue] + 1 - first[hue]) / 2]
        }
    }
}

private let red = 0, green = 1, blue = 2

/// Records, for each hue, the rectangle it covers and the color at its middle.
@MainActor
private func look(_ r: Recorder, _ key: String, _ window: UIWindow, _ hues: [Int] = [0],
                  points: [(Double, Double)] = []) {
    ProbeRunLoop.run(for: 0.03)
    guard let canvas = Canvas(window) else { r.record(key, "not drawn"); return }
    let inks = hues.isEmpty ? [] : canvas.inks()
    for hue in hues {
        let name = key + ["Red", "Green", "Blue"][hue]
        let found = inks[hue]
        if found.isEmpty {
            r.record(name, found)
        } else {
            r.record(name, found, as: .geometry)
            r.record(name + "Color", canvas.color(found[0] + found[2] / 2, found[1] + found[3] / 2), as: .sample)
        }
    }
    for (index, point) in points.enumerated() {
        r.record(key + "Point\(index)", canvas.color(point.0, point.1), as: .sample)
    }
}

/// Makes the change in the held animation, looks at each fraction of it and then lets it end.
@MainActor
private func held(_ r: Recorder, _ key: String, _ window: UIWindow, _ hold: Hold, _ hues: [Int] = [0],
                  at fractions: [Double] = [0, 0.5, 1], points: [(Double, Double)] = [], change: () -> Void) {
    withAnimation(hold.animation) { change() }
    for fraction in fractions {
        hold.dial.value = fraction
        look(r, key + "At\(Int(fraction * 100))", window, hues, points: points)
    }
    hold.dial.value = nil
    look(r, key + "Ended", window, hues, points: points)
}

/// The view comes and then goes, each in its own held animation.
@MainActor
private func comeAndGo<V: View>(_ r: Recorder, _ content: V, _ driver: Driver, _ hues: [Int] = [0],
                                at fractions: [Double] = [0, 0.5, 1], points: [(Double, Double)] = []) {
    let come = Hold(1), go = Hold(2)
    mounted(content) { window in
        look(r, "before", window, hues, points: points)
        held(r, "come", window, come, hues, at: fractions, points: points) { driver.show(1) }
        held(r, "go", window, go, hues, at: fractions, points: points) { driver.show(0) }
    }
    r.record("askedCome", come.asked.value)
    r.record("askedGo", go.asked.value)
}

/// animation(_:value:) on the view in the branch, before and after transition(_:) (U3).
@MainActor
func probe_SwiftUI_Transitions_animation_inside_branch(_ r: Recorder) {
    let driver = Driver()
    let hold = Hold(1), other = Hold(2)
    let stage = Stage(driver, start: 0) { shown, _ in
        Spot {
            VStack(alignment: .leading, spacing: 20) {
                ZStack(alignment: .topLeading) {
                    if shown == 1 {
                        block(.red, 80, 40)
                            .animation(hold.animation, value: shown)
                            .transition(AnyTransition.move(edge: .leading))
                    }
                }
                .frame(width: 80, height: 40, alignment: .topLeading)
                ZStack(alignment: .topLeading) {
                    if shown == 1 {
                        block(.blue, 80, 40)
                            .transition(AnyTransition.move(edge: .leading))
                            .animation(hold.animation, value: shown)
                    }
                }
                .frame(width: 80, height: 40, alignment: .topLeading)
            }
        }
    }
    mounted(stage) { window in
        driver.show(1)
        for fraction in [0.0, 0.5] {
            hold.dial.value = fraction
            look(r, "comeAt\(Int(fraction * 100))", window, [0, 2])
        }
        hold.dial.value = nil
        other.dial.value = nil
        look(r, "comeEnded", window, [0, 2])
        hold.dial.value = 0
        driver.show(0)
        for fraction in [0.0, 0.5] {
            hold.dial.value = fraction
            look(r, "goAt\(Int(fraction * 100))", window, [0, 2])
        }
        hold.dial.value = nil
        other.dial.value = nil
        look(r, "goEnded", window, [0, 2])
        hold.dial.value = 0
    }
    r.record("asked", hold.asked.value)
    r.record("otherAsked", other.asked.value)
}
