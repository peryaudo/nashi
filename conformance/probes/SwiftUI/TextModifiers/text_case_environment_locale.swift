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
func probe_SwiftUI_TextModifiers_text_case_environment_locale(_ r: Recorder) {
    withFaces(r) {
    let turkish = Text(verbatim: "IIIIIIII").textCase(.lowercase)
        .environment(\.locale, Locale(identifier: "tr_TR"))
    layout(r, "latin", VStack(alignment: .leading, spacing: 0) {
        turkish.measured("turkish")
        Text(verbatim: "IIIIIIII").textCase(.lowercase).measured("english")
        Text(verbatim: "\u{131}\u{131}\u{131}\u{131}\u{131}\u{131}\u{131}\u{131}").measured("dotless")
        Text(verbatim: "iiiiiiii").measured("dotted")
    }.font(sans(40)))
    layout(r, "greek", VStack(alignment: .leading, spacing: 0) {
        Text(verbatim: "\u{39f}\u{394}\u{39f}\u{3a3}").textCase(.lowercase).measured("converted")
        Text(verbatim: "\u{3bf}\u{3b4}\u{3bf}\u{3c2}").measured("final")
        Text(verbatim: "\u{3bf}\u{3b4}\u{3bf}\u{3c3}").measured("medial")
    }.font(sans(40)))
    }
}
