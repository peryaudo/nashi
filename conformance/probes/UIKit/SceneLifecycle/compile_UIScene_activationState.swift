// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_activationState(_ r: Recorder) {
    let _: (UIScene) -> UIScene.ActivationState = { $0.activationState }
    r.record("compiled", true)
}
