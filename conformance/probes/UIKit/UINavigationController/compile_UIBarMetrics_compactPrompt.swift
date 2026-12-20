// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarMetrics_compactPrompt(_ r: Recorder) {
    let _: () -> UIBarMetrics = { UIBarMetrics.compactPrompt }
    r.record("compiled", true)
}
