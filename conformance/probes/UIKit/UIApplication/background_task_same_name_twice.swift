// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_same_name_twice(_ r: Recorder) {
    let app = UIApplication.shared
    let first = app.beginBackgroundTask(withName: "upload", expirationHandler: nil)
    let second = app.beginBackgroundTask(withName: "upload", expirationHandler: nil)
    r.record("same", first == second)
    r.record("difference", second.rawValue - first.rawValue)
    app.endBackgroundTask(first)
    app.endBackgroundTask(second)
}
