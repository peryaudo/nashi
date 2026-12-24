// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var events: [String] = []
    var actions: [String: @MainActor () -> Void] = [:]
}

private struct Content: View {
    let journal: Journal
    let name: String
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let action = dismiss
        journal.actions[name] = { action() }
        return Color.green.frame(width: 64, height: 36)
            .onAppear { journal.events.append("appear:" + name) }
            .onDisappear { journal.events.append("disappear:" + name) }
    }
}

private struct Trail: View {
    let journal: Journal
    @State private var path: [Int] = []

    var body: some View {
        journal.actions["push"] = { path = [3, 4] }
        journal.actions["path"] = { journal.events.append("path:" + path.map(String.init).joined(separator: ",")) }
        return NavigationStack(path: $path) {
            Content(journal: journal, name: "start")
                .navigationDestination(for: Int.self) { number in
                    Content(journal: journal, name: "page" + String(number))
                }
        }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_juniper_compass_ridge(_ r: Recorder) {
    let journal = Journal()
    let host = UIHostingController(rootView: Trail(journal: journal))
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
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = host
    window.makeKeyAndVisible()
    settle()
    journal.actions["push"]?()
    settle()
    settle()
    journal.events = []
    journal.actions["page4"]?()
    journal.actions["path"]?()
    settle()
    settle()
    journal.actions["path"]?()
    r.record("events", journal.events)
}
