// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_toolbar(_ r: Recorder) {
    let _: (UINavigationController) -> UIToolbar? = { $0.toolbar }
    r.record("compiled", true)
}
