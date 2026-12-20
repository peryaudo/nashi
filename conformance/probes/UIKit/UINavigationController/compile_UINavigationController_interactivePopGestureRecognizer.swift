// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_interactivePopGestureRecognizer(_ r: Recorder) {
    let _: (UINavigationController) -> UIGestureRecognizer? = { $0.interactivePopGestureRecognizer }
    r.record("compiled", true)
}
