// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit
import CoreText

private struct Reading: Equatable, Sendable {
    let name: String
    let frame: [Double]
}

private struct Frames: PreferenceKey {
    static let defaultValue: [Reading] = []
    static func reduce(value: inout [Reading], nextValue: () -> [Reading]) {
        value.append(contentsOf: nextValue())
    }
}

private final class Journal: @unchecked Sendable {
    var counts: [String: Int] = [:]
    var frames: [String: [Double]] = [:]
    var outer: [Reading] = []
    var writes: [String] = []
    var text = ""
    var change: ((String) -> Void)?
    var appeared = false
    var events: [String] = []
    var preferenceEvents: [String: [[String]]] = [:]
    var active: [String: Bool] = [:]
    var dismiss: (() -> Void)?
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [Reading(name: name,
                frame: [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)])])
        }
    }
}

private struct Row: View {
    let journal: Journal
    let name: String
    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.events.append("row:" + name)
        return Text(verbatim: name).font(.custom("BIZUDGothic-Regular", fixedSize: 17))
            .frame(height: 30)
            .background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { readings in
                journal.preferenceEvents[name, default: []].append(journal.events)
                for reading in readings { journal.frames[reading.name] = reading.frame }
            }
            .onDisappear { journal.frames.removeValue(forKey: name) }
    }
}

private struct Results: View {
    let journal: Journal
    let query: String

    var body: some View {
        journal.counts["content", default: 0] += 1
        journal.events.append("content:" + query)

        let matches = ["Apple", "Apricot", "Banana", "Cherry"].filter {
            query.isEmpty || $0.range(of: query, options: .caseInsensitive, locale: Locale(identifier: "en_US")) != nil
        }
        return List {
            ForEach(matches, id: \.self) { name in Row(journal: journal, name: name) }
        }
        .background { Marker(name: "content") }
        .onPreferenceChange(Frames.self) { readings in
            journal.preferenceEvents["content", default: []].append(journal.events)
            for reading in readings { journal.frames[reading.name] = reading.frame }
        }
    }
}

private struct Owner: View {
    let journal: Journal
    @State var query: String
    let appearQuery: String?

    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.events.append("owner:" + query)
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
                .onAppear {
                    if let appearQuery, !journal.appeared {
                        journal.events.append("appear:" + appearQuery)
                        journal.appeared = true
                        query = appearQuery
                    }
                }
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
private func observe(_ r: Recorder, initial: String = "", appear: String? = nil,
                     steps: [[String]] = [], dismiss: Bool = false) {
    let journal = Journal()
    let host = UIHostingController(rootView: Owner(journal: journal, query: initial, appearQuery: appear)
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { readings in
            journal.preferenceEvents["outer", default: []].append(journal.events)
            journal.outer = readings
        })
    let originals = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originals.count == 1 ? originals.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.change = nil
        journal.dismiss = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.12)
        window.layoutIfNeeded()
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "Text", journal.text)
        r.record(phase + "Writes", journal.writes)
        r.record(phase + "Events", journal.events)
        r.record(phase + "PreferenceEvents", journal.preferenceEvents)

        let outer = Dictionary(journal.outer.map { ($0.name, $0.frame) }, uniquingKeysWith: { _, new in new })
        r.record(phase + "OuterFrames", outer, as: outer.isEmpty ? .value : .geometry)
        r.record(phase + "LocalFrames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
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
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture("initial")
    for (index, step) in steps.enumerated() {
        for value in step { journal.change?(value) }
        capture("step" + String(index))
    }
    if dismiss {
        journal.dismiss?()
        capture("dismissed")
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
func probe_SwiftUI_SystemFont_search_transition_state_on_appear(_ r: Recorder) {
    withFace(r) {
        observe(r, appear: "ap")
    }
}
