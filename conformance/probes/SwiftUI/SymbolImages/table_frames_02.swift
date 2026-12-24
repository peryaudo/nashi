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
func probe_SwiftUI_SymbolImages_table_frames_02(_ r: Recorder) {
    let names: [String] = [
        "shippingbox", "square.and.arrow.down", "square.stack", "tag",
        "text.bubble", "wallet.pass", "wifi.slash", "arrow.backward",
        "arrow.counterclockwise", "arrow.down.to.line", "arrow.left.arrow.right", "arrow.left.arrow.right.circle",
        "arrow.up.circle", "badge.plus.radiowaves.right", "bell.badge", "book.closed",
        "character.bubble", "checkmark.seal", "checkmark.shield", "chevron.down.circle",
        "doc.text.magnifyingglass", "envelope", "face.smiling", "faceid",
        "highlighter", "house", "icloud.and.arrow.down", "icloud.slash",
        "laptopcomputer.and.arrow.down", "line.3.horizontal", "line.3.horizontal.decrease", "list.bullet.below.rectangle",
        "livephoto.slash", "lock.shield", "mic", "network.slash",
        "pencil.line", "person.badge.key", "person.crop.circle.badge.exclamationmark", "photo.badge.plus",
        "pip.enter", "play.circle", "record.circle", "rectangle.grid.2x2",
        "sidebar.left", "slider.horizontal.3", "speaker", "sun.max",
        "testtube.2", "textformat.abc", "tray.full", "trophy",
        "video", "video.slash", "wand.and.stars", "wifi",
        "wifi.exclamationmark.circle", "xmark.icloud", "1.circle", "2.circle",
        "3.circle", "5.arrow.trianglehead.clockwise", "5.arrow.trianglehead.counterclockwise", "antenna.radiowaves.left.and.right.slash"]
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
