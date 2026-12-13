// SPDX-License-Identifier: Apache-2.0
// Delegate: a second delegate replaces the first.
import Foundation
import ProbeKit

private final class Delegate_d1_delegate_replace: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

func probe_Foundation_NSUserActivity_d1_delegate_replace(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let first = Delegate_d1_delegate_replace()
    let second = Delegate_d1_delegate_replace()
    a.delegate = first
    a.delegate = second
    r.record("is_first", a.delegate === first)
    r.record("is_second", a.delegate === second)
}
