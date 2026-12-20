// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneConfiguration_role(_ r: Recorder) {
    let _: (UISceneConfiguration) -> UISceneSession.Role = { $0.role }
    r.record("compiled", true)
}
