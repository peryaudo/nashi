// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_lantern_between_shelves(_ r: Recorder) {
    let first = UIView()
    let second = UIView()
    let gesture = UITapGestureRecognizer()
    first.addGestureRecognizer(gesture)
    gesture.isEnabled = false
    r.record("beforeTransfer", gesture.state.rawValue)
    second.addGestureRecognizer(gesture)
    r.record("afterTransfer", gesture.state.rawValue)
    gesture.isEnabled = true
    r.record("reenabled", gesture.state.rawValue)
    second.removeGestureRecognizer(gesture)
    r.record("removed", gesture.state.rawValue)
}
