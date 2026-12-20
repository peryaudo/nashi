// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_nonpositive_extent(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 40, height: 50)
    v.contentInset = UIEdgeInsets(top: -30, left: -20, bottom: -25, right: -20)
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.snapshot("structure", v, size: v.bounds.size)
}
