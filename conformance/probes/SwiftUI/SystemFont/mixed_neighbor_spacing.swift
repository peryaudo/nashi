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
            if name.hasPrefix("color") {
                r.record(phase + "Size" + name, [frame[4], frame[5]], as: .geometry)
                continue
            }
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
func probe_SwiftUI_SystemFont_mixed_neighbor_spacing(_ r: Recorder) {
    let journal = Journal()
    observe(r, VStack(spacing: 0) {
        HStack {
            VStack { Text(verbatim: "Sample").font(.title).measured("titleA"); Text(verbatim: "Sample").font(.body).measured("bodyA") }
            VStack { Text(verbatim: "Sample").font(.body).measured("bodyB"); Text(verbatim: "Sample").font(.title).measured("titleB") }
        }
        HStack {
            VStack { Text(verbatim: "Sample").measured("textA"); Color.clear.frame(width: 30, height: 20).measured("colorA") }
            VStack { Color.clear.frame(width: 30, height: 20).measured("colorB"); Text(verbatim: "Sample").measured("textB") }
        }
        HStack {
            VStack { Text(verbatim: "Sample").font(.title).measured("titleSmall"); Color.clear.frame(width: 18, height: 8).measured("colorSmallAfterTitle") }
            VStack { Color.clear.frame(width: 18, height: 8).measured("colorSmallBeforeTitle"); Text(verbatim: "Sample").font(.title).measured("titleAfterSmall") }
        }
        HStack {
            VStack { Text(verbatim: "Sample").font(.caption).measured("captionLarge"); Color.clear.frame(width: 40, height: 44).measured("colorLargeAfterCaption") }
            VStack { Color.clear.frame(width: 40, height: 44).measured("colorLargeBeforeCaption"); Text(verbatim: "Sample").font(.caption).measured("captionAfterLarge") }
        }
        HStack {
            VStack { Text(verbatim: "Sample").font(.title).measured("titleLarge"); Color.clear.frame(width: 40, height: 44).measured("colorLargeAfterTitle") }
            VStack { Color.clear.frame(width: 40, height: 44).measured("colorLargeBeforeTitle"); Text(verbatim: "Sample").font(.title).measured("titleAfterLarge") }
        }
    }, journal: journal)
    for (a, b) in [("titleA", "bodyA"), ("bodyB", "titleB"), ("textA", "colorA"), ("colorB", "textB"),
                  ("titleSmall", "colorSmallAfterTitle"), ("colorSmallBeforeTitle", "titleAfterSmall"),
                  ("captionLarge", "colorLargeAfterCaption"), ("colorLargeBeforeCaption", "captionAfterLarge"),
                  ("titleLarge", "colorLargeAfterTitle"), ("colorLargeBeforeTitle", "titleAfterLarge")] {
        if let first = journal.frames[a], let second = journal.frames[b] {
            r.record(a + "Spacing", second[1] - first[1] - first[3], as: .geometry)
        }
    }
}
