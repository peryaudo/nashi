// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: CGRect] = [:] }

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

@MainActor
private func frames<V: View>(_ content: V) -> [String: CGRect] {
    let journal = Journal()
    let host = UIHostingController(rootView: content
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.02)
    return journal.frames
}

@MainActor
func probe_SwiftUI_SystemFont_line_spacing_last_baseline_row(_ r: Recorder) {
    for (style, font) in [("body", Font.body), ("footnote", Font.footnote)] {
        for (name, spacing) in [("zero", CGFloat(0)), ("one", 1), ("ten", 10)] {
            let found = frames(HStack(alignment: .lastTextBaseline, spacing: 0) {
                Text(verbatim: "Hg\nHg\nHg").font(font).lineSpacing(spacing).fixedSize().measured("spaced")
                Text(verbatim: "Hg").font(.largeTitle).fixedSize().measured("single")
            }.measured("row"))
            let key = style + "_" + name
            guard let row = found["row"], let spaced = found["spaced"], let single = found["single"] else {
                r.record(key + "_missing", true)
                continue
            }
            r.record(key, [Double(row.height), Double(spaced.minY - row.minY), Double(spaced.height),
                           Double(single.minY - row.minY), Double(single.height)], as: .geometry)
        }
    }
}
