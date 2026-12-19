// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import CoreGraphics
import ProbeKit

private final class AppLaunchTrackedWindow: UIWindow {
    var observed: ((String) -> Void)?
    override func becomeKey() {
        super.becomeKey()
        observed?("become")
    }
    override func resignKey() {
        super.resignKey()
        observed?("resign")
    }
}

@MainActor
func probe_UIKit_AppLaunch_key_transfer(_ r: Recorder) {
    let first = AppLaunchTrackedWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let second = AppLaunchTrackedWindow(frame: CGRect(x: 12, y: 8, width: 90, height: 80))
    var events: [String] = []
    var keyStates: [[Bool]] = []
    first.observed = { event in
        events.append("first." + event)
        keyStates.append([first.isKeyWindow, second.isKeyWindow])
    }
    second.observed = { event in
        events.append("second." + event)
        keyStates.append([first.isKeyWindow, second.isKeyWindow])
    }
    defer {
        first.observed = nil
        second.observed = nil
        second.isHidden = true
        first.isHidden = true
    }
    first.makeKeyAndVisible()
    second.makeKeyAndVisible()
    r.record("events", events)
    r.record("keyStates", keyStates)
    r.record("final", [first.isKeyWindow, second.isKeyWindow])
    second.isHidden = true
    r.record("hiddenKey", second.isKeyWindow)
}
