// SPDX-License-Identifier: Apache-2.0
// Spec memo D15.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_dispatch_group(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let queue = DispatchQueue(label: "scheduled")
    let group = DispatchGroup()
    queue.suspend()
    queue.schedule(options: .init(group: group)) { state.append() }
    r.record("entered group", group.wait(timeout: .now()) == .timedOut)
    queue.resume()
    r.record("finished", group.wait(timeout: .now() + 0.3) == .success)
    r.record("ran when group finished", state.count == 1)
}
