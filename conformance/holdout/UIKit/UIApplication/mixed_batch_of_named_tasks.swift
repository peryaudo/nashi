// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

@MainActor
func probe_UIKit_UIApplication_mixed_batch_of_named_tasks(_ r: Recorder) {
    let app = UIApplication.shared
    let ids = [app.beginBackgroundTask(withName: "Déjà vu ✓", expirationHandler: nil),
               app.beginBackgroundTask(expirationHandler: nil),
               app.beginBackgroundTask(withName: String(repeating: "n", count: 300), expirationHandler: nil),
               app.beginBackgroundTask(withName: nil)]
    r.record("invalid", ids.map { $0 == .invalid })
    r.record("differences", zip(ids.dropFirst(), ids).map { $0.0.rawValue - $0.1.rawValue })
    ids.filter { $0 != .invalid }.forEach(app.endBackgroundTask)
}
