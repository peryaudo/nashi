// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_offset_no_bounce_negative(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.bounces = false
    v.setContentOffset(CGPoint(x: -15, y: -25), animated: false)
    r.record("offset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
