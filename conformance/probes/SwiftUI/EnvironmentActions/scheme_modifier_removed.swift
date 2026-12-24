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

private struct Stage: View {
    let journal: Journal
    let step: Int
    var body: some View {
        VStack {
            SchemeReader(journal: journal, name: "stays")
            if step == 0 {
                Color.blue.frame(width: 30, height: 30).preferredColorScheme(.dark)
            }
        }
    }
}

private struct Changing: View {
    let journal: Journal
    @State private var step = 0

    var body: some View {
        journal.counts["owner", default: 0] += 1
        journal.actions["next"] = { step += 1 }
        return Stage(journal: journal, step: step)
    }
}

@MainActor
private func observeSteps(_ r: Recorder, _ journal: Journal, _ count: Int) {
    let host = UIHostingController(rootView: Changing(journal: journal))
    withWindow(host) { window, settle in
        settle()
        styles(r, "step0", window, host)
        readings(r, "step0", journal)
        for index in 1...count {
            journal.actions["next"]?()
            settle()
            settle()
            styles(r, "step" + String(index), window, host)
            readings(r, "step" + String(index), journal)
        }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_scheme_modifier_removed(_ r: Recorder) {
    observeSteps(r, Journal(), 1)
}
