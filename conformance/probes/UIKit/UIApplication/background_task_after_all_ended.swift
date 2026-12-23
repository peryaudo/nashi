// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_after_all_ended(_ r: Recorder) {
    let app = UIApplication.shared
    let earlier = [app.beginBackgroundTask(expirationHandler: nil), app.beginBackgroundTask(expirationHandler: nil)]
    earlier.forEach(app.endBackgroundTask)
    let later = app.beginBackgroundTask(expirationHandler: nil)
    defer { app.endBackgroundTask(later) }
    r.record("laterInvalid", later == .invalid)
    r.record("reused", earlier.contains(later))
    r.record("greaterThanAll", earlier.allSatisfy { later.rawValue > $0.rawValue })
}
