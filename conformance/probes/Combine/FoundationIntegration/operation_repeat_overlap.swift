// SPDX-License-Identifier: Apache-2.0
// Spec memo Q15.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_repeat_overlap(_ r: Recorder) {
    final class Starts: @unchecked Sendable {
        private let lock = NSLock()
        private var count = 0
        var total: Int { lock.withLock { count } }

        func markFirst() -> Bool {
            lock.withLock {
                count = min(count + 1, 2)
                return count == 1
            }
        }
    }

    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 2
    let starts = Starts()
    let releaseFirst = DispatchSemaphore(value: 0)
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(20)),
                              interval: .milliseconds(40), tolerance: .zero, options: nil) {
        if starts.markFirst() {
            _ = releaseFirst.wait(timeout: .now() + .milliseconds(650))
        }
    }
    defer {
        link.cancel()
        releaseFirst.signal()
    }

    let firstStarted = ProbeRunLoop.run(until: { starts.total > 0 }, timeout: 0.2)
    r.record("first action started", firstStarted)
    if firstStarted {
        r.record("second action started while first was blocked",
                 ProbeRunLoop.run(until: { starts.total == 2 }, timeout: 0.25))
    }
}
