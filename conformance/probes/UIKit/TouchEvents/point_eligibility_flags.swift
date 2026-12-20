// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_point_eligibility_flags(_ r: Recorder) {
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 80, height: 60))
    let p = CGPoint(x: 20, y: 10)
    r.record("ordinary", view.point(inside: p, with: nil))
    view.isHidden = true
    r.record("hidden", view.point(inside: p, with: nil))
    view.isHidden = false
    view.isUserInteractionEnabled = false
    r.record("noninteractive", view.point(inside: p, with: nil))
    view.isUserInteractionEnabled = true
    view.alpha = 0
    r.record("transparent", view.point(inside: p, with: nil))
}
