// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_equal_values(_ r: Recorder) {
    let a = UIEdgeInsets(top: -1, left: 2.5, bottom: 3, right: -4)
    let b = UIEdgeInsets(top: -1, left: 2.5, bottom: 3, right: -4)
    r.record("operator", a == b)
    r.record("function", UIEdgeInsetsEqualToEdgeInsets(a, b))
}
