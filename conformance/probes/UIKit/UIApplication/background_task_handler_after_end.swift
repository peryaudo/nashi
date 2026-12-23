// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class ExpirationLog {
    @MainActor static var calls = 0
}

@MainActor
func probe_UIKit_UIApplication_background_task_handler_after_end(_ r: Recorder) {
    let app = UIApplication.shared
    ExpirationLog.calls = 0
    let identifier = app.beginBackgroundTask(expirationHandler: { ExpirationLog.calls += 1 })
    app.endBackgroundTask(identifier)
    ProbeRunLoop.run(for: 0.1)
    r.record("calls", ExpirationLog.calls)
}
