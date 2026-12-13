// SPDX-License-Identifier: Apache-2.0
// U-D1: the delegate property after the only other reference to the object ends.
import Foundation
import ProbeKit

private final class Delegate_d1_delegate_weak: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

func probe_Foundation_NSUserActivity_d1_delegate_weak(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    weak var seen: Delegate_d1_delegate_weak?
    autoreleasepool {
        let d = Delegate_d1_delegate_weak()
        seen = d
        a.delegate = d
        r.record("same_while_alive", a.delegate === d)
    }
    autoreleasepool {
        r.record("property_nil", a.delegate == nil)
    }
    r.record("object_released", seen == nil)
}
