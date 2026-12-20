// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_changed_viewport_dimensions(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 60, y: 70)
    v.frame.size = CGSize(width: 160, height: 130)
    r.record("offset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
