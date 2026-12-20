// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_key_window_detach_fallback(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.keyWindow
    let first = UIWindow(windowScene: scene)
    let second = UIWindow(windowScene: scene)
    defer {
        second.isHidden = true
        first.isHidden = true
        original?.makeKey()
    }

    first.makeKeyAndVisible()
    r.record("firstKey", scene.keyWindow === first)
    second.makeKeyAndVisible()
    r.record("secondKey", scene.keyWindow === second)
    r.record("visibleBefore", [!first.isHidden, !second.isHidden])
    second.windowScene = nil
    r.record("visibleAfter", [!first.isHidden, !second.isHidden])
    r.record("keyStatus", [first.isKeyWindow, second.isKeyWindow])
    r.record("fallbackToFirst", scene.keyWindow === first)
    r.record("noKeyWindow", scene.keyWindow == nil)
}
