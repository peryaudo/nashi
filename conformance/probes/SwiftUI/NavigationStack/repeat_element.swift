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
    var local: [String: [Double]] = [:]
    var insets: [String: [Double]] = [:]
    var outer: [Reading] = []
    var events: [String] = []
    var enabled: [String: Bool] = [:]
    var writes: [Int] = []
    var pathCount = 0
    var actions: [() -> Void] = []
    var stateActions: [String: () -> Void] = [:]
    var nextInstance = 1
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

private final class InstanceIdentity {
    var ordinal: Int?
}

private struct Content: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    @State private var added: CGFloat = 0
    @State private var identity = InstanceIdentity()
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        let instanceName: String
        if name == "root" {
            instanceName = name
        } else {
            if identity.ordinal == nil {
                identity.ordinal = journal.nextInstance
                journal.nextInstance += 1
            }
            instanceName = name + "#" + String(identity.ordinal!)
        }
        journal.counts[instanceName, default: 0] += 1
        journal.enabled[instanceName] = enabled
        journal.stateActions[instanceName] = { added += 10 }
        return Color.red.frame(width: width, height: height.map { $0 + added })
            .background { Marker(name: instanceName) }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings {
                    journal.local[reading.name] = reading.frame
                    journal.insets[reading.name] = reading.insets
                }
            }
            .onAppear { journal.events.append("appear:" + instanceName) }
            .onDisappear { journal.events.append("disappear:" + instanceName) }
    }
}

private struct Counted<BodyContent: View>: View {
    let journal: Journal
    let content: BodyContent
    var body: some View {
        journal.counts["owner", default: 0] += 1
        return content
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
                              steps: [() -> Void] = [], fit: CGSize? = nil) {
    let host = UIHostingController(rootView: Counted(journal: journal, content: root)
        .onPreferenceChange(Frames.self) { journal.outer = $0 })
    let window = UIWindow(frame: UIScreen.main.bounds)
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.actions.removeAll()
        journal.stateActions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.12)
        window.layoutIfNeeded()
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "PathCount", journal.pathCount)
        r.record(phase + "Writes", journal.writes)
        r.record(phase + "PreferenceOrder", journal.outer.map { $0.name })
        let outer = Dictionary(journal.outer.map { ($0.name, $0.frame) }, uniquingKeysWith: { _, new in new })
        r.record(phase + "OuterFrames", outer, as: .geometry)
        r.record(phase + "LocalFrames", journal.local, as: .geometry)
        r.record(phase + "Insets", journal.insets, as: .geometry)
        r.record(phase + "Events", journal.events)
        r.record(phase + "Enabled", journal.enabled)
        let navigation = controllers(host)
        r.record(phase + "ControllerCounts", navigation.map { $0.viewControllers.count })
        r.record(phase + "Titles", navigation.map { $0.topViewController?.navigationItem.title ?? "" })
        let found = bars(host.view)
        r.record(phase + "BarFrames", found.map { bar in
            let frame = bar.convert(bar.bounds, to: window)
            return [Double(frame.minX), Double(frame.minY), Double(frame.width), Double(frame.height)]
        }, as: .geometry)
        let titleLabels = found.flatMap { labels($0) }
        r.record(phase + "BarLabelText", titleLabels.map { $0.text ?? "" })
        r.record(phase + "BarLabelSizes", titleLabels.map { Double($0.font.pointSize) }, as: .geometry)
        r.record(phase + "BarLabelHeights", titleLabels.map { Double($0.bounds.height) }, as: .geometry)
        r.record(phase + "BarLabelHidden", titleLabels.map { $0.isHidden })
        r.snapshotCurrent(phase + "Tree", host.view)
    }
    capture("initial")
    if let fit {
        let size = host.sizeThatFits(in: fit)
        r.record("fit", [Double(size.width), Double(size.height)], as: .geometry)
    }
    for (index, step) in steps.enumerated() {
        step()
        capture("step" + String(index))
    }
}

private struct Owner<Root: View>: View {
    let journal: Journal
    @State var path: NavigationPath
    @State var revision = 0
    let root: (Int) -> Root
    let operations: [(inout NavigationPath) -> Void]

    var body: some View {
        journal.counts["pathOwner", default: 0] += 1
        journal.pathCount = path.count
        journal.actions = operations.map { operation in
            { var next = path; operation(&next); path = next; journal.pathCount = next.count }
        } + [{ revision += 1 }]
        let binding = Binding(get: { path }, set: { next in
            journal.writes.append(next.count)
            journal.pathCount = next.count
            path = next
        })
        return NavigationStack(path: binding) { root(revision) }
    }
}

@MainActor
func probe_SwiftUI_NavigationStack_repeat_element(_ r: Recorder) {
    let journal = Journal()
    let root = Owner(journal: journal, path: NavigationPath(), root: { revision in
        Content(journal: journal, name: "root").navigationTitle("Root")
            .navigationDestination(for: Int.self) { value in
                let _ = journal.counts["destinationClosure", default: 0] += 1
                Content(journal: journal, name: "number" + String(value), width: 70, height: 30)
                    .navigationTitle("Number " + String(value))
            }
    }, operations: [{ $0.append(2) }, { $0.append(2) }, { $0.removeLast() }])
    observe(r, journal, root, steps: [
        { journal.actions[0]() },
        { journal.stateActions["number2#1"]?() },
        { journal.actions[1]() },
        { journal.stateActions["number2#2"]?(); journal.stateActions["number2#2"]?() },
        { journal.actions[2]() }
    ])
}
