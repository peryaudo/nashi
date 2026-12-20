// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class SceneLifecycleAssignedScene: UIWindowScene {}

@MainActor
func probe_UIKit_SceneLifecycle_scene_class_assignment(_ r: Recorder) {
    let config = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
    config.sceneClass = SceneLifecycleAssignedScene.self
    r.record("assigned", config.sceneClass == SceneLifecycleAssignedScene.self)
    config.sceneClass = nil
    r.record("cleared", config.sceneClass == nil)
}
