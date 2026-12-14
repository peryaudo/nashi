// SPDX-License-Identifier: Apache-2.0
// Spec memo N9.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_other_observers(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let center = NotificationCenter()
    let name = Notification.Name("event")
    let first = center.addObserver(forName: name, object: nil, queue: nil) { _ in state.append() }
    var publisherCalls = 0
    let token = center.publisher(for: name).sink { _ in publisherCalls += 1 }
    let last = center.addObserver(forName: name, object: nil, queue: nil) { _ in state.append() }
    center.post(name: name, object: nil)
    r.record("block observers", state.count)
    r.record("publisher", publisherCalls)
    center.removeObserver(first)
    center.removeObserver(last)
    withExtendedLifetime(token) {}
}
