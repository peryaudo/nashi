// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_end_twice(_ r: Recorder) {
    let app = UIApplication.shared
    let identifier = app.beginBackgroundTask(expirationHandler: nil)
    app.endBackgroundTask(identifier)
    app.endBackgroundTask(identifier)
    r.record("returned", true)
}
