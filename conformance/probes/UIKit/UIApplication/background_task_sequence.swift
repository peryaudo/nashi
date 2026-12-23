// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_background_task_sequence(_ r: Recorder) {
    let app = UIApplication.shared
    let ids = (0..<3).map { _ in app.beginBackgroundTask(expirationHandler: nil) }
    defer { ids.filter { $0 != .invalid }.forEach(app.endBackgroundTask) }
    r.record("invalid", ids.map { $0 == .invalid })
    r.record("distinctCount", Set(ids).count)
    r.record("differences", [ids[1].rawValue - ids[0].rawValue, ids[2].rawValue - ids[1].rawValue])
}
