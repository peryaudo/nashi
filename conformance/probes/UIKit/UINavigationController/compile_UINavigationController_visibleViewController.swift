// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_visibleViewController(_ r: Recorder) {
    let _: (UINavigationController) -> UIViewController? = { $0.visibleViewController }
    r.record("compiled", true)
}
