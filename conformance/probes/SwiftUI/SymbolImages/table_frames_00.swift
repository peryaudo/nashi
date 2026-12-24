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
func probe_SwiftUI_SymbolImages_table_frames_00(_ r: Recorder) {
    let names: [String] = [
        "xmark", "checkmark", "trash", "plus",
        "square.and.arrow.up", "chevron.right", "ellipsis", "info.circle",
        "chevron.forward", "pencil", "arrow.clockwise", "safari",
        "chevron.down", "circle", "checkmark.circle", "doc.on.doc",
        "magnifyingglass", "lock", "calendar", "camera",
        "chevron.left", "exclamationmark.triangle", "link", "star",
        "arrow.2.squarepath", "at", "person.crop.circle", "sparkles",
        "arrow.up", "chevron.backward", "eye", "folder",
        "list.bullet", "photo.on.rectangle.angled", "arrow.up.arrow.down", "clock",
        "gear", "gearshape", "line.3.horizontal.decrease.circle", "photo",
        "questionmark.circle", "waveform", "bookmark", "chevron.up.chevron.down",
        "doc", "eye.slash", "globe", "bell",
        "person.badge.plus", "quote.opening", "server.rack", "tray",
        "xmark.circle", "arrow.down.circle", "arrow.uturn.down", "arrowshape.up.circle",
        "bird", "chart.bar", "doc.text", "gearshape.arrow.triangle.2.circlepath",
        "message", "number", "speaker.slash", "square.grid.2x2"]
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
