// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_appliedContentSizeCategoryLimitsDescription(_ r: Recorder) {
    let _: (UIView) -> String = { $0.appliedContentSizeCategoryLimitsDescription }
    r.record("compiled", true)
}
