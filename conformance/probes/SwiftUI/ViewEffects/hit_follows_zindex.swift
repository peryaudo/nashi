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

@MainActor
func probe_SwiftUI_ViewEffects_hit_follows_zindex(_ r: Recorder) {
    observe(r, VStack(spacing: 30) {
        ZStack {
            Touch(name: "touch-first", color: .green).frame(width: 100, height: 60)
            Touch(name: "touch-second", color: .blue).frame(width: 100, height: 60)
        }
        ZStack {
            Touch(name: "touch-first", color: .green).frame(width: 100, height: 60).zIndex(1)
            Touch(name: "touch-second", color: .blue).frame(width: 100, height: 60)
        }
        ZStack {
            Touch(name: "touch-first", color: .green).frame(width: 100, height: 60)
            Touch(name: "touch-second", color: .blue).frame(width: 100, height: 60).zIndex(-1)
        }
    }.padding(.leading, 50).padding(.top, 100), touches: [(100, 130), (100, 220), (100, 310)])
}
