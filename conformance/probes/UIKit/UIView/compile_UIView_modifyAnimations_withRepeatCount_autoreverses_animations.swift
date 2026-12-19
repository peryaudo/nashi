// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_modifyAnimations_withRepeatCount_autoreverses_animations(_ r: Recorder) {
    let _: (CGFloat, Bool, () -> Void) -> Void = { UIView.modifyAnimations(withRepeatCount: $0, autoreverses: $1, animations: $2) }
    r.record("compiled", true)
}
