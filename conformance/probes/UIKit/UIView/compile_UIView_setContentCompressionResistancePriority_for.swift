// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_setContentCompressionResistancePriority_for(_ r: Recorder) {
    let _: (UIView, UILayoutPriority, NSLayoutConstraint.Axis) -> Void = { $0.setContentCompressionResistancePriority($1, for: $2) }
    r.record("compiled", true)
}
