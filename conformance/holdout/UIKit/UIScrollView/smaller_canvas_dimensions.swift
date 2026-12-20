// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_smaller_canvas_dimensions(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 160, y: 190)
    v.contentSize = CGSize(width: 90, height: 110)
    r.record("afterShrink", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.frame.size = CGSize(width: 210, height: 190)
    r.record("afterGrow", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
