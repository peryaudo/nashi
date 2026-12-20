// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleResponderDelegate: UIResponder, UIWindowSceneDelegate {}

@MainActor
func probe_UIKit_SceneLifecycle_responder_chain(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.delegate
    let window = UIWindow(windowScene: scene)
    defer {
        window.isHidden = true
        scene.delegate = original
    }
    window.isHidden = false
    r.record("windowNext", window.next === scene)
    r.record("sceneNext", scene.next === UIApplication.shared)
    r.record("sceneNextNil", scene.next == nil)
    let delegate = SceneLifecycleResponderDelegate()
    scene.delegate = delegate
    r.record("withDelegate", [scene.next === delegate, scene.next === UIApplication.shared, scene.next == nil])
}
