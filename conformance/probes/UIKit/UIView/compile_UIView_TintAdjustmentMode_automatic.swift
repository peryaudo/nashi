// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_TintAdjustmentMode_automatic(_ r: Recorder) {
    let _: UIView.TintAdjustmentMode = UIView.TintAdjustmentMode.automatic
    r.record("compiled", true)
}
