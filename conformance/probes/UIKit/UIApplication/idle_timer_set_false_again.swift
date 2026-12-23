// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_idle_timer_set_false_again(_ r: Recorder) {
    let app = UIApplication.shared
    let found = app.isIdleTimerDisabled
    defer { app.isIdleTimerDisabled = found }
    app.isIdleTimerDisabled = false
    r.record("afterFalse", app.isIdleTimerDisabled)
    app.isIdleTimerDisabled = false
    r.record("afterSecondFalse", app.isIdleTimerDisabled)
}
