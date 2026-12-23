// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_names(_ r: Recorder) {
    let app = UIApplication.shared
    let names: [String?] = ["sync", "", nil]
    let ids = names.map { app.beginBackgroundTask(withName: $0, expirationHandler: nil) }
    defer { ids.filter { $0 != .invalid }.forEach(app.endBackgroundTask) }
    r.record("invalid", ids.map { $0 == .invalid })
    r.record("distinctCount", Set(ids).count)
}
