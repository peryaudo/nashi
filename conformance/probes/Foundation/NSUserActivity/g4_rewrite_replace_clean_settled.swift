// SPDX-License-Identifier: Apache-2.0
// U-G5: needsSave = false, first activation, needsSave = true, then another activity becoming current
// before the first save; calls and flag after a spin.
import Foundation
import ProbeKit

private final class Delegate_g4_rewrite_replace_clean_settled: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_rewrite_replace_clean_settled(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g4_rewrite_replace_clean_settled()
    a.delegate = d
    a.needsSave = false
    a.becomeCurrent()
    a.needsSave = true
    let b = NSUserActivity(activityType: "com.example.other")
    b.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("needs_save_after_spin", a.needsSave)
    a.invalidate()
    b.invalidate()
}
