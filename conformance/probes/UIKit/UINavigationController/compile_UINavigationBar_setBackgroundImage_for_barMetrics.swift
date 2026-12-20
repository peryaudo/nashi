// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_setBackgroundImage_for_barMetrics(_ r: Recorder) {
    let _: (UINavigationBar, UIImage?, UIBarPosition, UIBarMetrics) -> Void = { $0.setBackgroundImage($1, for: $2, barMetrics: $3) }
    r.record("compiled", true)
}
