// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneConfiguration_name(_ r: Recorder) {
    let _: (UISceneConfiguration) -> String? = { $0.name }
    r.record("compiled", true)
}
