// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private func navigationBars(_ view: UIView) -> [UINavigationBar] {
    let own = (view as? UINavigationBar).map { [$0] } ?? []
    return own + view.subviews.flatMap { navigationBars($0) }
}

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

private struct NumberKey: EnvironmentKey {
    static let defaultValue = 3
}

private extension EnvironmentValues {
    var sheetNumber: Int {
        get { self[NumberKey.self] }
        set { self[NumberKey.self] = newValue }
    }
}

private final class Journal: @unchecked Sendable {
    var counts: [String: Int] = [:]
    var localFrames: [String: [Double]] = [:]
    var outer: [Reading] = []
    var events: [String] = []
    var values: [String: Int] = [:]
    var shown = false
    var writes: [Bool] = []
    var dismissals = 0
    var setShown: ((Bool) -> Void)?
    var revise: (() -> Void)?
    var changeContent: (() -> Void)?
}

private func coordinates(_ rect: CGRect) -> [Double] {
    [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
}

private struct Marker: View {
    let name: String
    var body: some View {
        GeometryReader { proxy in
            Color.clear.preference(key: Frames.self, value: [Reading(name: name,
                frame: coordinates(proxy.frame(in: .global)))])
        }
    }
}

private struct Measured: View {
    let journal: Journal
    let name: String
    var width: CGFloat? = nil
    var height: CGFloat? = nil
    var ignoreInsets = false
    @State private var added: CGFloat = 0
    @Environment(\.sheetNumber) private var number

    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.values[name] = number
        if name == "modal" {
            journal.changeContent = { added += 15 }
        }
        let measured = Color.red.frame(width: width, height: height.map { $0 + added })
            .background { Marker(name: name) }
            .onPreferenceChange(Frames.self) { readings in
                for reading in readings { journal.localFrames[reading.name] = reading.frame }
            }
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear { journal.events.append("disappear:" + name) }
        return Group {
            if ignoreInsets { measured.ignoresSafeArea() }
            else { measured }
        }
    }
}

private struct Presenter: View {
    let journal: Journal
    let binding: Binding<Bool>
    let revision: Int
    let makeContent: (Int) -> AnyView

    var body: some View {
        journal.counts["presenter", default: 0] += 1
        return Measured(journal: journal, name: "root")
            .sheet(isPresented: binding, onDismiss: {
                journal.dismissals += 1
                journal.events.append("dismiss")
            }) {
                let _ = journal.counts["closure", default: 0] += 1
                makeContent(revision)
            }
            .onPreferenceChange(Frames.self) { journal.outer = $0 }
    }
}

private struct Owner: View {
    let journal: Journal
    let number: Int
    let makeContent: (Int) -> AnyView
    @State private var shown = false
    @State private var revision = 0

    var body: some View {
        journal.counts["owner", default: 0] += 1
        let binding = Binding(get: { shown }, set: { next in
            journal.writes.append(next)
            journal.events.append("write:" + String(next))
            journal.shown = next
            shown = next
        })
        journal.setShown = { binding.wrappedValue = $0 }
        journal.revise = { revision += 20 }
        return Presenter(journal: journal, binding: binding, revision: revision, makeContent: makeContent)
            .environment(\.sheetNumber, number)
    }
}

@MainActor
private func observe(_ r: Recorder, _ journal: Journal, number: Int = 3,
                     makeContent: @escaping (Int) -> AnyView, steps: [() -> Void]) {
    let host = UIHostingController(rootView: Owner(journal: journal, number: number, makeContent: makeContent))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.setShown = nil
        journal.revise = nil
        journal.changeContent = nil
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()

    func capture(_ phase: String) {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.10)
        window.layoutIfNeeded()
        r.record(phase + "Counts", journal.counts)
        r.record(phase + "Binding", journal.shown)
        r.record(phase + "Writes", journal.writes)
        r.record(phase + "Dismissals", journal.dismissals)
        r.record(phase + "Events", journal.events)
        r.record(phase + "Environment", journal.values)
        r.record(phase + "LocalFrames", journal.localFrames, as: journal.localFrames.isEmpty ? .value : .geometry)
        r.record(phase + "OuterOrder", journal.outer.map { $0.name })
        r.record(phase + "OuterFrames", journal.outer.map { $0.frame }, as: journal.outer.isEmpty ? .value : .geometry)
        let presented = host.presentedViewController
        r.record(phase + "Presented", presented != nil)
        r.record(phase + "ModalStyle", presented.map { $0.modalPresentationStyle.rawValue })
        if let presented {
            r.record(phase + "ModalFrame", coordinates(presented.view.convert(presented.view.bounds, to: window)), as: .geometry)
        } else {
            r.record(phase + "ModalFrame", nil)
        }
        r.record(phase + "WindowChildCount", window.subviews.count)
        r.record(phase + "WindowFrames", window.subviews.map { coordinates($0.convert($0.bounds, to: window)) },
                 as: window.subviews.isEmpty ? .value : .geometry)
        let bars = navigationBars(window).filter { !$0.isHidden }
        r.record(phase + "BarFrames", bars.map { coordinates($0.convert($0.bounds, to: window)) },
                 as: bars.isEmpty ? .value : .geometry)
        r.snapshotCurrent(phase + "Tree", window)
    }

    capture("initial")
    for (index, step) in steps.enumerated() {
        let phase = "step" + String(index)
        step()
        r.record(phase + "ImmediateDismissals", journal.dismissals)
        capture(phase)
    }
}

@MainActor
func probe_SwiftUI_Sheet_navigation_bar_content(_ r: Recorder) {
    let journal = Journal()
    observe(r, journal, makeContent: { revision in
        AnyView(NavigationStack {
            Measured(journal: journal, name: "modal")
                .toolbar {
                    ToolbarItem {
                        Measured(journal: journal, name: "item", width: 40, height: 30)
                    }
                }
        })
    }, steps: [{ journal.setShown?(true) }, { journal.setShown?(false) }])
}
