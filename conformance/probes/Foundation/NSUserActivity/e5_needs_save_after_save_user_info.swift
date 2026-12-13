// SPDX-License-Identifier: Apache-2.0
// U-E5: userInfo set on a current activity after a save has cleared needsSave.
import Foundation
import ProbeKit

private final class Delegate_e5_needs_save_after_save_user_info: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append("willSave")
    }
}

func probe_Foundation_NSUserActivity_e5_needs_save_after_save_user_info(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_e5_needs_save_after_save_user_info()
    a.delegate = d
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.45)
    r.record("first_calls", d.calls)
    r.record("first_needs_save", a.needsSave)
    a.userInfo = ["k": "v"]
    r.record("needs_save", a.needsSave)
    ProbeRunLoop.run(for: 0.45)
    r.record("calls", d.calls)
    a.invalidate()
}
