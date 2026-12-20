// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_delegate(_ r: Recorder) {
    let _: (UINavigationController) -> (any UINavigationControllerDelegate)? = { $0.delegate }
    let _: (UINavigationController, (any UINavigationControllerDelegate)?) -> Void = { $0.delegate = $1 }
    r.record("compiled", true)
}
