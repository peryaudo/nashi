// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_offset_nonfinite_precondition(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    v.contentSize = CGSize(width: 300, height: 400)
    r.record("offset", v.contentOffset, as: .geometry)
    r.record("bounds", v.bounds, as: .geometry)
    r.record("size", v.contentSize, as: .geometry)
    r.record("adjusted", [v.adjustedContentInset.top, v.adjustedContentInset.left, v.adjustedContentInset.bottom, v.adjustedContentInset.right].map(Double.init), as: .geometry)
}
