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
func probe_SwiftUI_SystemFont_style_heights(_ r: Recorder) {
    let journal = Journal()
    observe(r, VStack(spacing: 0) {
            Text(verbatim: "Sample").font(.largeTitle).measured("0")
            Text(verbatim: "Sample").font(.title).measured("1")
            Text(verbatim: "Sample").font(.title2).measured("2")
            Text(verbatim: "Sample").font(.title3).measured("3")
            Text(verbatim: "Sample").font(.headline).measured("4")
            Text(verbatim: "Sample").font(.body).measured("5")
            Text(verbatim: "Sample").font(.callout).measured("6")
            Text(verbatim: "Sample").font(.subheadline).measured("7")
            Text(verbatim: "Sample").font(.footnote).measured("8")
            Text(verbatim: "Sample").font(.caption).measured("9")
            Text(verbatim: "Sample").font(.caption2).measured("10")
        }, journal: journal)
    let styles: [UIFont.TextStyle] = [.largeTitle, .title1, .title2, .title3, .headline, .body, .callout, .subheadline, .footnote, .caption1, .caption2]
    for (index, style) in styles.enumerated() {
        if let frame = journal.frames[String(index)] {
            let font = UIFont.preferredFont(forTextStyle: style)
            r.record("heightMatches" + String(index), abs(frame[5] - Double(font.lineHeight)) <= 1)
        }
    }
}
