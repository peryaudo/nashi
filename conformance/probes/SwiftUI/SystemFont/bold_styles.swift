// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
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
    var counts: [String: Int] = [:]
    var advance: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(proxy.size.width), Double(proxy.size.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

private struct Counted<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content
    }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ root: V, label: String = "initial",
                              journal: Journal = Journal(), advance: Bool = false,
                              resize: CGSize? = nil, fit: CGSize? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root", content: root.environment(\.locale, Locale(identifier: "en_US")))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "MeasuredNames", journal.frames.keys.sorted())
        for name in journal.frames.keys.sorted() {
            guard let frame = journal.frames[name], frame.count == 6 else { continue }
            r.record(phase + "Size" + name, text: TextMeasurement(lines: [.init(location: 0, length: 6, width: frame[4], height: frame[5])], width: frame[4], height: frame[5]))
        }
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture(label)
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record(label + "Fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    if advance {
        journal.advance?()
        capture(label + "Changed")
        journal.advance?()
        capture(label + "Again")
    }
    if let resize {
        window.frame.size = resize
        capture(label + "Resized")
    }
}

@MainActor
func probe_SwiftUI_SystemFont_bold_styles(_ r: Recorder) {
    let journal = Journal()
    observe(r, VStack(spacing: 0) {
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.largeTitle).bold().measured("0b")
            Text(verbatim: "Sample").font(.largeTitle).fontWeight(.semibold).measured("0s")
            Text(verbatim: "Sample").font(.largeTitle).fontWeight(.bold).measured("0w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.title).bold().measured("1b")
            Text(verbatim: "Sample").font(.title).fontWeight(.semibold).measured("1s")
            Text(verbatim: "Sample").font(.title).fontWeight(.bold).measured("1w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.title2).bold().measured("2b")
            Text(verbatim: "Sample").font(.title2).fontWeight(.semibold).measured("2s")
            Text(verbatim: "Sample").font(.title2).fontWeight(.bold).measured("2w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.title3).bold().measured("3b")
            Text(verbatim: "Sample").font(.title3).fontWeight(.semibold).measured("3s")
            Text(verbatim: "Sample").font(.title3).fontWeight(.bold).measured("3w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.headline).bold().measured("4b")
            Text(verbatim: "Sample").font(.headline).fontWeight(.semibold).measured("4s")
            Text(verbatim: "Sample").font(.headline).fontWeight(.bold).measured("4w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.body).bold().measured("5b")
            Text(verbatim: "Sample").font(.body).fontWeight(.semibold).measured("5s")
            Text(verbatim: "Sample").font(.body).fontWeight(.bold).measured("5w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.callout).bold().measured("6b")
            Text(verbatim: "Sample").font(.callout).fontWeight(.semibold).measured("6s")
            Text(verbatim: "Sample").font(.callout).fontWeight(.bold).measured("6w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.subheadline).bold().measured("7b")
            Text(verbatim: "Sample").font(.subheadline).fontWeight(.semibold).measured("7s")
            Text(verbatim: "Sample").font(.subheadline).fontWeight(.bold).measured("7w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.footnote).bold().measured("8b")
            Text(verbatim: "Sample").font(.footnote).fontWeight(.semibold).measured("8s")
            Text(verbatim: "Sample").font(.footnote).fontWeight(.bold).measured("8w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.caption).bold().measured("9b")
            Text(verbatim: "Sample").font(.caption).fontWeight(.semibold).measured("9s")
            Text(verbatim: "Sample").font(.caption).fontWeight(.bold).measured("9w")
        }
        HStack(spacing: 0) {
            Text(verbatim: "Sample").font(.caption2).bold().measured("10b")
            Text(verbatim: "Sample").font(.caption2).fontWeight(.semibold).measured("10s")
            Text(verbatim: "Sample").font(.caption2).fontWeight(.bold).measured("10w")
        }
    }, journal: journal)
    let styles: [Font] = [.largeTitle, .title, .title2, .title3, .headline, .body,
                          .callout, .subheadline, .footnote, .caption, .caption2]
    for (index, style) in styles.enumerated() {
        let key = String(index)
        let text = Text(verbatim: "Sample").font(style)
        r.record(key + "FontSemibold", style.bold() == style.weight(.semibold))
        r.record(key + "FontBold", style.bold() == style.weight(.bold))
        r.record(key + "TextSemibold", text.bold() == text.fontWeight(.semibold))
        r.record(key + "TextBold", text.bold() == text.fontWeight(.bold))
    }
}
