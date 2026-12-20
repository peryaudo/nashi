// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarPosition_topAttached(_ r: Recorder) {
    let _: () -> UIBarPosition = { UIBarPosition.topAttached }
    r.record("compiled", true)
}
