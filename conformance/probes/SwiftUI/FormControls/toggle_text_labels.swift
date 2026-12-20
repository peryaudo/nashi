// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import SwiftUI
import ProbeKit
import CoreText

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
    var advance: ((Int) -> Void)?
    var writes: [String] = []
    var model: String = ""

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
private func observe<V: View>(_ r: Recorder, _ root: V, journal: Journal = Journal(),
                              steps: Int = 0, fit: Bool = false, snapshot: Bool = false) {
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
    for step in 0...steps {
        if step > 0 { journal.advance?(step) }
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.05)
        let phase = "phase" + String(step)
        if snapshot {
            r.snapshotCurrent(phase + "Tree", host.view)
        } else {
            r.record(phase + "Counts", journal.counts)
            if journal.frames.isEmpty { r.record(phase + "Frames", journal.frames) }
            else { r.record(phase + "Frames", journal.frames, as: .geometry) }
        }
    }
    if fit {
        let size = host.sizeThatFits(in: CGSize(width: CGFloat.infinity, height: CGFloat.infinity))
        r.record("ideal", [Double(size.width), Double(size.height)], as: .geometry)
    }
}


@MainActor
private func withFace(_ r: Recorder, _ observe: () -> Void) {
    let name = "BIZUDGothic-Regular"
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: name, withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/" + name + ".ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let registered = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if registered { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}


@MainActor
func probe_SwiftUI_FormControls_toggle_text_labels(_ r: Recorder) {
    withFace(r) {
        observe(r, VStack {
            Toggle(isOn: .constant(false)) { Text(verbatim: "Short").measured("short") }.measured("shortControl")
            Toggle(isOn: .constant(true)) { Text(verbatim: "A longer label that may wrap into several lines").measured("long") }.measured("longControl")
            Toggle(isOn: .constant(false)) {
                Text(verbatim: "Title").measured("title")
                Text(verbatim: "Subtitle").measured("subtitle")
            }.measured("twoTextControl")
        }.font(.custom("BIZUDGothic-Regular", fixedSize: 20)).frame(width: 185))
    }
}
