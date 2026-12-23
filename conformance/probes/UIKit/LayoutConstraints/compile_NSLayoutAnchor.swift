// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_LayoutConstraints_compile_NSLayoutAnchor(_ r: Recorder) {
    _ = { (a: NSLayoutAnchor<NSLayoutXAxisAnchor>, b: NSLayoutAnchor<NSLayoutXAxisAnchor>, c: CGFloat) -> [NSLayoutConstraint] in
        [a.constraint(equalTo: b), a.constraint(equalTo: b, constant: c),
         a.constraint(greaterThanOrEqualTo: b), a.constraint(greaterThanOrEqualTo: b, constant: c),
         a.constraint(lessThanOrEqualTo: b), a.constraint(lessThanOrEqualTo: b, constant: c)]
    }
    _ = { (coder: NSCoder) -> NSLayoutAnchor<AnyObject>? in NSLayoutAnchor<AnyObject>(coder: coder) }
    r.record("compiled", true)
}
