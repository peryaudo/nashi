// SPDX-License-Identifier: Apache-2.0
// U-G4: resign and become current again while the first save is pending.
import Foundation
import ProbeKit

private final class Delegate_g4_pending_current_after_resign: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_pending_current_after_resign(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g4_pending_current_after_resign()
    a.delegate = d
    a.becomeCurrent()
    a.resignCurrent()
    a.becomeCurrent()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
