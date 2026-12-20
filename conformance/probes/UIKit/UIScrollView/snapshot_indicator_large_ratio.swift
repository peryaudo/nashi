// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_large_ratio(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 120, height: 90))
    v.contentSize = CGSize(width: 1200, height: 900)
    v.contentOffset = CGPoint(x: 300, y: 240)
    r.snapshot("structure", v, size: v.bounds.size)
}
