// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_time_with_task(_ r: Recorder) {
    let app = UIApplication.shared
    let identifier = app.beginBackgroundTask(expirationHandler: nil)
    defer { app.endBackgroundTask(identifier) }
    let remaining = app.backgroundTimeRemaining
    r.record("finite", remaining.isFinite)
    r.record("greatest", remaining == Double.greatestFiniteMagnitude)
}
