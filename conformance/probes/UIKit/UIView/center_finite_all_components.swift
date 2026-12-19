// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIView_center_finite_all_components(_ r: Recorder) {
    let v = UIView(frame: CGRect(x: 30, y: 40, width: 90, height: 60))
    v.bounds.origin = CGPoint(x: 12, y: -8)
    v.center = CGPoint(x: 10, y: 20)
    let value = v.center
    r.record("value", [Double(value.x), Double(value.y)])
}
