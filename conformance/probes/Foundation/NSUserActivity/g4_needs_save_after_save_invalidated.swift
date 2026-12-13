// SPDX-License-Identifier: Apache-2.0
// U-G4: needsSave set on a saved activity that was invalidated.
import Foundation
import ProbeKit

private final class Delegate_g4_needs_save_after_save_invalidated: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_needs_save_after_save_invalidated(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g4_needs_save_after_save_invalidated()
    a.delegate = d
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("first_calls", d.calls)
    r.record("first_needs_save", a.needsSave)
    a.invalidate()
    a.needsSave = true
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.45)
    r.record("calls", d.calls)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
