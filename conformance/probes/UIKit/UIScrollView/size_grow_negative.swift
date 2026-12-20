// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_size_grow_negative(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: -20, y: -30)
    r.record("before", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentSize = CGSize(width: 400, height: 500)
    r.record("afterGrow", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.layoutIfNeeded()
    r.record("afterLayout", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
