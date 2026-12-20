// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationBar_backgroundImage_for(_ r: Recorder) {
    let _: (UINavigationBar, UIBarMetrics) -> UIImage? = { $0.backgroundImage(for: $1) }
    r.record("compiled", true)
}
