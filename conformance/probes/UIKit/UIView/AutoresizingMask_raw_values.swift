// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_AutoresizingMask_raw_values(_ r: Recorder) {
    r.record("flexibleLeftMargin", UIView.AutoresizingMask.flexibleLeftMargin.rawValue)
    r.record("flexibleWidth", UIView.AutoresizingMask.flexibleWidth.rawValue)
    r.record("flexibleRightMargin", UIView.AutoresizingMask.flexibleRightMargin.rawValue)
    r.record("flexibleTopMargin", UIView.AutoresizingMask.flexibleTopMargin.rawValue)
    r.record("flexibleHeight", UIView.AutoresizingMask.flexibleHeight.rawValue)
    r.record("flexibleBottomMargin", UIView.AutoresizingMask.flexibleBottomMargin.rawValue)
    let empty: UIView.AutoresizingMask = []
    r.record("empty", empty.rawValue)
    let combined: UIView.AutoresizingMask = [.flexibleLeftMargin, .flexibleWidth, .flexibleRightMargin, .flexibleTopMargin, .flexibleHeight, .flexibleBottomMargin]
    r.record("combined", combined.rawValue)
}
