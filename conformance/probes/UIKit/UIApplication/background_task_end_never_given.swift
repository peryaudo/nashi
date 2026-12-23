// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_end_never_given(_ r: Recorder) {
    let app = UIApplication.shared
    let identifier = app.beginBackgroundTask(expirationHandler: nil)
    app.endBackgroundTask(identifier)
    app.endBackgroundTask(UIBackgroundTaskIdentifier(rawValue: identifier.rawValue + 1_000_000))
    r.record("returned", true)
}
