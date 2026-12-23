// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutXAxisAnchor(_ r: Recorder) {
    _ = { (a: NSLayoutXAxisAnchor, b: NSLayoutXAxisAnchor, m: CGFloat) -> [NSLayoutConstraint] in
        [a.constraint(equalToSystemSpacingAfter: b, multiplier: m),
         a.constraint(greaterThanOrEqualToSystemSpacingAfter: b, multiplier: m),
         a.constraint(lessThanOrEqualToSystemSpacingAfter: b, multiplier: m)]
    }
    _ = { (a: NSLayoutXAxisAnchor, b: NSLayoutXAxisAnchor) -> NSLayoutDimension in a.anchorWithOffset(to: b) }
    r.record("compiled", true)
}
