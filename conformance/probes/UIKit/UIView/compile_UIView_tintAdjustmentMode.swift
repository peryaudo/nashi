// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_tintAdjustmentMode(_ r: Recorder) {
    let _: (UIView) -> UIView.TintAdjustmentMode = { $0.tintAdjustmentMode }
    let _: (UIView, UIView.TintAdjustmentMode) -> Void = { $0.tintAdjustmentMode = $1 }
    r.record("compiled", true)
}
