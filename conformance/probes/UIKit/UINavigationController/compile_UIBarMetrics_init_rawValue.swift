// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarMetrics_init_rawValue(_ r: Recorder) {
    let _: (Int) -> UIBarMetrics? = { UIBarMetrics(rawValue: $0) }
    r.record("compiled", true)
}
