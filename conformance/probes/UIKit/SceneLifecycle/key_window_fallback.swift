// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_key_window_fallback(_ r: Recorder) {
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
    first.makeKeyAndVisible()
    second.makeKeyAndVisible()
    third.makeKeyAndVisible()
    first.makeKey()
    r.record("before", key())
    r.record("visible", windows.map { !$0.isHidden })
    first.isHidden = true
    r.record("afterFirst", key())
    third.isHidden = true
    r.record("afterThird", key())
    second.isHidden = true
    r.record("afterAll", key())
}
