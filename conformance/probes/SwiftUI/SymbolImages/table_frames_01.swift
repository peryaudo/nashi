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
func probe_SwiftUI_SymbolImages_table_frames_01(_ r: Recorder) {
    let names: [String] = [
        "arrow.down", "arrow.forward", "arrow.up.right", "arrowshape.turn.up.left",
        "box.truck", "clock.arrow.circlepath", "ellipsis.circle", "exclamationmark.circle",
        "fork.knife", "iphone", "minus.circle", "network.badge.shield.half.filled",
        "paintpalette", "person.badge.minus", "plus.circle", "questionmark",
        "quote.bubble", "repeat", "xmark.icloud.fill", "antenna.radiowaves.left.and.right",
        "applewatch.radiowaves.left.and.right", "doc.on.clipboard", "doc.richtext", "exclamationmark.bubble",
        "gobackward.10", "goforward.10", "heart", "livephoto",
        "lock.open", "moon", "network", "paperplane",
        "photo.on.rectangle", "pin", "rectangle.portrait.and.arrow.right", "square",
        "square.and.pencil", "wifi.exclamationmark", "archivebox", "arrow.left",
        "arrow.right", "arrow.triangle.2.circlepath", "bell.slash", "books.vertical",
        "bubble.left.and.bubble.right", "bubble.left.and.text.bubble.right", "building.2", "building.columns",
        "captions.bubble", "chevron.up", "document.on.document", "dot.radiowaves.right",
        "folder.badge.plus", "forward.end", "largecircle.fill.circle", "lock.rotation",
        "pencil.and.scribble", "person", "person.2", "person.3",
        "person.crop.circle.badge.xmark", "photo.badge.exclamationmark", "questionmark.square.dashed", "repeat.1"]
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
