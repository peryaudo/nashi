// SPDX-License-Identifier: Apache-2.0
// U-E6: needsSave is cleared after becomeCurrent() and before the run loop spins.
import Foundation
import ProbeKit

private final class Delegate_e6_pending_save_needs_save_false: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_e6_pending_save_needs_save_false(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_e6_pending_save_needs_save_false()
    a.delegate = d
    a.becomeCurrent()
    a.needsSave = false
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
