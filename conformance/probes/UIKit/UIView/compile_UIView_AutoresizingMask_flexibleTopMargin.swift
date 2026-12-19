// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_AutoresizingMask_flexibleTopMargin(_ r: Recorder) {
    let _: UIView.AutoresizingMask = UIView.AutoresizingMask.flexibleTopMargin
    r.record("compiled", true)
}
