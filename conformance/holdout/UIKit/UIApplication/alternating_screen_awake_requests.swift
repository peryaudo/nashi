// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_alternating_screen_awake_requests(_ r: Recorder) {
    let app = UIApplication.shared
    let found = app.isIdleTimerDisabled
    defer { app.isIdleTimerDisabled = found }
    var seen: [Bool] = []
    for wanted in [false, true, false, true] {
        app.isIdleTimerDisabled = wanted
        seen.append(app.isIdleTimerDisabled)
    }
    r.record("seen", seen)
}
