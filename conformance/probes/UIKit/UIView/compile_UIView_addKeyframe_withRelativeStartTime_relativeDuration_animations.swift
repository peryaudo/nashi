// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_addKeyframe_withRelativeStartTime_relativeDuration_animations(_ r: Recorder) {
    let _: (Double, Double, @escaping () -> Void) -> Void = { UIView.addKeyframe(withRelativeStartTime: $0, relativeDuration: $1, animations: $2) }
    r.record("compiled", true)
}
