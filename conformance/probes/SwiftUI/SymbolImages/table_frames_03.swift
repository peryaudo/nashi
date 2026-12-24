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
func probe_SwiftUI_SymbolImages_table_frames_03(_ r: Recorder) {
    let names: [String] = [
        "applewatch", "applewatch.slash", "arrow.down.circle.dotted", "arrow.down.doc",
        "arrow.down.right", "arrow.down.right.and.arrow.up.left", "arrow.trianglehead.clockwise", "arrow.turn.down.right",
        "arrow.turn.up.left", "arrow.up.forward", "arrow.up.left.and.arrow.down.right", "arrow.up.right.circle",
        "arrow.up.right.square", "arrow.uturn.backward", "arrow.uturn.backward.circle", "arrow.uturn.down.circle",
        "arrow.uturn.forward", "arrow.uturn.right", "backward.end", "bell.and.waves.left.and.right",
        "book.pages", "bookmark.slash", "bubble.right", "calendar.badge.clock",
        "calendar.badge.plus", "camera.macro.circle", "character.book.closed", "chart.bar.yaxis",
        "chart.line.uptrend.xyaxis", "checklist.checked", "checklist.unchecked", "checkmark.icloud",
        "checkmark.rectangle", "chevron.backward.circle", "chevron.compact.up", "chevron.left.2",
        "chevron.right.2", "chevron.up.circle", "circle.lefthalf.filled", "circle.righthalf.filled",
        "circle.slash", "clock.arrow.trianglehead.counterclockwise.rotate.90", "cloud", "cloud.sun",
        "cube", "cylinder.split.1x2", "delete.left", "doc.badge.gearshape",
        "doc.badge.plus", "doc.plaintext", "doc.text.viewfinder", "doc.zipper",
        "ellipsis.curlybraces", "envelope.badge", "envelope.circle", "envelope.open",
        "exclamationmark.octagon", "externaldrive", "faxmachine", "figure.2.circle",
        "flag", "flask", "folder.badge.minus", "folder.badge.person.crop"]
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
