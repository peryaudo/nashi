// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var counts: [String: Int] = [:]
    var seen: [String: [String]] = [:]
    var changes: [String: [String]] = [:]
    var actions: [String: @MainActor () -> Void] = [:]
    var shown: @MainActor () -> Bool = { false }
}

@MainActor
private func withWindow(_ root: UIViewController, _ work: (UIWindow, () -> Void) -> Void) {
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    window.rootViewController = root
    window.makeKeyAndVisible()
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.10)
        window.layoutIfNeeded()
    }
    defer {
        if root.presentedViewController != nil {
            root.dismiss(animated: false)
            settle()
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    settle()
    work(window, settle)
}

private struct SchemeReader: View {
    let journal: Journal
    let name: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        journal.counts[name, default: 0] += 1
        journal.seen[name, default: []].append(String(describing: scheme))
        return Color.red.frame(width: 60, height: 24)
    }
}

@MainActor
private func styles(_ r: Recorder, _ label: String, _ window: UIWindow, _ host: UIViewController) {
    r.record(label + "WindowOverride", window.overrideUserInterfaceStyle.rawValue)
    r.record(label + "WindowStyle", window.traitCollection.userInterfaceStyle.rawValue)
    r.record(label + "ViewOverride", host.view.overrideUserInterfaceStyle.rawValue)
    r.record(label + "ViewStyle", host.view.traitCollection.userInterfaceStyle.rawValue)
    r.record(label + "ControllerStyle", host.traitCollection.userInterfaceStyle.rawValue)
}

@MainActor
private func readings(_ r: Recorder, _ label: String, _ journal: Journal) {
    r.record(label + "Seen", journal.seen)
    r.record(label + "Counts", journal.counts)
}

private struct Stack: View {
    let journal: Journal
    @State private var path: [Int] = []

    var body: some View {
        journal.actions["push"] = { path = [1] }
        journal.actions["pop"] = { path = [] }
        return NavigationStack(path: $path) {
            SchemeReader(journal: journal, name: "root")
                .navigationTitle("Root")
                .navigationDestination(for: Int.self) { _ in
                    SchemeReader(journal: journal, name: "pushed").preferredColorScheme(.dark)
                }
        }
    }
}

@MainActor
private func bars(_ view: UIView) -> [UINavigationBar] {
    let own = (view as? UINavigationBar).map { [$0] } ?? []
    return own + view.subviews.flatMap { bars($0) }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_scheme_preferred_in_pushed_screen(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Stack(journal: journal))
    withWindow(host) { window, settle in
        for step in ["push", "pop"] {
            journal.actions[step]?()
            settle()
            settle()
            styles(r, step, window, host)
            readings(r, step, journal)
            r.record(step + "BarStyles", bars(host.view).map { $0.traitCollection.userInterfaceStyle.rawValue })
        }
    }
}
