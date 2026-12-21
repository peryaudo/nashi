// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit
import CoreText

private final class Journal: @unchecked Sendable {
    var visibleRows: Set<String> = []
    var writes: [String] = []
    var text = ""
    var change: ((String) -> Void)?
}

private struct Row: View {
    let journal: Journal
    let name: String
    var body: some View {
        Text(verbatim: name).font(.custom("BIZUDGothic-Regular", fixedSize: 17))
            .frame(height: 30)
            .onAppear { _ = journal.visibleRows.insert(name) }
            .onDisappear { _ = journal.visibleRows.remove(name) }
    }
}

private struct Results: View {
    let journal: Journal
    let query: String

    var body: some View {
        let matches = ["Apple", "Apricot", "Banana", "Cherry"].filter {
            query.isEmpty || $0.range(of: query, options: .caseInsensitive, locale: Locale(identifier: "en_US")) != nil
        }
        return List {
            ForEach(matches, id: \.self) { name in Row(journal: journal, name: name) }
        }
    }
}

private struct Owner: View {
    let journal: Journal
    @State var query: String

    var body: some View {
        journal.text = query
        journal.change = { query = $0 }

        let binding = Binding(get: { query }, set: { value in
            journal.writes.append(value)
            query = value
        })
        return NavigationStack {
            Results(journal: journal, query: query)
                .navigationTitle("Root")
                .searchable(text: binding)
        }
    }
}

@MainActor
private func descendants(_ view: UIView) -> [UIView] {
    [view] + view.subviews.flatMap { descendants($0) }
}

@MainActor
private func frame(_ view: UIView, in window: UIWindow) -> [Double] {
    let rect = view.convert(view.bounds, to: window)
    return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

@MainActor
private func observe(_ r: Recorder, initial: String = "", steps: [[String]]) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal, query: initial)
        .environment(\.locale, Locale(identifier: "en_US")))
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.change = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    // The old run documents are unavailable. Body evaluation counts and per-subscriber
    // preference deliveries are possible sources of disagreement during list replacement.
    // Observe the settled membership via row lifetime, without counting callbacks.
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.20)
        window.layoutIfNeeded()
        r.record(phase + "VisibleRows", journal.visibleRows.sorted())
        r.record(phase + "Text", journal.text)
        r.record(phase + "Writes", journal.writes)

        let views = descendants(host.view)
        let bars = views.compactMap { $0 as? UINavigationBar }
        let fields = views.compactMap { $0 as? UISearchTextField }
        let scrolls = views.compactMap { $0 as? UIScrollView }
        r.record(phase + "BarFrames", bars.map { frame($0, in: window) }, as: bars.isEmpty ? .value : .geometry)
        r.record(phase + "FieldFrames", fields.map { frame($0, in: window) }, as: fields.isEmpty ? .value : .geometry)
        r.record(phase + "FieldTexts", fields.map { $0.text })
        r.record(phase + "Placeholders", fields.map { $0.placeholder })
        r.record(phase + "SearchBarCount", views.compactMap { $0 as? UISearchBar }.count)
        r.record(phase + "ScrollFrames", scrolls.map { frame($0, in: window) }, as: scrolls.isEmpty ? .value : .geometry)
        r.record(phase + "ScrollInsets", scrolls.map { scroll -> [Double] in
            let inset = scroll.contentInset
            return [Double(inset.top), Double(inset.left), Double(inset.bottom), Double(inset.right)]
        }, as: scrolls.isEmpty ? .value : .geometry)
    }
    capture("initial")
    for (index, step) in steps.enumerated() {
        for value in step { journal.change?(value) }
        capture("step" + String(index))
    }
}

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
    guard UIFont(name: name, size: 17)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

@MainActor
func probe_SwiftUI_Searchable_amber_grove(_ r: Recorder) {
    withFace(r) {
        observe(r, steps: [["ba"], [""]])
    }
}
