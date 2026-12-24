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
func probe_SwiftUI_SymbolImages_table_frames_04(_ r: Recorder) {
    let names: [String] = [
        "gauge.with.dots.needle.33percent", "gearshape.2", "globe.europe.africa", "gobackward",
        "hand.draw", "hand.raised", "hand.raised.slash", "hand.tap",
        "hand.thumbsdown", "hand.thumbsup", "hand.wave", "hifispeaker",
        "icloud", "icloud.and.arrow.up", "infinity", "internaldrive",
        "key.horizontal", "key.icloud", "keyboard", "laptopcomputer.and.iphone",
        "leaf", "list.bullet.rectangle", "list.bullet.rectangle.portrait", "mail",
        "mappin.and.ellipse", "minus", "note.text", "party.popper",
        "pencil.and.list.clipboard", "pencil.slash", "person.2.circle", "person.3.sequence",
        "person.crop.circle.badge.plus", "phone", "pin.slash", "play.rectangle",
        "plus.bubble", "poweroutlet.type.b", "qrcode.viewfinder", "questionmark.folder",
        "rectangle.compress.vertical", "rectangle.expand.vertical", "rectangle.portrait.and.arrow.forward", "rectangle.split.2x1",
        "rectangle.stack", "rectangle.stack.badge.minus", "shield", "shield.checkerboard",
        "shuffle", "sidebar.right", "slowmo", "smiley",
        "sparkle.magnifyingglass", "speaker.wave.2", "speaker.wave.3", "square.on.square",
        "square.on.square.dashed", "storefront", "suitcase", "sun.min",
        "sunrise", "sunset", "tablecells", "text.alignleft"]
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
