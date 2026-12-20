// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_setBackgroundImage_for(_ r: Recorder) {
    let _: (UINavigationBar, UIImage?, UIBarMetrics) -> Void = { $0.setBackgroundImage($1, for: $2) }
    r.record("compiled", true)
}
