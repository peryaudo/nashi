// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_SceneLifecycle_compile_UIWindowScene_keyWindow(_ r: Recorder) {
    let _: (UIWindowScene) -> UIWindow? = { $0.keyWindow }
    r.record("compiled", true)
}
