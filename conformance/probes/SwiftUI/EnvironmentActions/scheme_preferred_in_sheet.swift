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

private struct Presenter: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        journal.actions["close"] = { shown = false }
        return SchemeReader(journal: journal, name: "presenter")
            .sheet(isPresented: $shown) {
                SchemeReader(journal: journal, name: "sheet").preferredColorScheme(.dark)
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_scheme_preferred_in_sheet(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Presenter(journal: journal))
    withWindow(host) { window, settle in
        journal.actions["present"]?()
        settle()
        settle()
        styles(r, "presented", window, host)
        readings(r, "presented", journal)
        if let sheet = host.presentedViewController {
            r.record("sheetOverride", sheet.view.overrideUserInterfaceStyle.rawValue)
            r.record("sheetStyle", sheet.traitCollection.userInterfaceStyle.rawValue)
        }
        journal.actions["close"]?()
        settle()
        settle()
        styles(r, "closed", window, host)
        readings(r, "closed", journal)
    }
}
