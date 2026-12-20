// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_key_window_transfer(_ r: Recorder) {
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
    func key() -> String {
        if scene.keyWindow === first { return "first" }
        if scene.keyWindow === second { return "second" }
        return "neither"
    }
    first.makeKeyAndVisible()
    r.record("first", key())
    second.makeKeyAndVisible()
    r.record("second", key())
    second.isHidden = true
    r.record("hidden", key())
}
