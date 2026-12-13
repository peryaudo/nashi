// SPDX-License-Identifier: Apache-2.0
// U-G1: delegate calls when needsSave is set after resignCurrent().
import Foundation
import ProbeKit

private final class Delegate_g1_needs_save_resigned: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

func probe_Foundation_NSUserActivity_g1_needs_save_resigned(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let d = Delegate_g1_needs_save_resigned()
    a.delegate = d
    a.becomeCurrent()
    a.resignCurrent()
    a.needsSave = true
    ProbeRunLoop.run(for: 0.8)
    r.record("calls", d.calls)
    r.record("same_activity", d.activities.map { $0 === a })
    a.invalidate()
}
