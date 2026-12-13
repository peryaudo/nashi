// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave read before a spin, after a titled activity requests a save and resigns.
import Foundation
import ProbeKit

private final class Delegate_g4_pending_resign_read_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_pending_resign_read_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.g")
    let d = Delegate_g4_pending_resign_read_other()
    a.delegate = d
    a.title = "g"
    a.needsSave = true
    a.becomeCurrent()
    a.resignCurrent()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
}
