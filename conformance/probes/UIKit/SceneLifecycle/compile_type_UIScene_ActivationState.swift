// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_type_UIScene_ActivationState(_ r: Recorder) {
    let _: UIScene.ActivationState.Type = UIScene.ActivationState.self
    r.record("compiled", true)
}
