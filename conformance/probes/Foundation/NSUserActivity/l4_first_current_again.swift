// SPDX-License-Identifier: Apache-2.0
// U-L4: the first of two activities becomes current again.
import Foundation
import ProbeKit

private final class Delegate_l4_first_current_again: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

func probe_Foundation_NSUserActivity_l4_first_current_again(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.first")
    let b = NSUserActivity(activityType: "com.example.second")
    let da = Delegate_l4_first_current_again()
    let db = Delegate_l4_first_current_again()
    a.delegate = da
    b.delegate = db
    a.becomeCurrent()
    b.becomeCurrent()
    a.becomeCurrent()
    ProbeRunLoop.run(for: 0.8)
    r.record("a_calls", da.calls)
    r.record("b_calls", db.calls)
    a.invalidate()
    b.invalidate()
}
