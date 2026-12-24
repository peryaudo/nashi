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

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(), steps: Int = 0,
                              direction: LayoutDirection = .leftToRight) {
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
    }
}

private struct Leaf: View {
    let journal: Journal
    var body: some View {
        journal.counts["leaf", default: 0] += 1
        return Color.red.frame(width: 40, height: 20).measured("leaf")
    }
}

private struct Root: View {
    let journal: Journal
    @State private var step = 0
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { step += 1 }
        let amount = min(step, 0) + 4
        return Leaf(journal: journal)
            .clipShape(RoundedRectangle(cornerRadius: CGFloat(amount)))
            .shadow(radius: CGFloat(amount))
            .scaleEffect(1 + CGFloat(amount) / 10)
            .rotationEffect(.degrees(Double(amount)))
            .brightness(Double(amount) / 100)
            .saturation(1 + Double(amount) / 100)
            .contentShape(Rectangle())
            .allowsHitTesting(amount % 2 == 0)
            .zIndex(Double(amount))
            .position(x: CGFloat(60 + amount), y: 60)
            .frame(width: 200, height: 120)
            .measured("container")
    }
}

@MainActor
func probe_SwiftUI_ViewEffects_update_equal_parameters(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal, steps: 2)
}
