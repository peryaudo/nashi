// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_inset_offset_reduce_leading(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    v.contentInset = UIEdgeInsets(top: 10, left: 20, bottom: 30, right: 40)
    v.contentOffset = CGPoint(x: -20, y: -10)
    r.record("before", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInset = UIEdgeInsets(top: 4, left: 8, bottom: 15, right: 20)
    r.record("afterReduction", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.layoutIfNeeded()
    r.record("reductionLayout", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.contentInset = .zero
    r.record("afterReset", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
    v.layoutIfNeeded()
    r.record("resetLayout", [v.contentOffset.x, v.contentOffset.y].map(Double.init), as: .geometry)
}
