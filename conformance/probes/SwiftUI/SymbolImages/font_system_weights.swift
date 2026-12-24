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
func probe_SwiftUI_SymbolImages_font_system_weights(_ r: Recorder) {
    present(VStack(spacing: 8) {
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .ultraLight)).measured("ultraLight")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .thin)).measured("thin")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .light)).measured("light")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .regular)).measured("regular")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .medium)).measured("medium")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .semibold)).measured("semibold")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .bold)).measured("bold")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .heavy)).measured("heavy")
        Image(systemName: "square.and.arrow.up").font(.system(size: 40, weight: .black)).measured("black")
    }) { _, frames in
        record(r, "frames", frames)
    }
}
