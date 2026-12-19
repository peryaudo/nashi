// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_type_UIView_TintAdjustmentMode(_ r: Recorder) {
    let _: UIView.TintAdjustmentMode.Type = UIView.TintAdjustmentMode.self
    r.record("compiled", true)
}
