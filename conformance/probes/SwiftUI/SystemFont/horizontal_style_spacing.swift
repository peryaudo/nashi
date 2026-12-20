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
            r.record(phase + "Size" + name, text: TextMeasurement(lines: [.init(location: 0, length: 1, width: frame[4], height: frame[5])], width: frame[4], height: frame[5]))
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
func probe_SwiftUI_SystemFont_horizontal_style_spacing(_ r: Recorder) {
    let journal = Journal()
    observe(r, VStack(spacing: 0) {
        VStack(spacing: 0) {
            HStack { Text(verbatim: "A").font(.largeTitle).measured("0a"); Text(verbatim: "B").font(.largeTitle).measured("0b") }
            HStack { Text(verbatim: "A").font(.title).measured("1a"); Text(verbatim: "B").font(.title).measured("1b") }
            HStack { Text(verbatim: "A").font(.title2).measured("2a"); Text(verbatim: "B").font(.title2).measured("2b") }
            HStack { Text(verbatim: "A").font(.title3).measured("3a"); Text(verbatim: "B").font(.title3).measured("3b") }
        }
        VStack(spacing: 0) {
            HStack { Text(verbatim: "A").font(.headline).measured("4a"); Text(verbatim: "B").font(.headline).measured("4b") }
            HStack { Text(verbatim: "A").font(.body).measured("5a"); Text(verbatim: "B").font(.body).measured("5b") }
            HStack { Text(verbatim: "A").font(.callout).measured("6a"); Text(verbatim: "B").font(.callout).measured("6b") }
            HStack { Text(verbatim: "A").font(.subheadline).measured("7a"); Text(verbatim: "B").font(.subheadline).measured("7b") }
        }
        VStack(spacing: 0) {
            HStack { Text(verbatim: "A").font(.footnote).measured("8a"); Text(verbatim: "B").font(.footnote).measured("8b") }
            HStack { Text(verbatim: "A").font(.caption).measured("9a"); Text(verbatim: "B").font(.caption).measured("9b") }
            HStack { Text(verbatim: "A").font(.caption2).measured("10a"); Text(verbatim: "B").font(.caption2).measured("10b") }
        }
    }, journal: journal)
    for index in 0..<11 {
        let key = String(index)
        if let a = journal.frames[key + "a"], let b = journal.frames[key + "b"] {
            r.record(key + "Spacing", b[0] - a[0] - a[2], as: .geometry)
        }
    }
}
