// SPDX-License-Identifier: Apache-2.0
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_UIView_bounds_nan_height(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.bounds = CGRect(x: 10, y: 20, width: 40, height: CGFloat.nan)
    let value = v.bounds
    r.record("value", [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)])
}
