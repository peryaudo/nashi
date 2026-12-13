// SPDX-License-Identifier: Apache-2.0
// Delegate: the Objective-C selectors an implementing and an empty delegate answer to.
import Foundation
import ProbeKit

private final class Delegate_d1_delegate_selectors: NSObject, NSUserActivityDelegate, @unchecked Sendable {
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

private final class Silent_d1_delegate_selectors: NSObject, NSUserActivityDelegate {}

func probe_Foundation_NSUserActivity_d1_delegate_selectors(_ r: Recorder) {
    let full: any NSObjectProtocol = Delegate_d1_delegate_selectors()
    let empty: any NSObjectProtocol = Silent_d1_delegate_selectors()
    let names = ["userActivityWillSave:", "userActivityWasContinued:", "userActivity:didReceiveInputStream:outputStream:"]
    r.record("full", names.map { full.responds(to: NSSelectorFromString($0)) })
    r.record("empty", names.map { empty.responds(to: NSSelectorFromString($0)) })
}
