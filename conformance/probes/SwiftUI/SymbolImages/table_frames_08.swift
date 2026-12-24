// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreGraphics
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
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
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
private func present<V: View>(_ root: V, style: UIUserInterfaceStyle = .light,
                              inspect: (UIWindow, [String: [Double]]) -> Void) {
    let journal = Journal()
    let host = UIHostingController(rootView: root
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { [journal] found in
            MainActor.assumeIsolated { journal.frames = found }
        })
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.overrideUserInterfaceStyle = style
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.1)
    window.layoutIfNeeded()
    inspect(window, journal.frames)
}

@MainActor
private func record(_ r: Recorder, _ key: String, _ frames: [String: [Double]]) {
    r.record(key + "Count", frames.count)
    if !frames.isEmpty { r.record(key, frames, as: .geometry) }
}

@MainActor
func probe_SwiftUI_SymbolImages_table_frames_08(_ r: Recorder) {
    let names: [String] = [
        "xmark.octagon.fill", "1.circle.fill", "2.circle.fill", "3.circle.fill",
        "arrow.up.circle.fill", "arrowshape.turn.up.left.circle.fill", "arrowtriangle.down.fill", "arrowtriangle.up.fill",
        "backward.end.fill", "battery.100", "bolt.fill", "bolt.trianglebadge.exclamationmark.fill",
        "bubble.right.fill", "checkmark.rectangle.fill", "chevron.up.circle.fill", "circlebadge.fill",
        "clear.fill", "clock.fill", "doc.text.fill", "dollarsign.circle.fill",
        "ellipsis.circle.fill", "exclamationmark.bubble.fill", "exclamationmark.shield.fill", "flag.fill",
        "flask.fill", "forward.fill", "gearshape.fill", "globe.americas.fill",
        "hand.tap.fill", "hand.wave.fill", "hands.sparkles.fill", "hourglass.bottomhalf.fill",
        "hourglass.tophalf.fill", "icloud.and.arrow.up.fill", "key.fill", "keyboard.fill",
        "lightbulb.max.fill", "lock.slash.fill", "minus.square.fill", "moon.fill",
        "multiply.circle.fill", "paintpalette.fill", "person.3.fill", "person.circle.fill",
        "person.crop.circle.badge.xmark.fill", "person.crop.circle.fill", "person.fill.and.arrow.left.and.arrow.right", "person.fill.checkmark",
        "person.fill.viewfinder", "photo.badge.exclamationmark.fill", "photo.stack.fill", "play.rectangle.fill",
        "plus.message.fill", "plus.square.fill", "questionmark.circle.fill", "quote.bubble.fill",
        "rectangle.grid.2x2.fill", "rectangle.stack.badge.person.crop.fill", "rectangle.stack.fill", "speaker.slash.fill",
        "speaker.wave.2.fill", "square.and.arrow.down.fill", "square.and.arrow.up.fill", "square.stack.3d.up.fill"]
    present(ZStack {
        ForEach(names, id: \.self) { name in
            Image(systemName: name).measured(name)
        }
    }) { _, frames in
        var sizes: [String: [Double]] = [:]
        for (name, frame) in frames { sizes[name] = [frame[2], frame[3]] }
        r.record("sizeCount", sizes.count)
        if !sizes.isEmpty { r.record("sizes", sizes, as: .geometry) }
    }
}
