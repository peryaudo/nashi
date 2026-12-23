// SPDX-License-Identifier: Apache-2.0
import Foundation
import UIKit
import ProbeKit

private final class OffMainOutcome: @unchecked Sendable {
    private let lock = NSLock()
    private var stored: Bool?
    var value: Bool? {
        lock.lock()
        defer { lock.unlock() }
        return stored
    }
    func finish(_ result: Bool) {
        lock.lock()
        defer { lock.unlock() }
        stored = result
    }
}

@MainActor
func probe_UIKit_UIApplication_background_task_begun_off_main(_ r: Recorder) {
    let app = UIApplication.shared
    let outcome = OffMainOutcome()
    DispatchQueue.global().async {
        let identifier = app.beginBackgroundTask(expirationHandler: nil)
        let valid = identifier != .invalid
        if valid { app.endBackgroundTask(identifier) }
        outcome.finish(valid)
    }
    ProbeRunLoop.run(until: { outcome.value != nil }, timeout: 0.8)
    r.record("validOffMain", outcome.value)
}
