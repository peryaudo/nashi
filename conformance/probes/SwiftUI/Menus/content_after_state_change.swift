// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import SwiftUI
import CoreText
import ProbeKit

@MainActor
private final class Journal {
    var frames: [String: [Double]] = [:]
    var events: [String] = []
    var actions: [String: () -> Void] = [:]
}

private struct Marker: View {
    let journal: Journal
    let name: String
    var body: some View {
        GeometryReader { proxy in
            let rect = proxy.frame(in: .global)
            let _ = journal.frames[name] = [Double(rect.minX), Double(rect.minY), Double(rect.width), Double(rect.height)]
            Color.clear
        }
    }
}

private extension View {
    func measured(_ name: String, _ journal: Journal) -> some View {
        background { Marker(journal: journal, name: name) }
    }
}

@MainActor
private func settle(_ window: UIWindow, _ seconds: Double = 0.1) {
    window.layoutIfNeeded()
    ProbeRunLoop.run(for: seconds)
    window.layoutIfNeeded()
}

// Shows the root in a key window with animations off, and restores the state.
@MainActor
private func present<V: View>(_ root: V, dark: Bool = false, _ use: (UIWindow, UIViewController) -> Void) {
    let controller = UIHostingController(rootView: root.environment(\.locale, Locale(identifier: "en_US")))
    let scenes = UIApplication.shared.connectedScenes
    let scene = scenes.count == 1 ? scenes.first as? UIWindowScene : nil
    let original = scene?.keyWindow
    let window = UIWindow(frame: UIScreen.main.bounds)
    window.windowScene = scene
    window.overrideUserInterfaceStyle = dark ? .dark : .light
    let animations = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(false)
    defer {
        window.isHidden = true
        window.rootViewController = nil
        original?.makeKey()
        UIView.setAnimationsEnabled(animations)
    }
    window.rootViewController = controller
    window.makeKeyAndVisible()
    settle(window)
    use(window, controller)
}

@MainActor
private func recordFrames(_ r: Recorder, _ key: String, _ journal: Journal) {
    r.record(key, journal.frames, as: journal.frames.isEmpty ? .value : .geometry)
}

private struct Item: View {
    let journal: Journal
    let revision: Int
    var body: some View {
        journal.events.append("body:\(revision)")
        return Button("Item \(revision)") {}.onAppear { journal.events.append("appear:\(revision)") }
    }
}

private struct Host: View {
    let journal: Journal
    @State private var revision = 0
    var body: some View {
        journal.actions["revise"] = { revision += 1 }
        return Menu {
            Item(journal: journal, revision: revision)
        } label: {
            Text("Revision \(revision)")
        }
    }
}

@MainActor
func probe_SwiftUI_Menus_content_after_state_change(_ r: Recorder) {
    let journal = Journal()
    present(Host(journal: journal)) { window, _ in
        r.record("first", journal.events)
        journal.actions["revise"]?()
        settle(window)
        r.record("revised", journal.events)
        journal.actions.removeAll()
    }
}
