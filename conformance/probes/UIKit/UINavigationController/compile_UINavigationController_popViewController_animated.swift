// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_popViewController_animated(_ r: Recorder) {
    let _: (UINavigationController, Bool) -> UIViewController? = { $0.popViewController(animated: $1) }
    r.record("compiled", true)
}
