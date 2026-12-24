// SPDX-License-Identifier: Apache-2.0
import Foundation
import SwiftUI
import UIKit
import ProbeKit

@MainActor
private final class Journal {
    var seen: [String: [String]] = [:]
    var actions: [String: @MainActor () -> Void] = [:]
}

private struct SchemeReader: View {
    let journal: Journal
    let name: String
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        journal.seen[name, default: []].append(String(describing: scheme))
        return Color.blue.frame(width: 50, height: 30)
    }
}

private struct Presenter: View {
    let journal: Journal
    @State private var shown = false

    var body: some View {
        journal.actions["present"] = { shown = true }
        return SchemeReader(journal: journal, name: "presenter")
            .fullScreenCover(isPresented: $shown) {
                VStack {
                    SchemeReader(journal: journal, name: "coverFirst")
                    SchemeReader(journal: journal, name: "coverSecond").preferredColorScheme(.dark)
                }
            }
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_sorrel_kite_hollow(_ r: Recorder) {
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
        ProbeRunLoop.run(for: 0.15)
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
    r.record("windowStyle", window.traitCollection.userInterfaceStyle.rawValue)
    r.record("presenterStyle", host.view.traitCollection.userInterfaceStyle.rawValue)
    r.record("coverStyle", host.presentedViewController?.traitCollection.userInterfaceStyle.rawValue)
}
