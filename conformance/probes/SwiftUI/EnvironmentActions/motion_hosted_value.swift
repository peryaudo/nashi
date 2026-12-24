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

private struct MotionReader: View {
    let journal: Journal
    let name: String
    @Environment(\.accessibilityReduceMotion) private var motion

    var body: some View {
        journal.seen[name, default: []].append(String(motion))
        return Color.red.frame(width: 60, height: 24)
    }
}

@MainActor
func probe_SwiftUI_EnvironmentActions_motion_hosted_value(_ r: Recorder) {
    let journal = Journal()
    let root = VStack {
        MotionReader(journal: journal, name: "first")
        MotionReader(journal: journal, name: "styled").preferredColorScheme(.dark)
    }
    withWindow(UIHostingController(rootView: root)) { _, settle in
        settle()
        r.record("seen", journal.seen)
    }
}
