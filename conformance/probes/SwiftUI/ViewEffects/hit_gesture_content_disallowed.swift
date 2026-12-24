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
    var counts: [String: Int] = [:]
    var events: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private func paint(_ red: CGFloat, _ green: CGFloat, _ blue: CGFloat, _ alpha: CGFloat = 1) -> Color {
    Color(UIColor(red: red, green: green, blue: blue, alpha: alpha))
}

private func box(_ color: Color, _ width: CGFloat, _ height: CGFloat) -> some View {
    color.frame(width: width, height: height)
}

private struct Touch: UIViewRepresentable {
    let name: String
    let color: UIColor
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.backgroundColor = color
        view.accessibilityIdentifier = name
        return view
    }
    func updateUIView(_ uiView: UIView, context: Context) {}
}

// The name of the probe's own view that a touch at each point reaches, "unnamed" for any other view.
@MainActor
private func reached(_ view: UIView, _ points: [(Int, Int)]) -> [String] {
    points.map { x, y in
        guard let hit = view.hitTest(CGPoint(x: x, y: y), with: nil) else { return "nil" }
        var next: UIView? = hit
        while let current = next, current !== view {
            if let name = current.accessibilityIdentifier, name.hasPrefix("touch-") {
                return String(name.dropFirst(6))
            }
            next = current.superview
        }
        return "unnamed"
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(), steps: Int = 0,
                              direction: LayoutDirection = .leftToRight, touches: [(Int, Int)] = []) {
    let host = UIHostingController(rootView: root
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .ignoresSafeArea()
        .environment(\.layoutDirection, direction)
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.overrideUserInterfaceStyle = .light
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let label = "step" + String(step)
        if journal.frames.isEmpty { r.record(label + "Frames", journal.frames) }
        else { r.record(label + "Frames", journal.frames, as: .geometry) }
        if !journal.counts.isEmpty { r.record(label + "Counts", journal.counts) }
        if !journal.events.isEmpty { r.record(label + "Events", journal.events) }
        if !touches.isEmpty { r.record(label + "Reached", reached(host.view, touches)) }
    }
}

private struct Over<Content: View>: View {
    let content: Content
    var body: some View {
        ZStack {
            Touch(name: "touch-ground", color: .yellow).frame(width: 120, height: 80)
            content
        }
    }
}

@MainActor
func probe_SwiftUI_ViewEffects_hit_gesture_content_disallowed(_ r: Recorder) {
    observe(r, VStack(spacing: 20) {
        Over(content: paint(0.2, 0.6, 0.4).frame(width: 120, height: 80).onTapGesture {})
        Over(content: paint(0.2, 0.6, 0.4).frame(width: 120, height: 80).onTapGesture {}.allowsHitTesting(false))
        Over(content: paint(0.2, 0.6, 0.4).frame(width: 120, height: 80).allowsHitTesting(false).onTapGesture {})
    }.padding(.leading, 60).padding(.top, 100), touches: [(120, 140), (120, 240), (120, 340)])
}
