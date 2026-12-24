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
func probe_SwiftUI_SymbolImages_table_frames_07(_ r: Recorder) {
    let names: [String] = [
        "text.below.photo", "text.book.closed", "text.cursor", "text.magnifyingglass",
        "text.pad.header", "text.viewfinder", "textformat.subscript", "textformat.superscript",
        "trash.circle", "trash.slash", "xmark.shield", "xmark.square",
        "checkmark.circle.fill", "exclamationmark.triangle.fill", "play.fill", "star.fill",
        "xmark.circle.fill", "plus.circle.fill", "minus.circle.fill", "pause.fill",
        "lock.fill", "checkmark.seal.fill", "heart.fill", "trash.fill",
        "bell.fill", "circle.fill", "bookmark.fill", "checkmark.square.fill",
        "folder.fill", "person.badge.key.fill", "person.fill.badge.plus", "bird.fill",
        "forward.end.fill", "mic.fill", "paperplane.fill", "arrowshape.turn.up.left.fill",
        "cup.and.saucer.fill", "icloud.and.arrow.down.fill", "icloud.fill", "photo.fill",
        "repeat.1.circle.fill", "square.grid.2x2.fill", "sun.max.fill", "app.badge.fill",
        "bell.badge.fill", "books.vertical.fill", "camera.fill", "chart.bar.fill",
        "delete.left.fill", "drop.fill", "exclamationmark.circle.fill", "externaldrive.fill.badge.icloud",
        "flame.fill", "info.circle.fill", "ladybug.fill", "mountain.2.fill",
        "pause.circle.fill", "person.2.fill", "person.fill", "photo.on.rectangle.angled.fill",
        "pin.fill", "play.circle.fill", "poweroutlet.type.b.fill", "video.fill"]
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
