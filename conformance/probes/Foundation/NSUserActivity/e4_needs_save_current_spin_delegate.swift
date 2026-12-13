// SPDX-License-Identifier: Apache-2.0
// U-E4: needsSave after becoming current and a run-loop spin, with a delegate.
import Foundation
import ProbeKit

private final class Delegate_e4_needs_save_current_spin_delegate: NSObject, NSUserActivityDelegate, @unchecked Sendable {
    private let lock = NSLock()
    private var storedCalls: [String] = []
    private var storedMain: [Bool] = []
    private var storedActivities: [NSUserActivity] = []

    var calls: [String] { lock.lock(); defer { lock.unlock() }; return storedCalls }
    var onMain: [Bool] { lock.lock(); defer { lock.unlock() }; return storedMain }
    var activities: [NSUserActivity] { lock.lock(); defer { lock.unlock() }; return storedActivities }

    private func add(_ name: String, _ activity: NSUserActivity) {
        let main = Thread.isMainThread
        lock.lock()
        defer { lock.unlock() }
        storedCalls.append(name)
        storedMain.append(main)
        storedActivities.append(activity)
    }

    func userActivityWillSave(_ userActivity: NSUserActivity) {
        add("willSave", userActivity)
    }

    func userActivityWasContinued(_ userActivity: NSUserActivity) {
        add("wasContinued", userActivity)
    }

    func userActivity(_ userActivity: NSUserActivity, didReceive inputStream: InputStream, outputStream: OutputStream) {
        add("didReceive", userActivity)
    }
}

func probe_Foundation_NSUserActivity_e4_needs_save_current_spin_delegate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_e4_needs_save_current_spin_delegate()
    a.delegate = d
    a.needsSave = true
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("needs_save", a.needsSave)
    a.invalidate()
}
