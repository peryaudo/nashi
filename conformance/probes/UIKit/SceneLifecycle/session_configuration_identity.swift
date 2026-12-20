// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_session_configuration_identity(_ r: Recorder) {
    let scenes = UIApplication.shared.connectedScenes
    r.record("sceneCount", scenes.count)
    guard scenes.count == 1, let scene = scenes.first as? UIWindowScene else { return }
    let first = scene.session.configuration
    let second = scene.session.configuration
    r.record("same", first === second)
    r.record("name", first.name)
    r.record("role", first.role.rawValue)
}
