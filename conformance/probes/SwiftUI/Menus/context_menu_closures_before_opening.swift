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

private struct Peek: View {
    let journal: Journal
    let name: String
    var body: some View {
        journal.events.append("body:" + name)
        return Color.blue.frame(width: 40, height: 40).onAppear { journal.events.append("appear:" + name) }
    }
}

@MainActor
func probe_SwiftUI_Menus_context_menu_closures_before_opening(_ r: Recorder) {
    let journal = Journal()
    present(VStack(spacing: 8) {
        Text("Plain form").contextMenu {
            let _ = journal.events.append("closure:items")
            Button("A") {}.onAppear { journal.events.append("appear:item") }
        }
        Text("Preview form").contextMenu {
            let _ = journal.events.append("closure:previewItems")
            Button("B") {}
        } preview: {
            let _ = journal.events.append("closure:preview")
            Peek(journal: journal, name: "preview")
        }
    }) { _, _ in
        r.record("ran", journal.events.sorted())
    }
}
