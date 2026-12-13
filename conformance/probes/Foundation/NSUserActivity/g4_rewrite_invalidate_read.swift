// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave = true before the first save, then invalidate(); immediate read.
import Foundation
import ProbeKit

private final class Delegate_g4_rewrite_invalidate_read: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_rewrite_invalidate_read(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g4_rewrite_invalidate_read()
    a.delegate = d
    a.becomeCurrent()
    a.needsSave = true
    a.invalidate()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    withExtendedLifetime(d) {}
    a.invalidate()
}
