// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_edge_insets_field_mutation(_ r: Recorder) {
    let original = UIEdgeInsets(top: 1, left: -2, bottom: 3.5, right: 4)
    var copy = original
    copy.top = -5
    copy.left = 6.25
    copy.bottom = 0
    copy.right = -8
    r.record("original", [original.top, original.left, original.bottom, original.right].map(Double.init))
    r.record("copy", [copy.top, copy.left, copy.bottom, copy.right].map(Double.init))
}
