// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_idle_locations(_ r: Recorder) {
    let recognizer = UITapGestureRecognizer()
    let view = UIView(frame: CGRect(x: 20, y: 30, width: 80, height: 60))
    r.record("detachedCount", recognizer.numberOfTouches)
    r.record("detachedLocation", recognizer.location(in: nil))
    view.addGestureRecognizer(recognizer)
    r.record("attachedCount", recognizer.numberOfTouches)
    r.record("attachedWindowLocation", recognizer.location(in: nil))
    r.record("attachedViewLocation", recognizer.location(in: view))
}
