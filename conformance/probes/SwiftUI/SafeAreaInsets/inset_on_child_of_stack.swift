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
func probe_SwiftUI_SafeAreaInsets_inset_on_child_of_stack(_ r: Recorder) {
    observe(r, "vstackMiddle") { journal in
        VStack(spacing: 0) {
            red.measured("first", journal)
            green.measured("view", journal)
                .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
                .measured("result", journal)
            red.measured("last", journal)
        }
    }
    observe(r, "vstackBottom") { journal in
        VStack(spacing: 0) {
            red.measured("first", journal)
            green.measured("view", journal)
                .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
                .measured("result", journal)
        }
    }
    observe(r, "hstackMiddle") { journal in
        HStack(spacing: 0) {
            red.measured("first", journal)
            green.measured("view", journal)
                .safeAreaInset(edge: .trailing, spacing: 0) { blue.frame(width: 40).measured("bar", journal) }
                .measured("result", journal)
            red.measured("last", journal)
        }
    }
    for (key, spacing) in [("twoContents.bottom", CGFloat(0)), ("twoContents.bottomSpaced", CGFloat(5))] {
        observe(r, key) { journal in
            red.measured("view", journal)
                .safeAreaInset(edge: .bottom, spacing: spacing) {
                    blue.frame(height: 1).measured("barFirst", journal)
                    green.frame(height: 40).measured("barSecond", journal)
                }
                .measured("result", journal)
        }
    }
    observe(r, "twoContents.leading") { journal in
        red.measured("view", journal)
            .safeAreaInset(edge: .leading, spacing: 0) {
                blue.frame(width: 1, height: 100).measured("barFirst", journal)
                green.frame(width: 40, height: 60).measured("barSecond", journal)
            }
            .measured("result", journal)
    }
    observe(r, "group.inset") { journal in
        Group {
            red.measured("first", journal)
            green.measured("second", journal)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { blue.frame(height: 50).measured("bar", journal) }
    }
    observe(r, "group.padding") { journal in
        Group {
            red.measured("first", journal)
            green.measured("second", journal)
        }
        .safeAreaPadding(.bottom, 40)
    }
}
