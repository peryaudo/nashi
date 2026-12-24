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
func probe_SwiftUI_SymbolImages_table_frames_05(_ r: Recorder) {
    let names: [String] = [
        "text.badge.checkmark", "text.badge.minus", "text.document", "text.page",
        "textformat", "textformat.size", "timer", "tray.and.arrow.up",
        "wand.and.sparkles", "waveform.path", "xmark.bin", "zzz",
        "key", "scope", "book", "play",
        "questionmark.app", "scroll", "arrow.2.circlepath", "gift",
        "pause", "globe.americas", "chart.bar.xaxis", "crown",
        "translate", "arrow.up.to.line", "arrowtriangle.down.circle", "bold",
        "bolt", "checkmark.square", "clock.arrow.2.circlepath", "doc.badge.arrow.up",
        "film", "minus.square", "plusminus", "qrcode",
        "rectangle", "signature", "arrow.up.arrow.down.circle", "arrowshape.down.circle",
        "bubble.left", "c.circle", "crop", "flame",
        "hammer", "list.dash.header.rectangle", "newspaper", "person.text.rectangle",
        "photo.stack", "play.tv", "rectangle.grid.3x2", "rectangle.on.rectangle",
        "square.grid.3x3", "square.stack.3d.up", "star.circle", "ant",
        "apps.iphone", "arrow.2.circlepath.circle", "arrow.clockwise.icloud", "arrow.down.and.line.horizontal.and.arrow.up",
        "arrow.triangle.2.circlepath.icloud", "arrow.turn.down.left", "arrow.up.and.down.text.horizontal", "arrow.up.and.line.horizontal.and.arrow.down"]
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
