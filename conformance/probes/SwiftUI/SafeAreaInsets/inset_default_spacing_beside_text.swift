// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

private final class Journal: @unchecked Sendable {
    var frames: [String: [Double]] = [:]
    var focus: (@MainActor () -> Void)?
}

// Records the global frame and then the safe area insets (top, leading, bottom, trailing).
private struct Reader: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let insets = proxy.safeAreaInsets
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height),
                Double(insets.top), Double(insets.leading), Double(insets.bottom), Double(insets.trailing)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Reader(journal: journal, name: name) }
    }
}

private let red = Color(.sRGB, red: 1, green: 0, blue: 0)
private let green = Color(.sRGB, red: 0, green: 1, blue: 0)
private let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

@MainActor
private func observe<V: View>(_ r: Recorder, _ key: String, points: [CGPoint] = [],
                              _ make: (Journal) -> V) {
    let journal = Journal()
    let window = UIWindow(frame: UIScreen.main.bounds)
    let host = UIHostingController(rootView: make(journal).environment(\.locale, Locale(identifier: "en_US")))
    window.rootViewController = host
    window.makeKeyAndVisible()
    defer {
        window.isHidden = true
        window.rootViewController = nil
    }
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.05)
    window.layoutIfNeeded()
    r.record(key + ".frames", journal.frames, as: .geometry)
    if !points.isEmpty {
        r.samples(key + ".pixels", host.view, size: host.view.bounds.size, points: points)
    }
}

// Registers the Liberation Sans test face for the time of `observe`, and records whether it can be had by name.
@MainActor
private func withTestFace(_ r: Recorder, _ observe: () -> Void) {
    let file = "LiberationSans-Regular"
    let manager = FileManager.default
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
    let added = CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
    defer { if added { _ = CTFontManagerUnregisterFontsForURL(url as CFURL, .process, nil) } }
    guard UIFont(name: "LiberationSans", size: 20)?.fontName == "LiberationSans" else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

@MainActor
func probe_SwiftUI_SafeAreaInsets_inset_default_spacing_beside_text(_ r: Recorder) {
    let font = Font.custom("BIZUDGothic-Regular", fixedSize: 17)
    for (key, edge) in [("bottom", VerticalEdge.bottom), ("top", VerticalEdge.top)] {
        observe(r, key + ".textContent") { journal in
            red.measured("view", journal)
                .safeAreaInset(edge: edge) { Text("Bar").font(font).measured("bar", journal) }
        }
        observe(r, key + ".textView") { journal in
            Text("Body").font(font).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: edge == .top ? .top : .bottom)
                .measured("view", journal)
                .safeAreaInset(edge: edge) { blue.frame(height: 40).measured("bar", journal) }
        }
    }
    observe(r, "leading.textContent") { journal in
        red.measured("view", journal)
            .safeAreaInset(edge: .leading) { Text("Bar").font(font).measured("bar", journal) }
    }
    observe(r, "stack.colorFirst") { journal in
        VStack {
            red.measured("view", journal)
            Text("Bar").font(font).measured("bar", journal)
        }
    }
    observe(r, "stack.textFirst") { journal in
        VStack {
            Text("Bar").font(font).measured("bar", journal)
            red.measured("view", journal)
        }
    }
    for size in [12.0, 34.0] {
        let sized = Font.custom("BIZUDGothic-Regular", fixedSize: size)
        for (key, edge) in [("bottom", VerticalEdge.bottom), ("top", VerticalEdge.top)] {
            observe(r, key + ".textContent" + String(Int(size))) { journal in
                red.measured("view", journal)
                    .safeAreaInset(edge: edge) { Text("Bar").font(sized).measured("bar", journal) }
            }
        }
    }
    // The default distances above and below a text over many sizes. Each column stands alone at the top of one host.
    func columns(_ key: String, _ name: String) {
        observe(r, "sizes." + key) { journal in
            ZStack(alignment: .top) {
                ForEach(8..<49, id: \.self) { size in
                    VStack {
                        red.frame(height: 10).measured("above" + String(size), journal)
                        Text("Bar").font(.custom(name, fixedSize: CGFloat(size))).measured("text" + String(size), journal)
                        red.frame(height: 10).measured("below" + String(size), journal)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        }
    }
    columns("gothic", "BIZUDGothic-Regular")
    withTestFace(r) { columns("sans", "LiberationSans") }
}
