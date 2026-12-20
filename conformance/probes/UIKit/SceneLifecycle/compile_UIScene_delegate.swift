// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIScene_delegate(_ r: Recorder) {
    let _: (UIScene, (any UISceneDelegate)?) -> (any UISceneDelegate)? = { object, replacement in
        object.delegate = replacement
        return object.delegate
    }
    r.record("compiled", true)
}
