// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_window_membership_lifetime(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.keyWindow
    defer { original?.makeKey() }

    for shown in [false, true] {
        let label = shown ? "shown" : "hidden"
        weak var reference: UIWindow?
        autoreleasepool {
            let window = UIWindow(windowScene: scene)
            reference = window
            window.isHidden = !shown
            r.record(label + "Before", scene.windows.contains { $0 === window })
        }
        r.record(label + "Alive", reference != nil)
        r.record(label + "After", scene.windows.contains { $0 === reference })
        if let window = reference {
            window.isHidden = true
            window.rootViewController = nil
            window.windowScene = nil
        }
    }
}
