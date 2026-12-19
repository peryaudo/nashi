// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AutoresizingMask_flexibleWidth(_ r: Recorder) {
    let _: UIView.AutoresizingMask = UIView.AutoresizingMask.flexibleWidth
    r.record("compiled", true)
}
