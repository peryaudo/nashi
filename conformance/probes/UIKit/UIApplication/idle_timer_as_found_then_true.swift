// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_idle_timer_as_found_then_true(_ r: Recorder) {
    let app = UIApplication.shared
    let found = app.isIdleTimerDisabled
    defer { app.isIdleTimerDisabled = found }
    r.record("found", found)
    app.isIdleTimerDisabled = true
    r.record("afterTrue", app.isIdleTimerDisabled)
}
