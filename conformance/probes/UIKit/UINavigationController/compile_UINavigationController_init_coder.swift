// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UINavigationController_init_coder(_ r: Recorder) {
    let _: (NSCoder) -> UINavigationController? = { UINavigationController(coder: $0) }
    r.record("compiled", true)
}
