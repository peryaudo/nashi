// SPDX-License-Identifier: Apache-2.0
// Spec memo D14.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_queue_context(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    final class Key: @unchecked Sendable { let value = DispatchSpecificKey<Int>() }
    let queue = DispatchQueue(label: "scheduled")
    let specific = Key()
    queue.setSpecific(key: specific.value, value: 42)
    queue.suspend()
    queue.schedule(options: nil) {
        if DispatchQueue.getSpecific(key: specific.value) == 42 { state.append() }
    }
    r.record("while suspended", state.count)
    queue.resume()
    r.record("on selected queue", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.25))
}
