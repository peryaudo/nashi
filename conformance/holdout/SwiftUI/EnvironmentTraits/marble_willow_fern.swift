// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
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
    var readings: [String: String] = [:]
    var advance: (() -> Void)?
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                let rect = proxy.frame(in: .global)
                Color.clear.preference(key: Frames.self, value: [name: [
                    Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
                ]])
            }
        }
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
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal,
                              steps: Int = 0,
                              draw: ((String, UIView, Journal) -> Void)? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root",
        content: root.environment(\.locale, Locale(identifier: "en_US")))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        journal.advance = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    for step in 0...steps {
        if step > 0 { journal.advance?() }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        window.layoutIfNeeded()
        let label = "step" + String(step)
        r.record(label + "Counts", journal.counts)
        r.record(label + "Readings", journal.readings)
        r.record(label + "Frames", journal.frames, as: .geometry)
        r.snapshotCurrent(label + "Tree", host.view)
        draw?(label, host.view, journal)
    }
}

private struct Reader: View {
    let journal: Journal
    let name: String
    @Environment(\.colorScheme) private var scheme
    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.readings[name] = String(describing: scheme)
        return Color.red.frame(width: 48, height: 32).measured(name)
    }
}

private struct Changing: View {
    let journal: Journal
    @State private var dark = true
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { dark.toggle() }
        return VStack(spacing: 8) {
            Reader(journal: journal, name: "dependent")
            Counted(journal: journal, name: "independent",
                    content: Color(UIColor.blue).frame(width: 32, height: 20).measured("independent"))
        }.colorScheme(dark ? .dark : .light)
    }
}

@MainActor
func probe_SwiftUI_EnvironmentTraits_marble_willow_fern(_ r: Recorder) {
    let journal = Journal()
    observe(r, Changing(journal: journal), journal: journal, steps: 2)
}
