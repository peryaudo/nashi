// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var focus: (@MainActor () -> Void)?
}

// Records the global frame and then the safe area insets (top, leading, bottom, trailing).
private struct Reader: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Reader(journal: journal, name: name) }
    }
}

private let red = Color(.sRGB, red: 1, green: 0, blue: 0)
private let green = Color(.sRGB, red: 0, green: 1, blue: 0)
private let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

@MainActor
private func observe<V: View>(_ r: Recorder, _ key: String, points: [CGPoint] = [],
                              _ make: (Journal) -> V) {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: make(journal).environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record(key + ".frames", journal.frames, as: .geometry)
    if !points.isEmpty {
        r.samples(key + ".pixels", host.view, size: host.view.bounds.size, points: points)
    }
}

@MainActor
func probe_SwiftUI_SafeAreaInsets_small_square_beside_broad_strip(_ r: Recorder) {
    for (key, alignment) in [("first", HorizontalAlignment.leading), ("last", .trailing)] {
        observe(r, key) { journal in
            green.frame(width: 80, height: 80).measured("view", journal)
                .safeAreaInset(edge: .top, alignment: alignment, spacing: 0) {
                    red.frame(width: 220, height: 24).measured("bar", journal)
                }
                .measured("result", journal)
        }
    }
    for (key, alignment) in [("high", VerticalAlignment.top), ("low", .bottom)] {
        observe(r, key) { journal in
            green.frame(width: 80, height: 80).measured("view", journal)
                .safeAreaInset(edge: .trailing, alignment: alignment, spacing: 0) {
                    red.frame(width: 36, height: 500).measured("bar", journal)
                }
                .measured("result", journal)
        }
    }
}
