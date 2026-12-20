// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_inset_offset_empty_nonleading(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 0, height: 0)
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.record("before", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    r.record("afterInset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.layoutIfNeeded()
    r.record("insetLayout", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInset = .zero
    r.record("afterReset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.layoutIfNeeded()
    r.record("resetLayout", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
