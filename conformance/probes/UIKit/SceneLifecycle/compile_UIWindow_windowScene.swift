// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindow_windowScene(_ r: Recorder) {
    let _: (UIWindow, UIWindowScene?) -> UIWindowScene? = { object, replacement in
        object.windowScene = replacement
        return object.windowScene
    }
    r.record("compiled", true)
}
