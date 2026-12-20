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
    let host = UIHostingController(rootView: Counted(journal: journal, name: "root", content: root)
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
        if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
        else { r.record(phase + "Frames", journal.frames, as: .geometry) }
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

private struct Stateful: View {
    let journal: Journal
    let input: Int
    @State private var number = 0
    var body: some View {
        journal.counts["hiddenBody", default: 0] += 1
        return Color(UIColor.blue).frame(width: CGFloat(21 + number), height: CGFloat(30 + input))
            .measured("inside").onPreferenceChange(Frames.self) { _ in
                if number == 0 { number = 9 }
            }
    }
}

private struct Root: View {
    let journal: Journal
    @State private var step = 0
    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.advance = { step += 1 }
        return VStack {
            Color.red.frame(width: 35, height: 25).measured("before")
            Stateful(journal: journal, input: step).measured("stateful").hidden().measured("hidden")
            Rectangle().frame(width: 50, height: 51).measured("after")
        }.measured("stack")
    }
}

@MainActor
func probe_SwiftUI_Layout_update_hidden_state(_ r: Recorder) {
    let journal = Journal()
    observe(r, Root(journal: journal), journal: journal, advance: true)
}
