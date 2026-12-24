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
func probe_SwiftUI_SymbolImages_mossy_kingfisher_circling(_ r: Recorder) {
    let names: [String] = [
        "chevron.right", "magnifyingglass", "sparkles", "line.3.horizontal.decrease.circle",
        "quote.opening", "message", "exclamationmark.circle", "xmark.icloud.fill",
        "moon", "arrow.right", "dot.radiowaves.right", "questionmark.square.dashed",
        "arrow.down.to.line", "doc.text.magnifyingglass", "list.bullet.below.rectangle", "record.circle",
        "video.slash", "applewatch", "arrow.up.right.circle", "bubble.right",
        "chevron.backward.circle", "cube", "envelope.open", "globe.europe.africa",
        "icloud.and.arrow.up", "mappin.and.ellipse", "play.rectangle", "shield",
        "storefront", "textformat", "play", "arrowtriangle.down.circle",
        "signature", "photo.stack", "arrow.down.and.line.horizontal.and.arrow.up", "birthday.cake",
        "cloud.bolt", "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "multiply", "rectangle.and.pencil.and.ellipsis",
        "switch.2", "trash.circle", "pause.fill", "person.fill.badge.plus",
        "square.grid.2x2.fill", "flame.fill", "video.fill", "bolt.fill",
        "exclamationmark.bubble.fill", "hourglass.tophalf.fill", "person.circle.fill", "questionmark.circle.fill",
        "stop.fill", "circle.grid.2x2.fill", "envelope.circle.fill", "icloud.slash.fill",
        "plusminus.circle.fill"]
    present(ZStack {
        ForEach(names, id: \.self) { name in
            Image(systemName: name).font(.body).imageScale(.medium).measured(name)
        }
    }) { _, frames in
        var sizes: [String: [Double]] = [:]
        for (name, frame) in frames { sizes[name] = [frame[2], frame[3]] }
        r.record("sizeCount", sizes.count)
        if !sizes.isEmpty { r.record("sizes", sizes, as: .geometry) }
    }
}
