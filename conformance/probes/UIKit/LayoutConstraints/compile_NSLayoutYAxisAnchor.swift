// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutYAxisAnchor(_ r: Recorder) {
    _ = { (a: NSLayoutYAxisAnchor, b: NSLayoutYAxisAnchor, m: CGFloat) -> [NSLayoutConstraint] in
        [a.constraint(equalToSystemSpacingBelow: b, multiplier: m),
         a.constraint(greaterThanOrEqualToSystemSpacingBelow: b, multiplier: m),
         a.constraint(lessThanOrEqualToSystemSpacingBelow: b, multiplier: m)]
    }
    _ = { (a: NSLayoutYAxisAnchor, b: NSLayoutYAxisAnchor) -> NSLayoutDimension in a.anchorWithOffset(to: b) }
    r.record("compiled", true)
}
