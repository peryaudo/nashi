// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIView_compile_UIView_contentCompressionResistancePriority_for(_ r: Recorder) {
    let _: (UIView, NSLayoutConstraint.Axis) -> UILayoutPriority = { $0.contentCompressionResistancePriority(for: $1) }
    r.record("compiled", true)
}
