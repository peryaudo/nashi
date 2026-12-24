// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func withFaces(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var added: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in ["BIZUDGothic-Regular", "LiberationSans"] {
        let file = name == "LiberationSans" ? "LiberationSans-Regular" : name
        var url = Bundle.main.url(forResource: file, withExtension: "ttf")
        if url == nil {
            var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
            for _ in 0..<32 {
                let candidate = directory.appendingPathComponent("conformance/fonts/" + file + ".ttf")
                if manager.fileExists(atPath: candidate.path) { url = candidate; break }
                let parent = directory.deletingLastPathComponent()
                if parent == directory { break }
                directory = parent
            }
        }
        guard let url else { r.record("testFontAvailable", false); return }
        if CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil) { added.append(url) }
        guard UIFont(name: name, size: 20)?.fontName == name else {
            r.record("testFontAvailable", false); return
        }
    }
    r.record("testFontAvailable", true)
    body()
}

private func gothic(_ size: CGFloat) -> Font { .custom("BIZUDGothic-Regular", fixedSize: size) }
private func sans(_ size: CGFloat) -> Font { .custom("LiberationSans", fixedSize: size) }

private struct Frames: PreferenceKey {
    static let defaultValue: [String: [Double]] = [:]
    static func reduce(value: inout [String: [Double]], nextValue: () -> [String: [Double]]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: [Double]] = [:] }

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [name: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ]])
        }
    }
}

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) { Marker(name: name) }
    }
}

// Records each measured frame relative to the whole content, which is named "stack".
@MainActor
private func layout<V: View>(_ r: Recorder, _ key: String, _ content: V) {
    let journal = Journal()
    let host = UIHostingController(rootView: content.measured("stack")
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
    let names = journal.frames.keys.sorted()
    r.record(key + "_names", names)
    guard let origin = journal.frames["stack"] else { return }
    for name in names {
        let frame = journal.frames[name]!
        if name == "stack" {
            r.record(key + "_stack", [frame[2], frame[3]], as: .geometry)
        } else {
            r.record(key + "_" + name, [frame[0] - origin[0], frame[1] - origin[1], frame[2], frame[3]], as: .geometry)
        }
    }
}

@MainActor
func probe_SwiftUI_TextModifiers_kerning_widths(_ r: Recorder) {
    withFaces(r) {
    for (key, kerning) in [("minus", CGFloat(-3)), ("zero", 0), ("three", 3), ("ten", 10)] {
        layout(r, key, VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "abcde").measured("five")
            Text(verbatim: "a").measured("single")
            Text(verbatim: "").measured("empty")
        }.kerning(kerning).font(gothic(20)))
    }
    // A proportional font with pair kerning, without and with a kerning of each sign.
    for (key, kerning) in [("pairs_none", CGFloat?.none), ("pairs_minus", -2), ("pairs_plus", 5)] {
        let pairs = VStack(alignment: .leading, spacing: 0) {
            Text(verbatim: "AVAVAVAV").measured("alternating")
            Text(verbatim: "AV").measured("one_pair")
            Text(verbatim: "To WAVE").measured("words")
        }
        if let kerning {
            layout(r, key, pairs.kerning(kerning).font(sans(40)))
        } else {
            layout(r, key, pairs.font(sans(40)))
        }
    }
    }
}
