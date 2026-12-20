// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_idle_failure_requirement(_ r: Recorder) {
    let view = UIView()
    let single = UITapGestureRecognizer()
    let double = UITapGestureRecognizer()
    double.numberOfTapsRequired = 2
    view.addGestureRecognizer(single)
    view.addGestureRecognizer(double)
    single.require(toFail: double)
    r.record("states", [single.state.rawValue, double.state.rawValue])
    double.isEnabled = false
    r.record("afterDisabling", [single.state.rawValue, double.state.rawValue])
}
