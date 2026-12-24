// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: CGRect] = [:]

    func note(_ name: String, _ rect: CGRect) -> Color {
        frames[name] = rect
        return Color.clear
    }
}

private extension View {
    func mark(_ name: String, _ journal: Journal) -> some View {
        background { GeometryReader { geometry in journal.note(name, geometry.frame(in: .global)) } }
    }
}

// A color, a text and a color, with default spacing between them.
private struct Group3: View {
    let journal: Journal
    let name: String
    let font: String
    let size: CGFloat
    let lazy: Bool

    @ViewBuilder private var parts: some View {
        Color.red.frame(width: 60, height: 10).mark(name + "Above", journal)
        Text("Hxg").font(.custom(font, fixedSize: size)).mark(name + "Text", journal)
        Color.blue.frame(width: 60, height: 10).mark(name + "Below", journal)
    }

    var body: some View {
        if lazy {
            LazyVStack { parts }
        } else {
            VStack { parts }
        }
    }
}

@MainActor
func probe_SwiftUI_Text_default_spacing_beside_named_font(_ r: Recorder) {
    let cases: [(String, String, CGFloat)] = [
        ("gothic12", "BIZUDGothic-Regular", 12), ("gothic20", "BIZUDGothic-Regular", 20),
        ("gothic40", "BIZUDGothic-Regular", 40), ("liberation12", "LiberationSans", 12),
        ("liberation20", "LiberationSans", 20), ("liberation40", "LiberationSans", 40)
    ]
    for lazy in [false, true] {
        let journal = Journal()
        let host = UIHostingController(rootView: VStack(spacing: 10) {
            ForEach(cases, id: \.0) { entry in
                Group3(journal: journal, name: entry.0, font: entry.1, size: entry.2, lazy: lazy)
            }
        }.environment(\.locale, Locale(identifier: "en_US_POSIX")))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = host
        window.makeKeyAndVisible()
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.08)
        window.layoutIfNeeded()
        var gaps: [String: [Double]] = [:]
        var heights: [String: Double] = [:]
        for (name, _, _) in cases {
            guard let above = journal.frames[name + "Above"], let text = journal.frames[name + "Text"],
                  let below = journal.frames[name + "Below"] else { continue }
            gaps[name] = [Double(text.minY - above.maxY), Double(below.minY - text.maxY)]
            heights[name] = Double(text.height)
        }
        let key = lazy ? "lazy" : "eager"
        r.record(key + "Gaps", gaps, as: gaps.isEmpty ? .value : .geometry)
        r.record(key + "TextHeights", heights, as: heights.isEmpty ? .value : .geometry)
        window.isHidden = true
        window.rootViewController = nil
    }
}
