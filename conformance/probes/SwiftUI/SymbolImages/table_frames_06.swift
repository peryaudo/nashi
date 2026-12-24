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
func probe_SwiftUI_SymbolImages_table_frames_06(_ r: Recorder) {
    let names: [String] = [
        "arrow.up.bin", "arrow.up.document", "arrow.up.forward.square", "arrow.up.left.and.down.right.and.arrow.up.right.and.down.left",
        "arrowshape.down", "arrowshape.turn.up.left.circle", "birthday.cake", "briefcase",
        "bubbles.and.sparkles", "building.2.crop.circle", "camera.circle", "camera.macro",
        "checkmark.diamond", "chevron.down.2", "chevron.left.forwardslash.chevron.right", "circle.hexagongrid",
        "clock.badge", "cloud.bolt", "code.on.square", "diamond",
        "doc.viewfinder", "document.badge.gearshape", "ellipsis.bubble", "figure.climbing",
        "figure.wave", "filemenu.and.selection", "folder.badge.gearshape", "gauge.with.dots.needle.bottom.100percent",
        "gearshape.arrow.trianglehead.2.clockwise.rotate.90", "goforward", "hare", "inset.filled.circle",
        "italic", "lightbulb", "line.horizontal.3.decrease.circle", "link.badge.plus",
        "list.bullet.indent", "list.clipboard", "mail.stack", "multiply",
        "multiply.circle", "music.note", "paperclip", "person.2.slash",
        "person.2.wave.2", "person.crop.circle.badge.checkmark", "person.crop.rectangle.stack", "person.slash",
        "plus.square", "point.3.filled.connected.trianglepath.dotted", "rectangle.and.pencil.and.ellipsis", "rectangle.and.text.magnifyingglass",
        "rectangle.grid.1x2", "rectangle.leftthird.inset.filled", "scanner", "shield.checkered",
        "shield.lefthalf.filled", "shield.slash", "slash.circle", "stop.circle",
        "strikethrough", "switch.2", "terminal", "text.append"]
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
