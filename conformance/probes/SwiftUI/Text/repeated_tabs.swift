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
func probe_SwiftUI_Text_repeated_tabs(_ r: Recorder) {
    withFace(r) {
        observe(r, VStack(spacing: 0) {
            VStack(spacing: 0) {
                Text(verbatim: "\t\tb").measured("zero16")
                Text(verbatim: "a\t\tb").measured("one16")
                Text(verbatim: "abc\t\tb").measured("three16")
                Text(verbatim: "abcdef\t\tb").measured("six16")
            }.font(.custom("BIZUDGothic-Regular", fixedSize: 16))
            VStack(spacing: 0) {
                Text(verbatim: "\t\tb").measured("zero24")
                Text(verbatim: "a\t\tb").measured("one24")
                Text(verbatim: "abc\t\tb").measured("three24")
                Text(verbatim: "abcdef\t\tb").measured("six24")
            }.font(.custom("BIZUDGothic-Regular", fixedSize: 24))
        })
    }
}
