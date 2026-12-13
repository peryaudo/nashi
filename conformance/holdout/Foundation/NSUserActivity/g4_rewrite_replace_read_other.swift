// SPDX-License-Identifier: Apache-2.0
// U-G5: a flag written before the first save, read after replacement.
import Foundation
import ProbeKit

private final class Delegate_g4_rewrite_replace_read_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_rewrite_replace_read_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.g")
    let d = Delegate_g4_rewrite_replace_read_other()
    a.delegate = d
    a.title = "g"
    a.needsSave = false
    a.becomeCurrent()
    a.needsSave = true
    let b = NSUserActivity(activityType: "org.sample.h")
    b.becomeCurrent()
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.8)
    withExtendedLifetime(d) {}
    a.invalidate()
    b.invalidate()
}
