// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_size_shrink_layout(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 180, y: 250)
    v.contentSize = CGSize(width: 120, height: 100)
    v.layoutIfNeeded()
    r.record("afterShrink", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.frame.size = CGSize(width: 200, height: 200)
    v.layoutIfNeeded()
    r.record("afterGrow", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
