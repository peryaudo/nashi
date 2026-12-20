// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_popToViewController_animated(_ r: Recorder) {
    let _: (UINavigationController, UIViewController, Bool) -> [UIViewController]? = { $0.popToViewController($1, animated: $2) }
    r.record("compiled", true)
}
