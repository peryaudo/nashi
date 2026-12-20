// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_popToRootViewController_animated(_ r: Recorder) {
    let _: (UINavigationController, Bool) -> [UIViewController]? = { $0.popToRootViewController(animated: $1) }
    r.record("compiled", true)
}
