// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_center_before_nan(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    let value = v.center
    r.record("value", [Double(value.x), Double(value.y)])
}
