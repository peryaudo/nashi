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
func probe_SwiftUI_SafeAreaInsets_padding_forms_on_flexible_and_fixed(_ r: Recorder) {
    observe(r, "length") { journal in red.measured("view", journal).safeAreaPadding(20).measured("result", journal) }
    observe(r, "insets") { journal in
        red.measured("view", journal)
            .safeAreaPadding(EdgeInsets(top: 10, leading: 20, bottom: 30, trailing: 40))
            .measured("result", journal)
    }
    observe(r, "oneEdge") { journal in red.measured("view", journal).safeAreaPadding(.bottom, 40).measured("result", journal) }
    observe(r, "fixed") { journal in
        red.frame(width: 100, height: 60).measured("view", journal).safeAreaPadding(.bottom, 40).measured("result", journal)
    }
    observe(r, "reader") { journal in
        Reader(journal: journal, name: "view")
            .safeAreaPadding(EdgeInsets(top: 10, leading: 20, bottom: 30, trailing: 40))
            .measured("result", journal)
    }
}
