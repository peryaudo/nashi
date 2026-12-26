// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor private func dump(_ r: Recorder, _ key: String, _ o: NSObject) {
    r.record(key + ".element", o.isAccessibilityElement)
    r.record(key + ".label", o.accessibilityLabel)
    r.record(key + ".value", o.accessibilityValue)
    r.record(key + ".hint", o.accessibilityHint)
    r.record(key + ".traits", o.accessibilityTraits.rawValue)
    let f = o.accessibilityFrame
    r.record(key + ".frame", [Double(f.origin.x), Double(f.origin.y), Double(f.width), Double(f.height)], as: .geometry)
}

@MainActor
func probe_UIKit_ObjectAccessibility_writes_replaced_on_gesture_recognizer(_ r: Recorder) {
    let recognizer = UITapGestureRecognizer()
    recognizer.accessibilityLabel = "Zoom"
    recognizer.accessibilityValue = "150 percent"
    recognizer.accessibilityHint = "Double tap to reset"
    recognizer.accessibilityTraits = [.button, .playsSound]
    recognizer.accessibilityFrame = CGRect(x: 2, y: 3.5, width: 44, height: 44)
    recognizer.isAccessibilityElement = true
    dump(r, "written", recognizer)
    recognizer.accessibilityLabel = nil
    recognizer.accessibilityValue = ""
    recognizer.accessibilityTraits = .header
    recognizer.accessibilityFrame = CGRect(x: -20, y: 0.25, width: 1, height: 900)
    dump(r, "replaced", recognizer)
}
