// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_connected_scene(_ r: Recorder) {
    let app = UIApplication.shared
    let scenes = app.connectedScenes
    r.record("count", scenes.count)
    r.record("sharedIdentity", app === UIApplication.shared)
    guard scenes.count == 1, let scene = scenes.first else { return }
    r.record("windowScene", scene is UIWindowScene)
    r.record("sessionBackReference", scene.session.scene === scene)
    r.record("role", scene.session.role.rawValue)
    let config = scene.session.configuration
    r.record("nameNil", config.name == nil)
    r.record("sceneClassNil", config.sceneClass == nil)
    r.record("delegateClassNil", config.delegateClass == nil)
}
