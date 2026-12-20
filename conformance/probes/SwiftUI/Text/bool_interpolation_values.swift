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
private func withTables(_ tables: [String: [String: String]], _ observe: (Bundle) -> Void) {
    let manager = FileManager.default
    let root = manager.temporaryDirectory.appendingPathComponent(UUID().uuidString, isDirectory: true)
    let directory = root.appendingPathComponent("Fixture.bundle", isDirectory: true)
    try! manager.createDirectory(at: directory, withIntermediateDirectories: true)
    defer { try! manager.removeItem(at: root) }
    let info = ["CFBundleDevelopmentRegion": "en"]
    try! PropertyListSerialization.data(fromPropertyList: info, format: .xml, options: 0)
        .write(to: directory.appendingPathComponent("Info.plist"))
    for (path, values) in tables.sorted(by: { $0.key < $1.key }) {
        let file = directory.appendingPathComponent(path)
        try! manager.createDirectory(at: file.deletingLastPathComponent(), withIntermediateDirectories: true)
        try! PropertyListSerialization.data(fromPropertyList: values, format: .xml, options: 0).write(to: file)
    }
    observe(Bundle(path: directory.path)!)
}

@MainActor
func probe_SwiftUI_Text_bool_interpolation_values(_ r: Recorder) {
    withFace(r) {
        withTables(["en.lproj/Localizable.strings": [
            "Flag %@": "Localized result: %@",
            "Flag %d": "Localized result: %d",
            "Flag %lld": "Localized result: %lld",
            "Flag %u": "Localized result: %u",
            "Flag %llu": "Localized result: %llu",
            "Flag %hhd": "Localized result: %hhd",
            "Flag %hhu": "Localized result: %hhu",
            "Flag %s": "Localized result: %s"
        ]]) { bundle in
            let enabled: Bool = true
            let disabled: Bool = false
            observe(r, VStack(spacing: 0) {
                Text("Flag \(enabled)", bundle: bundle).measured("translatedTrue")
                Text("Flag \(disabled)", bundle: bundle).measured("translatedFalse")
                Text("Value \(enabled)", bundle: bundle).measured("untranslatedTrue")
                Text("Value \(disabled)", bundle: bundle).measured("untranslatedFalse")
                Text(verbatim: "Localized result: true").measured("translatedWordTrue")
                Text(verbatim: "Localized result: false").measured("translatedWordFalse")
                Text(verbatim: "Localized result: 1").measured("translatedDigitTrue")
                Text(verbatim: "Localized result: 0").measured("translatedDigitFalse")
                Text(verbatim: "Value true").measured("wordTrue")
                Text(verbatim: "Value false").measured("wordFalse")
                Text(verbatim: "Value 1").measured("digitTrue")
                Text(verbatim: "Value 0").measured("digitFalse")
            }.font(.custom("BIZUDGothic-Regular", fixedSize: 20)))
        }
    }
}
