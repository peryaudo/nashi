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
    var changeTitle: (() -> Void)?
    var changeItem: (() -> Void)?
}

private func frameValues(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            Color.clear.preference(key: Frames.self, value: [
                Reading(name: name, frame: frameValues(proxy.frame(in: .global)))
            ])
        }
    }
}

private struct Content: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var body: some View {
        journal.counts[name, default: 0] += 1
        return Color.red.frame(width: width, height: height)
            .background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings { journal.local[reading.name] = reading.frame }
            }
    }
}

private struct Owner<Root: View>: View {
    let journal: Journal
    let initialTitle: String
    let nextTitle: String
    let root: (String) -> Root
    @State var changed = false

    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.changeTitle = { changed.toggle() }
        return root(changed ? nextTitle : initialTitle)
    }
}

private struct Item: View {
    let journal: Journal
    var width: CGFloat = 40
    var height: CGFloat = 30
    @State private var enlarged = false

    var body: some View {
        journal.counts["item", default: 0] += 1
        journal.changeItem = { enlarged.toggle() }
        return Color(UIColor.blue).frame(width: width + (enlarged ? 10 : 0), height: height)
            .background { Marker(name: "item") }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings { journal.local[reading.name] = reading.frame }
            }
    }
}

@MainActor
private func controllers(_ controller: UIViewController) -> [UINavigationController] {
    let own = (controller as? UINavigationController).map { [$0] } ?? []
    return own + controller.children.flatMap { controllers($0) }
}

@MainActor
private func bars(_ view: UIView) -> [UINavigationBar] {
    let own = (view as? UINavigationBar).map { [$0] } ?? []
    return own + view.subviews.flatMap { bars($0) }
}

@MainActor
private func labels(_ view: UIView) -> [UILabel] {
    let own = (view as? UILabel).map { [$0] } ?? []
    return own + view.subviews.flatMap { labels($0) }
}

@MainActor
private func observe<V: View>(_ r: Recorder, _ journal: Journal, _ root: V,
                              steps: [() -> Void] = []) {
    let host = UIHostingController(rootView: root.onPreferenceChange(Frames.self) {
        journal.outer = $0
    })
    let original = UIApplication.shared.windows.first(where: { $0.isKeyWindow })
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.changeTitle = nil
        journal.changeItem = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String, settle: TimeInterval = 0.12) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: settle)
        window.layoutIfNeeded()
        let contentView: UIView = controllers(host).first?.topViewController?.view ?? host.view
        r.snapshotCurrent(phase + "ContentTree", contentView)
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "LocalFrames", journal.local, as: journal.local.isEmpty ? .value : .geometry)
        let outer = Dictionary(journal.outer.map { ($0.name, $0.frame) },
                               uniquingKeysWith: { _, new in new })
        r.record(phase + "OuterFrames", outer, as: outer.isEmpty ? .value : .geometry)
        let navigation = controllers(host)
        r.record(phase + "ControllerCounts", navigation.map { $0.viewControllers.count })
        r.record(phase + "Titles", navigation.map { $0.topViewController?.navigationItem.title ?? "" })
        let found = bars(host.view)
        r.record(phase + "BarFrames", found.map { frameValues($0.convert($0.bounds, to: window)) },
                 as: found.isEmpty ? .value : .geometry)
        r.record(phase + "BarLabelText", found.flatMap { labels($0) }.map { $0.text ?? "" })
    }
    capture("initial")
    capture("settled", settle: 0.30)
    for (index, step) in steps.enumerated() {
        step()
        capture("step" + String(index))
    }
}

@MainActor
func probe_SwiftUI_NavigationView_fixed_flag_default(_ r: Recorder) {
    let journal = Journal()
    let owner = Owner(journal: journal, initialTitle: "A", nextTitle: "B") { title in
        NavigationView {
                Optional.some(CGSize(width: 300, height: 200)).map { size in
                    HStack {
                        Spacer()
                        Content(journal: journal, name: "root", width: size.width, height: size.height)
                        Spacer()
                    }
                }.navigationTitle(title)
                    .toolbar { ToolbarItem { Button(action: {}) { Item(journal: journal) } } }
            }
    }
    observe(r, journal, owner)
}
