// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_adjusted_detached_negative(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentInset = UIEdgeInsets(top: -12, left: -9, bottom: -8, right: -7)
    for behavior in [UIScrollView.ContentInsetAdjustmentBehavior.automatic, .scrollableAxes, .never, .always] {
        v.contentInsetAdjustmentBehavior = behavior
        r.record(String(behavior.rawValue), [v.adjustedContentInset.top, v.adjustedContentInset.left, v.adjustedContentInset.bottom, v.adjustedContentInset.right].map(Double.init), as: .geometry)
    }
}
