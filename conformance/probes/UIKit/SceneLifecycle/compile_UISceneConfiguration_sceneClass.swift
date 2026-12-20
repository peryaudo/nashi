// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UISceneConfiguration_sceneClass(_ r: Recorder) {
    let _: (UISceneConfiguration, AnyClass?) -> AnyClass? = { object, replacement in
        object.sceneClass = replacement
        return object.sceneClass
    }
    r.record("compiled", true)
}
