// SPDX-License-Identifier: Apache-2.0
// Delegate: a delegate replaced, cleared and set again.
import Foundation
import ProbeKit

private final class Delegate_d1_delegate_replace_other: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

private final class Silent_d1_delegate_replace_other: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_d1_delegate_replace_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.d")
    let first = Delegate_d1_delegate_replace_other()
    let second = Silent_d1_delegate_replace_other()
    a.delegate = first
    a.delegate = second
    r.record("is_second", a.delegate === second)
    a.delegate = nil
    a.delegate = first
    r.record("is_first", a.delegate === first)
}
