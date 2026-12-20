// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_tiny_viewport(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 10, height: 12))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentOffset = CGPoint(x: 20, y: 35)
    r.snapshot("structure", v, size: v.bounds.size)
}
