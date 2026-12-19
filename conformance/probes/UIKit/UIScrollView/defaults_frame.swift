// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import QuartzCore
import ProbeKit

@MainActor
func probe_UIKit_UIScrollView_defaults_frame(_ r: Recorder) {
    let v = UIScrollView(frame: CGRect(x: 30, y: 40, width: 100, height: 80))
    r.record("size", v.contentSize, as: .geometry)
    r.record("offset", v.contentOffset, as: .geometry)
    r.record("bounds", v.bounds, as: .geometry)
    r.record("inset", [v.contentInset.top, v.contentInset.left, v.contentInset.bottom, v.contentInset.right].map(Double.init), as: .geometry)
    r.record("adjusted", [v.adjustedContentInset.top, v.adjustedContentInset.left, v.adjustedContentInset.bottom, v.adjustedContentInset.right].map(Double.init), as: .geometry)
    r.record("behavior", v.contentInsetAdjustmentBehavior.rawValue)
    r.record("clips", v.clipsToBounds)
    r.record("masks", v.layer.masksToBounds)
    r.record("backgroundAbsent", v.backgroundColor == nil)
    r.record("opaque", v.isOpaque)
    r.record("children", v.subviews.count)
}
