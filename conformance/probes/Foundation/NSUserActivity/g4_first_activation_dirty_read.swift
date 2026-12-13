// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave set to true, read as the activity first becomes current, before a spin.
import Foundation
import ProbeKit

private final class Delegate_g4_first_activation_dirty_read: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_first_activation_dirty_read(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g4_first_activation_dirty_read()
    a.delegate = d
    a.needsSave = true
    a.becomeCurrent()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
