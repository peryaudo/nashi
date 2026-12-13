// SPDX-License-Identifier: Apache-2.0
// U-G4: a saved activity becomes current again after another one did.
import Foundation
import ProbeKit

private final class Delegate_g4_current_again_after_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_current_again_after_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.first")
    let b = NSUserActivity(activityType: "com.example.second")
    let d = Delegate_g4_current_again_after_other()
    a.delegate = d
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("first_calls", d.calls)
    r.record("first_needs_save", a.needsSave)
    b.becomeCurrent()
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("calls", d.calls)
    r.record("needs_save", a.needsSave)
    a.invalidate()
    b.invalidate()
}
