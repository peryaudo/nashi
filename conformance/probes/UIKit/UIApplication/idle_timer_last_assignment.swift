// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_idle_timer_last_assignment(_ r: Recorder) {
    let app = UIApplication.shared
    let found = app.isIdleTimerDisabled
    defer { app.isIdleTimerDisabled = found }
    app.isIdleTimerDisabled = true
    app.isIdleTimerDisabled = true
    app.isIdleTimerDisabled = false
    r.record("twiceTrueOnceFalse", app.isIdleTimerDisabled)
}
