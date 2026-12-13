// SPDX-License-Identifier: Apache-2.0
// U-E6: needsSave cleared before the run loop spins.
import Foundation
import ProbeKit

private final class Delegate_e6_pending_save_cleared_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_e6_pending_save_cleared_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.e")
    let d = Delegate_e6_pending_save_cleared_other()
    a.delegate = d
    a.title = "q"
    a.needsSave = true
    a.becomeCurrent()
    a.needsSave = false
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
