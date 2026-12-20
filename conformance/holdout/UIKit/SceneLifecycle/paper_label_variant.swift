// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_paper_label_variant(_ r: Recorder) {
    let config = UISceneConfiguration(name: "Second", sessionRole: .windowApplication)
    r.record("name", config.name)
    r.record("role", config.role.rawValue)
    r.record("sceneClassNil", config.sceneClass == nil)
    r.record("delegateClassNil", config.delegateClass == nil)
    r.record("windowSceneClass", config.sceneClass == UIWindowScene.self)
}
