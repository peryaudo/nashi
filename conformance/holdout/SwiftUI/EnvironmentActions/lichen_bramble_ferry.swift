// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var seen: [String: [Bool]] = [:]
    var actions: [String: @MainActor () -> Void] = [:]
}

private struct Reading: View {
    let journal: Journal
    let name: String
    @Environment(\.accessibilityReduceMotion) private var motion

    var body: some View {
        journal.seen[name, default: []].append(motion)
        return Color.green.frame(width: 50, height: 20)
    }
}

private struct Presenter: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        return Reading(journal: journal, name: "below")
            .sheet(isPresented: $shown) { Reading(journal: journal, name: "above") }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_lichen_bramble_ferry(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Presenter(journal: journal))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    func settle() {
        window.layoutIfNeeded()
        ProbeRunLoop.run(for: 0.12)
        window.layoutIfNeeded()
    }
    defer {
        if host.presentedViewController != nil {
            host.dismiss(animated: false)
            settle()
        }
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    journal.actions["present"]?()
    settle()
    settle()
    r.record("seen", journal.seen)
}
