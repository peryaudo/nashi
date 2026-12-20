// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UINavigationController_compile_UIBarPosition_bottom(_ r: Recorder) {
    let _: () -> UIBarPosition = { UIBarPosition.bottom }
    r.record("compiled", true)
}
