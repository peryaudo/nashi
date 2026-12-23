// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_leftover_time_once_task_finished(_ r: Recorder) {
    let app = UIApplication.shared
    let identifier = app.beginBackgroundTask(withName: "brief", expirationHandler: nil)
    app.endBackgroundTask(identifier)
    ProbeRunLoop.turn(2)
    let remaining = app.backgroundTimeRemaining
    r.record("finite", remaining.isFinite)
    r.record("greatest", remaining == Double.greatestFiniteMagnitude)
}
