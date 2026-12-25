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
private func viewsUnder(_ view: UIView, _ depth: Int = 0) -> [UIView] {
    if depth > 40 { return [] }
    let listed = (view.accessibilityElements ?? []).compactMap { $0 as? UIView }
    let subviews = view.subviews
    let extra = listed.filter { element in !subviews.contains { $0 === element } }
    return [view] + (subviews + extra).flatMap { viewsUnder($0, depth + 1) }
}

// The public accessibility action of every view under the window: no public call delivers a touch.
@MainActor
private func activateViews(_ r: Recorder, _ key: String, _ window: UIWindow, _ controller: UIViewController,
                           _ journal: Journal) {
    let found = viewsUnder(window)
    let labels = found.filter { $0.isAccessibilityElement }.map { $0.accessibilityLabel ?? "" }
    r.record(key + "ElementLabels", labels)
    var returned = false
    for view in found where view !== window {
        if view.accessibilityActivate() { returned = true }
    }
    settle(window, 0.3)
    r.record(key + "Returned", returned)
    r.record(key + "Events", journal.events)
    r.record(key + "Presented", controller.presentedViewController != nil)
    if controller.presentedViewController != nil {
        controller.dismiss(animated: false)
        settle(window)
    }
}

@MainActor
func probe_SwiftUI_Menus_activate_button_with_context_menu(_ r: Recorder) {
    let journal = Journal()
    present(VStack(spacing: 20) {
        Button("Tap") { journal.events.append("tap") }.contextMenu {
            Button("First") { journal.events.append("first") }.onAppear { journal.events.append("appear:first") }
        }
        Button("Other") { journal.events.append("other") }.contextMenu {
            Button("Second") { journal.events.append("second") }
        } preview: {
            Color.red.frame(width: 100, height: 100).onAppear { journal.events.append("appear:preview") }
        }
    }) { window, controller in
        activateViews(r, "activated", window, controller, journal)
    }
}
