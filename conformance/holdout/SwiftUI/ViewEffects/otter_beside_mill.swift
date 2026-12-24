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

@MainActor
func probe_SwiftUI_ViewEffects_otter_beside_mill(_ r: Recorder) {
    observe(r, HStack(spacing: 7) {
        box(.blue, 34, 47).measured("a").zIndex(-3).measured("zIndex")
        box(.blue, 34, 47).measured("b").contentShape(.interaction, Rectangle()).allowsHitTesting(true).measured("hit")
        box(.blue, 34, 47).measured("c").saturation(0).brightness(-0.4).measured("color")
        box(.blue, 34, 47).measured("d").shadow(color: .green, radius: 3, x: -25, y: 11).measured("shadow")
        box(.blue, 34, 47).measured("e").clipShape(RoundedRectangle(cornerRadius: 12)).clipped(antialiased: true).measured("clip")
        box(.blue, 34, 47).measured("neighbor")
    }.measured("stack").padding(.leading, 11).padding(.top, 130))
}
