// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private struct Frames: PreferenceKey {
    static let defaultValue: [String: CGRect] = [:]
    static func reduce(value: inout [String: CGRect], nextValue: () -> [String: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { _, new in new })
    }
}

@MainActor
private final class Journal { var frames: [String: CGRect] = [:] }

private extension View {
    func measured(_ name: String) -> some View {
        background(alignment: .center) {
            GeometryReader { proxy in
                Color.clear.preference(key: Frames.self, value: [name: proxy.frame(in: .global)])
            }
        }
    }
}

@MainActor
private func frames<V: View>(_ content: V) -> [String: CGRect] {
    let journal = Journal()
    let host = UIHostingController(rootView: content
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
    return journal.frames
}

@MainActor
private func withFace(_ r: Recorder, _ body: () -> Void) {
    let manager = FileManager.default
    var url = Bundle.main.url(forResource: "BIZUDGothic-Regular", withExtension: "ttf")
    if url == nil {
        var directory = URL(fileURLWithPath: manager.currentDirectoryPath, isDirectory: true)
        for _ in 0..<32 {
            let candidate = directory.appendingPathComponent("conformance/fonts/BIZUDGothic-Regular.ttf")
            if manager.fileExists(atPath: candidate.path) { url = candidate; break }
            let parent = directory.deletingLastPathComponent()
            if parent == directory { break }
            directory = parent
        }
    }
    guard let url else { r.record("testFontAvailable", false); return }
    let added = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer {
        #if canImport(Darwin)
        if added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) }
        #endif
    }
    guard UIFont(name: "BIZUDGothic-Regular", size: 20)?.fontName == "BIZUDGothic-Regular" else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    body()
}

// Records the width of the shortened line at each offered width, and of each candidate remainder at its own size.
@MainActor
private func record(_ r: Recorder, _ key: String, _ string: String, _ mode: Text.TruncationMode,
                    offers: [CGFloat], candidates: [(String, String)]) {
    let found = frames(ZStack(alignment: .topLeading) {
        ForEach(offers, id: \.self) { offer in
            Text(verbatim: string).lineLimit(1).truncationMode(mode).measured("cut\(Int(offer))")
                .frame(width: offer, alignment: .leading)
        }
        ForEach(candidates, id: \.0) { name, remainder in
            Text(verbatim: remainder).fixedSize().measured(name)
        }
    }.font(.custom("BIZUDGothic-Regular", fixedSize: 20)))
    for name in offers.map({ "cut\(Int($0))" }) + candidates.map({ $0.0 }) {
        r.record(key + "_" + name, found[name].map { Double($0.width) } ?? -1, as: .geometry)
    }
}

@MainActor
func probe_SwiftUI_TextModifiers_truncation_no_break_space_at_cut(_ r: Recorder) {
    let e = "\u{2026}"
    withFace(r) {
    let n = "\u{00A0}"
    record(r, "tail", "abc" + n + "defghijklmn", .tail, offers: [61], candidates: [
        ("dropped", "abc" + e), ("kept", "abc" + n + e)])
    record(r, "head", "abcdefghijk" + n + "nop", .head, offers: [61], candidates: [
        ("dropped", e + "nop"), ("kept", e + n + "nop")])
    record(r, "middle", "abc" + n + "defghijklmnop" + n + "qrs", .middle, offers: [101], candidates: [
        ("dropped", "abc" + e + "qrs"), ("kept", "abc" + n + e + n + "qrs")])
    }
}
