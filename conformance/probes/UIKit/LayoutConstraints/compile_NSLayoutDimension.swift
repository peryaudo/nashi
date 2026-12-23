// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutDimension(_ r: Recorder) {
    _ = { (a: NSLayoutDimension, b: NSLayoutDimension, m: CGFloat, c: CGFloat) -> [NSLayoutConstraint] in
        [a.constraint(equalToConstant: c),
         a.constraint(greaterThanOrEqualToConstant: c),
         a.constraint(lessThanOrEqualToConstant: c),
         a.constraint(equalTo: b, multiplier: m),
         a.constraint(equalTo: b, multiplier: m, constant: c),
         a.constraint(greaterThanOrEqualTo: b, multiplier: m),
         a.constraint(greaterThanOrEqualTo: b, multiplier: m, constant: c),
         a.constraint(lessThanOrEqualTo: b, multiplier: m),
         a.constraint(lessThanOrEqualTo: b, multiplier: m, constant: c)]
    }
    r.record("compiled", true)
}
