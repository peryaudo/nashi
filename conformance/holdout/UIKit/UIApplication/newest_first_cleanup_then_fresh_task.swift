// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_newest_first_cleanup_then_fresh_task(_ r: Recorder) {
    let app = UIApplication.shared
    let batch = (0..<3).map { _ in app.beginBackgroundTask(expirationHandler: nil) }
    batch.reversed().forEach(app.endBackgroundTask)
    let fresh = app.beginBackgroundTask(withName: "fresh", expirationHandler: nil)
    defer { app.endBackgroundTask(fresh) }
    r.record("seenBefore", batch.contains(fresh))
    r.record("aboveBatch", batch.allSatisfy { fresh.rawValue > $0.rawValue })
}
