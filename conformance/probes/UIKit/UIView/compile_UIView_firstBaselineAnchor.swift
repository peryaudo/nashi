// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_firstBaselineAnchor(_ r: Recorder) {
    let _: (UIView) -> NSLayoutYAxisAnchor = { $0.firstBaselineAnchor }
    r.record("compiled", true)
}
