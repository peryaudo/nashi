// SPDX-License-Identifier: Apache-2.0
// Spec memo K9.
import Foundation
import Dispatch
import Combine
import ProbeKit

private final class ObservedSetterThread: NSObject, @unchecked Sendable {
    #if canImport(ObjectiveC)
    @objc dynamic var value: Int = 0
    #else
    dynamic var value: Int = 0
    #endif
}

func probe_Combine_FoundationIntegration_kvo_setter_thread(_ r: Recorder) {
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

    let subject = ObservedSetterThread()
    let token = subject.publisher(for: \.value, options: []).sink { _ in check.received(on: key) }
    let queue = DispatchQueue(label: "KVO setter")
    let group = DispatchGroup()
    queue.async(group: group) {
        Thread.current.threadDictionary[key] = key
        defer { Thread.current.threadDictionary.removeObject(forKey: key) }
        subject.value = 1
    }
    r.record("setter returned", group.wait(timeout: .now() + 0.3) == .success)
    r.record("same thread", check.sameThread)
    withExtendedLifetime(token) {}
}
