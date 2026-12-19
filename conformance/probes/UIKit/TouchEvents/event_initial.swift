// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

@MainActor
func probe_UIKit_TouchEvents_event_initial(_ r: Recorder) {
    let event = UIEvent()
    let view = UIView()
    let window = UIWindow()
    let recognizer = UITapGestureRecognizer()
    r.record("type", event.type.rawValue)
    r.record("subtype", event.subtype.rawValue)
    r.record("zeroTimestamp", event.timestamp == 0)
    r.record("all", event.allTouches?.count)
    r.record("view", event.touches(for: view)?.count)
    r.record("window", event.touches(for: window)?.count)
    r.record("recognizer", event.touches(for: recognizer)?.count)
}
