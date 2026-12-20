// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_idle_state(_ r: Recorder) {
    let view = UIView()
    let other = UIView()
    let recognizer = UITapGestureRecognizer()
    var states = [recognizer.state.rawValue]
    view.addGestureRecognizer(recognizer)
    states.append(recognizer.state.rawValue)
    recognizer.isEnabled = false
    states.append(recognizer.state.rawValue)
    other.addGestureRecognizer(recognizer)
    states.append(recognizer.state.rawValue)
    recognizer.isEnabled = true
    states.append(recognizer.state.rawValue)
    other.removeGestureRecognizer(recognizer)
    states.append(recognizer.state.rawValue)
    r.record("states", states)
}
