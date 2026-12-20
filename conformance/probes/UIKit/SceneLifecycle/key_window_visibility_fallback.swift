// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_key_window_visibility_fallback(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.keyWindow
    let first = UIWindow(windowScene: scene)
    let second = UIWindow(windowScene: scene)
    let third = UIWindow(windowScene: scene)
    let windows = [first, second, third]
    defer {
        for window in windows { window.isHidden = true }
        original?.makeKey()
    }

    func key() -> Int? {
        windows.firstIndex { $0 === scene.keyWindow }
    }

    for window in windows {
        window.isHidden = false
    }
    r.record("shown", windows.map { !$0.isHidden })
    third.makeKey()
    r.record("thirdKey", key())
    second.makeKey()
    r.record("secondKey", key())
    first.makeKey()
    r.record("firstKey", key())
    r.record("visibleBeforeHide", windows.map { !$0.isHidden })
    first.isHidden = true
    r.record("visibleAfterHide", windows.map { !$0.isHidden })
    r.record("fallback", key())
}
