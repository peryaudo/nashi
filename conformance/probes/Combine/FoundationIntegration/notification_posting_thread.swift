// SPDX-License-Identifier: Apache-2.0
// Spec memo N7.
import Foundation
import Combine
import Dispatch
import ProbeKit

func probe_Combine_FoundationIntegration_notification_posting_thread(_ r: Recorder) {
    final class ThreadCheck: @unchecked Sendable {
        private let lock = NSLock()
        private var delivery: Bool?
        var sameThread: Bool? { lock.withLock { delivery } }

        func received(on key: String) {
            let matches = Thread.current.threadDictionary[key] as? String == key
            lock.withLock { delivery = matches }
        }
    }
    let check = ThreadCheck()
    let key = "Nashi.FoundationIntegration.producer"

    let center = NotificationCenter()
    let name = Notification.Name("event")
    let token = center.publisher(for: name).sink { _ in check.received(on: key) }
    let worker = DispatchQueue(label: "notification producer")
    let group = DispatchGroup()
    worker.async(group: group) {
        Thread.current.threadDictionary[key] = key
        defer { Thread.current.threadDictionary.removeObject(forKey: key) }
        center.post(name: name, object: nil)
    }
    r.record("post returned", group.wait(timeout: .now() + 0.3) == .success)
    r.record("same thread", check.sameThread)
    withExtendedLifetime(token) {}
}
