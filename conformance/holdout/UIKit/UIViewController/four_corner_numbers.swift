// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIViewController_four_corner_numbers(_ r: Recorder) {
    var a = UIEdgeInsets(top: -2, left: 6, bottom: 10, right: -14)
    r.record("initial", [a.top, a.left, a.bottom, a.right])
    a.left = 12
    r.record("changed", [a.top, a.left, a.bottom, a.right])
    r.record("equal", a == UIEdgeInsets(top: -2, left: 12, bottom: 10, right: -14))
}
