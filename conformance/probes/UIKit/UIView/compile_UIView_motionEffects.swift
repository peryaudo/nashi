// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_motionEffects(_ r: Recorder) {
    let _: (UIView) -> [UIMotionEffect] = { $0.motionEffects }
    let _: (UIView, [UIMotionEffect]) -> Void = { $0.motionEffects = $1 }
    r.record("compiled", true)
}
