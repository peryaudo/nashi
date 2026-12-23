// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_shared_sequence(_ r: Recorder) {
    let app = UIApplication.shared
    let plain = app.beginBackgroundTask(expirationHandler: nil)
    let named = app.beginBackgroundTask(withName: "named", expirationHandler: nil)
    let again = app.beginBackgroundTask(expirationHandler: nil)
    r.record("differences", [named.rawValue - plain.rawValue, again.rawValue - named.rawValue])
    [plain, named, again].forEach(app.endBackgroundTask)
}
