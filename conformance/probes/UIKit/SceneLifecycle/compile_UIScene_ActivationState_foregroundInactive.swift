// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_ActivationState_foregroundInactive(_ r: Recorder) {
    let _: UIScene.ActivationState = .foregroundInactive
    r.record("compiled", true)
}
