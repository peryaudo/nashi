// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_snapshot_indicator_tall_viewport(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 75, height: 145))
    v.contentSize = CGSize(width: 190, height: 390)
    v.contentOffset = CGPoint(x: 30, y: 90)
    r.snapshot("structure", v, size: v.bounds.size)
}
