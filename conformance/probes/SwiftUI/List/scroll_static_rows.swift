// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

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


@MainActor
func probe_SwiftUI_List_scroll_static_rows(_ r: Recorder) {
    let journal = Journal()
    observe(r, journal, List {
        Group {
            Row(journal: journal, name: "0", width: 40, height: 44)
            Row(journal: journal, name: "1", width: 40, height: 44)
            Row(journal: journal, name: "2", width: 40, height: 44)
            Row(journal: journal, name: "3", width: 40, height: 44)
            Row(journal: journal, name: "4", width: 40, height: 44)
            Row(journal: journal, name: "5", width: 40, height: 44)
            Row(journal: journal, name: "6", width: 40, height: 44)
            Row(journal: journal, name: "7", width: 40, height: 44)
        }
        Group {
            Row(journal: journal, name: "8", width: 40, height: 44)
            Row(journal: journal, name: "9", width: 40, height: 44)
            Row(journal: journal, name: "10", width: 40, height: 44)
            Row(journal: journal, name: "11", width: 40, height: 44)
            Row(journal: journal, name: "12", width: 40, height: 44)
            Row(journal: journal, name: "13", width: 40, height: 44)
            Row(journal: journal, name: "14", width: 40, height: 44)
            Row(journal: journal, name: "15", width: 40, height: 44)
        }
        Group {
            Row(journal: journal, name: "16", width: 40, height: 44)
            Row(journal: journal, name: "17", width: 40, height: 44)
            Row(journal: journal, name: "18", width: 40, height: 44)
            Row(journal: journal, name: "19", width: 40, height: 44)
            Row(journal: journal, name: "20", width: 40, height: 44)
            Row(journal: journal, name: "21", width: 40, height: 44)
            Row(journal: journal, name: "22", width: 40, height: 44)
            Row(journal: journal, name: "23", width: 40, height: 44)
        }
        Group {
            Row(journal: journal, name: "24", width: 40, height: 44)
            Row(journal: journal, name: "25", width: 40, height: 44)
            Row(journal: journal, name: "26", width: 40, height: 44)
            Row(journal: journal, name: "27", width: 40, height: 44)
            Row(journal: journal, name: "28", width: 40, height: 44)
            Row(journal: journal, name: "29", width: 40, height: 44)
            Row(journal: journal, name: "30", width: 40, height: 44)
            Row(journal: journal, name: "31", width: 40, height: 44)
        }
    }, steps: [
        { scroll in scroll?.setContentOffset(CGPoint(x: 0, y: 1000), animated: false) },
        { scroll in guard let scroll else { return }; scroll.setContentOffset(CGPoint(x: 0, y: -scroll.adjustedContentInset.top), animated: false) }
    ])
}
