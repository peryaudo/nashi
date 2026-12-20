// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_navigationBar(_ r: Recorder) {
    let _: (UINavigationController) -> UINavigationBar = { $0.navigationBar }
    r.record("compiled", true)
}
