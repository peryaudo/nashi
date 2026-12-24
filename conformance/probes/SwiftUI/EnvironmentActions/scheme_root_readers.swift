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

private struct Parent: View {
    let journal: Journal
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        journal.seen["parent", default: []].append(String(describing: scheme))
        return VStack {
            SchemeReader(journal: journal, name: "modified").preferredColorScheme(.dark)
            SchemeReader(journal: journal, name: "sibling")
        }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_scheme_root_readers(_ r: Recorder) {
    let journal = Journal()
    withWindow(UIHostingController(rootView: Parent(journal: journal))) { _, settle in
        settle()
        readings(r, "mounted", journal)
    }
}
