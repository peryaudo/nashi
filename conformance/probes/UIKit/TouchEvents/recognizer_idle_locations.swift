// SPDX-License-Identifier: Apache-2.0
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_recognizer_idle_locations(_ r: Recorder) {
    let recognizer = UITapGestureRecognizer()
    let view = UIView(frame: CGRect(x: 20, y: 30, width: 80, height: 60))
    r.record("detachedCount", recognizer.numberOfTouches)
    let detachedLocation = recognizer.location(in: nil)
    r.record("detachedLocation", [Double(detachedLocation.x), Double(detachedLocation.y)])
    view.addGestureRecognizer(recognizer)
    r.record("attachedCount", recognizer.numberOfTouches)
    let attachedWindowLocation = recognizer.location(in: nil)
    r.record("attachedWindowLocation", [Double(attachedWindowLocation.x), Double(attachedWindowLocation.y)])
    let attachedViewLocation = recognizer.location(in: view)
    r.record("attachedViewLocation", [Double(attachedViewLocation.x), Double(attachedViewLocation.y)])
}
