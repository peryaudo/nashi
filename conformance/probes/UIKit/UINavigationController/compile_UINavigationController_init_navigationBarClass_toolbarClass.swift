// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_init_navigationBarClass_toolbarClass(_ r: Recorder) {
    let _: (AnyClass?, AnyClass?) -> UINavigationController = { UINavigationController(navigationBarClass: $0, toolbarClass: $1) }
    r.record("compiled", true)
}
