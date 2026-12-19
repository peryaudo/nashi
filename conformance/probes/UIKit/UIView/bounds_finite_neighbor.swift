// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_bounds_finite_neighbor(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.bounds = CGRect(x: 0, y: 20, width: 40, height: 60)
    let value = v.bounds
    r.record("value", [Double(value.origin.x), Double(value.origin.y), Double(value.size.width), Double(value.size.height)])
}
