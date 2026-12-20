// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import ProbeKit

private struct Reading: Equatable, Sendable {
    let name: String
    let frame: [Double]
    let insets: [Double]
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
    var insets: [String: [Double]] = [:]
    var outer: [Reading] = []
    var text = ""
    var writes: [String] = []
    var refreshes = 0

    var binding: Binding<String> {
        Binding(get: { self.text }, set: { value in
            self.writes.append(value)
            self.text = value
        })
    }

    @MainActor func refresh() { refreshes += 1 }
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let inset = proxy.safeAreaInsets
            Color.clear.preference(key: Frames.self, value: [Reading(name: name,
                frame: [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)],
                insets: [Double(inset.top), Double(inset.leading), Double(inset.bottom), Double(inset.trailing)])])
        }
    }
}

private struct Owner<Content: View>: View {
    let journal: Journal
    let content: @MainActor () -> Content
    var body: some View {
        journal.counts["owner", default: 0] += 1
        return content()
    }
}

private struct Measured<Content: View>: View {
    let journal: Journal
    let name: String
    let content: Content
    var body: some View {
        journal.counts[name, default: 0] += 1
        return content.background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings {
                    journal.frames[reading.name] = reading.frame
                    journal.insets[reading.name] = reading.insets
                }
            }
    }
}

@MainActor
private func rows(_ journal: Journal, height: CGFloat) -> some View {
    Measured(journal: journal, name: "content", content: List {
        Measured(journal: journal, name: "first", content: Color.red.frame(height: height))
        Measured(journal: journal, name: "second", content: Color.red.frame(height: height + 10))
    })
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
private func observe<V: View>(_ r: Recorder, _ journal: Journal, phase: String = "initial", _ root: @escaping @MainActor () -> V) {
    let host = UIHostingController(rootView: Owner(journal: journal, content: root)
        .font(.custom("BIZUDGothic-Regular", fixedSize: 17))
        .environment(\.locale, Locale(identifier: "en_US"))
        .onPreferenceChange(Frames.self) { journal.outer = $0 })
    let originalWindows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
    let original = originalWindows.count == 1 ? originalWindows.first : nil
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: 0.12)
    window.layoutIfNeeded()
    r.record(phase + "Counts", journal.counts)
    r.record(phase + "Writes", journal.writes)
    r.record(phase + "Text", journal.text)
    r.record(phase + "Refreshes", journal.refreshes)
    let outer = Dictionary(journal.outer.map { ($0.name, $0.frame) }, uniquingKeysWith: { _, new in new })
    r.record(phase + "OuterFrames", outer, as: outer.isEmpty ? .value : .geometry)
    r.record(phase + "LocalFrames", journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
    r.record(phase + "Insets", journal.insets, as: journal.insets.isEmpty ? .value : .geometry)
    let views = descendants(host.view)
    let bars = views.compactMap { $0 as? UINavigationBar }
    r.record(phase + "BarCount", bars.count)
    r.record(phase + "BarFrames", bars.map { frame($0, in: window) }, as: bars.isEmpty ? .value : .geometry)
    let controls = views.compactMap { $0 as? UIRefreshControl }
    let scrolls = views.compactMap { $0 as? UIScrollView }
    let attached = scrolls.compactMap { $0.refreshControl }
    r.record(phase + "ControlCount", controls.count)
    r.record(phase + "ControlFrames", controls.map { frame($0, in: window) }, as: controls.isEmpty ? .value : .geometry)
    r.record(phase + "AttachedCount", attached.count)
    r.record(phase + "AttachedFrames", attached.map { frame($0, in: window) }, as: attached.isEmpty ? .value : .geometry)
    let restingFields = views.compactMap { $0 as? UISearchTextField }
    let restingRefreshControls = views.compactMap { $0 as? UIRefreshControl }
    r.record("restingFieldFrames", restingFields.map { view -> [Double] in
        let rect = view.convert(view.bounds, to: window)
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }, as: restingFields.isEmpty ? .value : .geometry)
    r.record("restingRefreshFrames", restingRefreshControls.map { view -> [Double] in
        let rect = view.convert(view.bounds, to: window)
        return [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
    }, as: restingRefreshControls.isEmpty ? .value : .geometry)
}

@MainActor
func probe_SwiftUI_SearchableField_refreshable_uikit_list(_ r: Recorder) {
    let journal = Journal()
    observe(r, journal) { NavigationStack { rows(journal, height: 30).navigationTitle("Root").refreshable { await journal.refresh() } } }
}
