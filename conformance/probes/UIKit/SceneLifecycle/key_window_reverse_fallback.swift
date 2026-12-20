// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_key_window_reverse_fallback(_ r: Recorder) {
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
    third.makeKeyAndVisible()
    second.makeKeyAndVisible()
    first.makeKeyAndVisible()
    r.record("before", key())
    r.record("visible", windows.map { !$0.isHidden })
    r.record("membership", scene.windows.compactMap { member in windows.firstIndex { $0 === member } })
    first.isHidden = true
    r.record("afterFirst", key())
}
