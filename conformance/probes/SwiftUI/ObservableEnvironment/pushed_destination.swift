// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

private final class Journal: @unchecked Sendable {
    var reads: [String: [String]] = [:]
    var notes: [String: [String]] = [:]
    var actions: [String: () -> Void] = [:]
    func body(_ view: String, _ value: String = "") { reads[view, default: []].append(value) }
    func note(_ key: String, _ value: String) { notes[key, default: []].append(value) }
}

@MainActor
private func present<V: View>(_ root: V, _ journal: Journal, _ r: Recorder, steps: [(String, () -> Void)]) {
    let host = UIHostingController(rootView: root)
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        journal.actions["close"]?()
        ProbeRunLoop.run(for: 0.05)
        journal.actions.removeAll()
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.1)
        window.layoutIfNeeded()
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    r.record("mounted", journal.reads)
    for (phase, step) in steps {
        step()
        settle()
        r.record(phase, journal.reads)
        r.record(phase + "Presented", host.presentedViewController != nil)
    }
}

@Observable private final class Model {
    var name: String
    var other = 0
    init(_ name: String) { self.name = name }
}

private struct Reader: View {
    let journal: Journal
    var label = "reader"
    @Environment(Model.self) private var model: Model?
    var body: some View {
        journal.body(label, model?.name ?? "nil")
        return Color.clear
    }
}

private struct Owner: View {
    let journal: Journal
    let model: Model
    @State private var path: [Int] = []
    var body: some View {
        journal.body("owner")
        journal.actions["push"] = { path = [1] }
        return NavigationStack(path: $path) {
            Color.clear
                .navigationDestination(for: Int.self) { _ in
                    journal.body("closure", String(model.other))
                    return VStack {
                        Text(String(model.other))
                        Reader(journal: journal, label: "pushed")
                    }
                }
        }
        .environment(model)
    }
}

@MainActor
func probe_SwiftUI_ObservableEnvironment_pushed_destination(_ r: Recorder) {
    let journal = Journal()
    let object = Model("a")
    present(Owner(journal: journal, model: object), journal, r, steps: [
        ("pushed", { journal.actions["push"]?() }),
        ("changed", { object.name = "b" }),
        ("closureChanged", { object.other = 1 }),
        ("closureChangedAgain", { object.other = 2 })
    ])
}
