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
func probe_SwiftUI_SymbolImages_table_frames_09(_ r: Recorder) {
    let names: [String] = [
        "square.stack.fill", "stop.fill", "sun.min.fill", "tray.fill",
        "triangle.fill", "wrench.adjustable.fill", "wrench.and.screwdriver.fill", "xmark.bin.fill",
        "battery.100percent", "cellularbars", "house.fill", "internaldrive.fill",
        "circle.grid.2x2.fill", "doc.on.doc.fill", "rectangle.portrait.on.rectangle.portrait.angled.fill", "archivebox.fill",
        "arrow.down.circle.fill", "arrow.triangle.2.circlepath.icloud.fill", "banknote.fill", "bubble.left.fill",
        "chart.pie.fill", "checkmark.icloud.fill", "doc.plaintext.fill", "envelope.circle.fill",
        "exclamationmark.icloud.fill", "externaldrive.fill", "face.smiling.inverse", "gearshape.2.fill",
        "graduationcap.fill", "hand.draw.fill", "hand.point.up.braille.fill", "hand.point.up.left.fill",
        "hand.raised.fill", "hare.fill", "icloud.slash.fill", "inset.filled.leadinghalf.rectangle",
        "line.3.horizontal.decrease.circle.fill", "line.horizontal.3.decrease.circle.fill", "link.circle.fill", "list.bullet.rectangle.fill",
        "list.clipboard.fill", "lock.circle.fill", "moon.zzz.fill", "person.crop.rectangle.stack.fill",
        "photo.badge.plus.fill", "plusminus.circle.fill", "repeat.circle.fill", "square.and.arrow.up.circle.fill",
        "square.and.line.vertical.and.square.fill", "square.grid.3x3.fill", "square.text.square.fill", "text.bubble.fill",
        "text.page.fill", "tree.fill", "wallet.fill"]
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
