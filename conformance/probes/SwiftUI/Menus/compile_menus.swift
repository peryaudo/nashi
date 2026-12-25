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
func probe_SwiftUI_Menus_compile_menus(_ r: Recorder) {
    let reference = { (title: String, resource: LocalizedStringResource, key: LocalizedStringKey) in
        _ = Menu { Button("A") {} } label: { Text("L") }
        _ = Menu { Button("A") {} } label: { Text("L") } primaryAction: {}
        _ = Menu("Literal") { Button("A") {} }
        _ = Menu(key) { Button("A") {} }
        _ = Menu(title) { Button("A") {} }
        _ = Menu(title[...]) { Button("A") {} }
        _ = Menu(resource) { Button("A") {} }
        _ = Menu("Literal") { Button("A") {} } primaryAction: {}
        _ = Menu(key) { Button("A") {} } primaryAction: {}
        _ = Menu(title) { Button("A") {} } primaryAction: {}
        _ = Menu(resource) { Button("A") {} } primaryAction: {}
        _ = Menu("Literal", systemImage: "star") { Button("A") {} }
        _ = Menu(key, systemImage: "star") { Button("A") {} }
        _ = Menu(title, systemImage: "star") { Button("A") {} }
        _ = Menu(resource, systemImage: "star") { Button("A") {} }
        _ = Menu("Literal", systemImage: "star") { Button("A") {} } primaryAction: {}
        _ = Menu(key, systemImage: "star") { Button("A") {} } primaryAction: {}
        _ = Menu(resource, systemImage: "star") { Button("A") {} } primaryAction: {}
        let text: Menu<Text, Button<Text>> = Menu("Literal") { Button("A") {} }
        let labeled: Menu<Label<Text, Image>, Button<Text>> = Menu("Literal", systemImage: "star") { Button("A") {} }
        _ = (text.body, labeled.body)
    }
    _ = reference
    r.record("compiles", true)
}
