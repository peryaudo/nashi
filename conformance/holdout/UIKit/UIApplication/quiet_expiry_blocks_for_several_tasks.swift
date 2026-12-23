// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class ExpiryTally {
    @MainActor static var names: [String] = []
}

@MainActor
func probe_UIKit_UIApplication_quiet_expiry_blocks_for_several_tasks(_ r: Recorder) {
    let app = UIApplication.shared
    ExpiryTally.names = []
    let first = app.beginBackgroundTask(expirationHandler: { ExpiryTally.names.append("first") })
    let second = app.beginBackgroundTask(withName: "second", expirationHandler: { ExpiryTally.names.append("second") })
    ProbeRunLoop.run(for: 0.1)
    r.record("whileRunning", ExpiryTally.names)
    app.endBackgroundTask(second)
    app.endBackgroundTask(first)
    ProbeRunLoop.run(for: 0.1)
    r.record("afterEnding", ExpiryTally.names)
}
