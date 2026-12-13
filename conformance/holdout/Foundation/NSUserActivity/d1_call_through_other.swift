// SPDX-License-Identifier: Apache-2.0
// Delegate: two calls through the delegate property keep their order.
import Foundation
import ProbeKit

private final class Delegate_d1_call_through_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

func probe_Foundation_NSUserActivity_d1_call_through_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.d")
    let d = Delegate_d1_call_through_other()
    a.delegate = d
    a.delegate?.userActivityWasContinued?(a)
    a.delegate?.userActivityWillSave?(a)
    r.record("calls", d.calls)
}
