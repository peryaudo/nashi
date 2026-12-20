// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_scene_class_unrelated(_ r: Recorder) {
    let config = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
    config.sceneClass = NSObject.self
    r.record("accepted", config.sceneClass == NSObject.self)
    r.record("nil", config.sceneClass == nil)
}
