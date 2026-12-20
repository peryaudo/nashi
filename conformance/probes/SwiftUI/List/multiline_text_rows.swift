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
    var local: [String: [Double]] = [:]
    var outer: [Reading] = []
    var advance: ((Int) -> Void)?
    var rowWrites: [Int: () -> Void] = [:]
    var events: [String] = []
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            Color.clear.preference(key: Frames.self, value: [Reading(name: name, frame: [
                Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)
            ])])
        }
    }
}

private struct Row: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = 20

    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.red.frame(width: width, height: height)
            .background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { values in
                for value in values { journal.local[value.name] = value.frame }
            }
    }
}

private struct Counted<Content: View>: View {
    let journal: Journal
    let content: Content
    var body: some View {
        journal.counts["owner", default: 0] += 1
        return content
    }
}

@MainActor
private func scrollViews(_ view: UIView, depth: Int = 0) -> [(UIScrollView, Int)] {
    let own: [(UIScrollView, Int)] = (view as? UIScrollView).map { [($0, depth)] } ?? []
    return own + view.subviews.flatMap { scrollViews($0, depth: depth + 1) }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ journal: Journal, _ root: V,
                              steps: [(UIScrollView?) -> Void] = [], fit: CGSize? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, content: root)
        .onPreferenceChange(Frames.self) { journal.outer = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    defer {
        journal.advance = nil
        journal.rowWrites.removeAll()
        window.isHidden = true
        window.rootViewController = nil
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.08)
        window.layoutIfNeeded()
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "PreferenceOrder", journal.outer.map { $0.name })
        let outer = Dictionary(journal.outer.map { ($0.name, $0.frame) }, uniquingKeysWith: { _, new in new })
        r.record(phase + "OuterFrames", outer, as: outer.isEmpty ? .value : .geometry)
        r.record(phase + "LocalFrames", journal.local, as: journal.local.isEmpty ? .value : .geometry)
        r.record(phase + "Events", journal.events)
        let scrolls = scrollViews(host.view)
        r.record(phase + "ScrollDepths", scrolls.map { $0.1 })
        let scrollGeometry: [[Double]] = scrolls.map { entry -> [Double] in
            let scroll = entry.0
            let frame = scroll.convert(scroll.bounds, to: window)
            let inset = scroll.contentInset
            let adjusted = scroll.adjustedContentInset
            let boundsValues: [Double] = [Double(frame.minX), Double(frame.minY),
                                          Double(frame.width), Double(frame.height)]
            let contentValues: [Double] = [Double(scroll.contentSize.width), Double(scroll.contentSize.height),
                                           Double(scroll.contentOffset.x), Double(scroll.contentOffset.y)]
            let insetValues: [Double] = [Double(inset.top), Double(inset.left),
                                         Double(inset.bottom), Double(inset.right)]
            let adjustedValues: [Double] = [Double(adjusted.top), Double(adjusted.left),
                                            Double(adjusted.bottom), Double(adjusted.right)]
            return boundsValues + contentValues + insetValues + adjustedValues
        }
        r.record(phase + "ScrollGeometry", scrollGeometry, as: scrollGeometry.isEmpty ? .value : .geometry)
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture("initial")
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record("fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    for (index, step) in steps.enumerated() {
        step(scrollViews(host.view).first?.0)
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
    guard UIFont(name: name, size: 20)?.fontName == name else {
        r.record("testFontAvailable", false); return
    }
    r.record("testFontAvailable", true)
    observe()
}

private struct TextRow: View {
    let journal: Journal
    let name: String
    let text: String
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Text(verbatim: text).font(.custom("BIZUDGothic-Regular", fixedSize: 20))
            .frame(width: 85)
            .background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { values in
                for value in values { journal.local[value.name] = value.frame }
            }
    }
}

@MainActor
func probe_SwiftUI_List_multiline_text_rows(_ r: Recorder) {
    let journal = Journal()
    withFace(r) {
        observe(r, journal, List {
            TextRow(journal: journal, name: "short", text: "abc")
            TextRow(journal: journal, name: "long", text: "abc def ghi jkl mno pqr stu vwx yz")
            TextRow(journal: journal, name: "explicit", text: "abc\ndef\nghi")
        }.frame(width: 240))
    }
}
