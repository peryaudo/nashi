// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_configuration_alias(_ r: Recorder) {
    let config = UISceneConfiguration(name: "alias", sessionRole: .windowApplication)
    let alias = config
    config.sceneClass = UIWindowScene.self
    r.record("same", config === alias)
    r.record("observed", alias.sceneClass == UIWindowScene.self)
    alias.sceneClass = nil
    r.record("cleared", config.sceneClass == nil)
}
