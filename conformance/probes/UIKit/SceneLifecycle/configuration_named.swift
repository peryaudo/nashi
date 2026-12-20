// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_configuration_named(_ r: Recorder) {
    let config = UISceneConfiguration(name: "First", sessionRole: .windowApplication)
    r.record("name", config.name)
    r.record("role", config.role.rawValue)
    r.record("sceneClassNil", config.sceneClass == nil)
    r.record("delegateClassNil", config.delegateClass == nil)
    r.record("windowSceneClass", config.sceneClass == UIWindowScene.self)
}
