// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_wide_viewport(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 160, height: 60))
    v.contentSize = CGSize(width: 480, height: 210)
    v.contentOffset = CGPoint(x: 55, y: 70)
    r.snapshot("structure", v, size: v.bounds.size)
}
