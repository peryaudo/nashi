// SPDX-License-Identifier: Apache-2.0
// U-G4: a titled activity is saved, resigns and becomes current again.
import Foundation
import ProbeKit

private final class Delegate_g4_current_again_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_g4_current_again_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.g")
    a.title = "g"
    a.userInfo = ["g": 4]
    let d = Delegate_g4_current_again_other()
    a.delegate = d
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("first_calls", d.calls)
    r.record("first_needs_save", a.needsSave)
    a.resignCurrent()
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("calls", d.calls)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
