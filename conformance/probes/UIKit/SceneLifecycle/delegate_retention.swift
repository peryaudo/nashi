// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleRetainedDelegate: NSObject, UIWindowSceneDelegate {}

@MainActor
func probe_UIKit_SceneLifecycle_delegate_retention(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let original = scene.delegate
    defer { scene.delegate = original }
    r.record("initialNil", original == nil)
    var delegate: SceneLifecycleRetainedDelegate? = SceneLifecycleRetainedDelegate()
    scene.delegate = delegate
    r.record("same", scene.delegate === delegate)
    delegate = nil
    r.record("retained", scene.delegate != nil)
    scene.delegate = nil
    r.record("cleared", scene.delegate == nil)
}
