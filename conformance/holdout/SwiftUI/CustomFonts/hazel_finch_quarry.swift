// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private func withFaces(_ r: Recorder, _ names: [String], _ body: () -> Void) {
    let manager = FileManager.default
    var added: [URL] = []
    defer {
        #if canImport(Darwin)
        for url in added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    for name in names {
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

// Frames are relative to the view named "stack", so the screen's insets do not matter.
@MainActor
private func frames<V: View>(_ root: V) -> [String: [Double]] {
    let journal = Journal()
    let host = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.frames = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    guard let origin = journal.frames["stack"] else { return journal.frames }
    return journal.frames.mapValues { [$0[0] - origin[0], $0[1] - origin[1], $0[2], $0[3]] }
}

@MainActor
private func layout<V: View>(_ r: Recorder, _ key: String, _ root: V) {
    let found = frames(root)
    r.record(key + "Names", found.keys.sorted())
    for name in found.keys.sorted() {
        r.record(key + "_" + name, found[name], as: .geometry)
    }
}

@MainActor
private func metrics(_ r: Recorder, _ key: String, _ name: String, _ size: CGFloat) {
    guard let font = UIFont(name: name, size: size) else { return }
    r.record(key, [Double(font.ascender), Double(font.descender), Double(font.lineHeight)], as: .geometry)
}

@MainActor
func probe_SwiftUI_CustomFonts_hazel_finch_quarry(_ r: Recorder) {
    withFaces(r, ["LiberationSans", "LiberationSans-Bold", "BIZUDGothic-Regular"]) {
        layout(r, "leadingFirstTextBaseline", ZStack(alignment: .leadingFirstTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
        layout(r, "centerFirstTextBaseline", ZStack(alignment: .centerFirstTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
        layout(r, "trailingFirstTextBaseline", ZStack(alignment: .trailingFirstTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
        layout(r, "leadingLastTextBaseline", ZStack(alignment: .leadingLastTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
        layout(r, "centerLastTextBaseline", ZStack(alignment: .centerLastTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
        layout(r, "trailingLastTextBaseline", ZStack(alignment: .trailingLastTextBaseline) {
            Text(verbatim: "mnop").font(.custom("BIZUDGothic-Regular", fixedSize: 22)).measured("a")
            Text(verbatim: "R\nS").font(.custom("LiberationSans", fixedSize: 29)).measured("b")
            Color.blue.frame(width: 44, height: 17).measured("color")
        }.measured("stack"))
    }
}
