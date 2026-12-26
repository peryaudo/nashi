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

private struct Variant: Identifiable {
    let id: String
    let lines: String
    let spacing: CGFloat?
    let reserved: Int?
}

private struct Subject: View {
    let variant: Variant
    var body: some View {
        if let limit = variant.reserved {
            spaced(Text(verbatim: variant.lines).lineLimit(limit, reservesSpace: true))
        } else {
            spaced(Text(verbatim: variant.lines))
        }
    }
    @ViewBuilder private func spaced<V: View>(_ view: V) -> some View {
        if let spacing = variant.spacing {
            view.lineSpacing(spacing).fixedSize()
        } else {
            view.fixedSize()
        }
    }
}

// Records, for each variant, the text's height and the distances from its top to its first and last baselines.
@MainActor
private func record(_ r: Recorder, _ variants: [Variant], font: Font) {
    let found = frames(ZStack(alignment: .topLeading) {
        ForEach(variants) { variant in
            HStack(alignment: .firstTextBaseline, spacing: 0) {
                Color.clear.frame(width: 1, height: 1).measured(variant.id + "|first")
                Subject(variant: variant).measured(variant.id + "|top")
            }
            HStack(alignment: .lastTextBaseline, spacing: 0) {
                Color.clear.frame(width: 1, height: 1).measured(variant.id + "|last")
                Subject(variant: variant).measured(variant.id + "|bottom")
            }
        }
    }.font(font))
    for variant in variants {
        guard let first = found[variant.id + "|first"], let top = found[variant.id + "|top"],
              let last = found[variant.id + "|last"], let bottom = found[variant.id + "|bottom"] else {
            r.record(variant.id + "_missing", true)
            continue
        }
        r.record(variant.id, [Double(top.height), Double(first.maxY - top.minY), Double(last.maxY - bottom.minY)],
                 as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_SystemFont_line_spacing_large_title_style(_ r: Recorder) {
    let spacings: [(String, CGFloat?)] = [("none", nil), ("zero", 0), ("half", 0.5), ("one", 1),
                                          ("onepointseven", 1.7), ("two", 2), ("five", 5), ("ten", 10)]
    var variants: [Variant] = []
    for (count, lines) in [("lines1", "Hg"), ("lines2", "Hg\nHg"), ("lines3", "Hg\nHg\nHg")] {
        for (name, spacing) in spacings {
            variants.append(Variant(id: count + "_" + name, lines: lines, spacing: spacing, reserved: nil))
        }
    }
    let metrics = UIFont.preferredFont(forTextStyle: .largeTitle)
    r.record("lineHeightAndLeading", [Double(metrics.lineHeight), Double(metrics.leading)], as: .geometry)
    record(r, variants, font: .largeTitle)
}
