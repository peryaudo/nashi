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

@MainActor
private final class Actions {
    var opened: [String: OpenURLAction] = [:]
}

private struct Opener: View {
    let actions: Actions
    let name: String
    @Environment(\.openURL) private var openURL

    var body: some View {
        actions.opened[name] = openURL
        return Color.red.frame(width: 60, height: 24)
    }
}

@MainActor
private func handler(_ journal: Journal, _ name: String,
                     _ result: OpenURLAction.Result) -> OpenURLAction {
    OpenURLAction { url in
        journal.changes[name, default: []].append(url.absoluteString)
        journal.events.append("handler:" + name)
        return result
    }
}

@MainActor
private func call(_ r: Recorder, _ label: String, _ journal: Journal, _ action: OpenURLAction?, _ text: String) {
    guard let action, let url = URL(string: text) else {
        r.record(label + "Missing", true)
        return
    }
    journal.events = []
    journal.changes = [:]
    action(url) { accepted in journal.events.append("completion:" + String(accepted)) }
    r.record(label + "Immediate", journal.events)
    ProbeRunLoop.run(for: 0.20)
    r.record(label + "Settled", journal.events)
    r.record(label + "Urls", journal.changes)
}

@MainActor
func probe_SwiftUI_EnvironmentActions_url_system_action_in_nested_actions(_ r: Recorder) {
    let journal = Journal()
    let actions = Actions()
    let other = URL(string: "nashi-nobody-other://item/7")!
    let root = VStack {
        Opener(actions: actions, name: "same")
            .environment(\.openURL, handler(journal, "innerSame", .systemAction))
        Opener(actions: actions, name: "other")
            .environment(\.openURL, handler(journal, "innerOther", .systemAction(other)))
    }
    .environment(\.openURL, handler(journal, "outer", .handled))
    withWindow(UIHostingController(rootView: root)) { _, _ in
        call(r, "same", journal, actions.opened["same"], "nashi-nobody-handles://item/8")
        call(r, "other", journal, actions.opened["other"], "nashi-nobody-handles://item/9")
    }
}
