// SPDX-License-Identifier: Apache-2.0
// Spec memo Q14.
import Foundation
import Dispatch
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_operation_repeat_suspended(_ r: Recorder) {
    let queue = OperationQueue()
    queue.maxConcurrentOperationCount = 1
    queue.isSuspended = true
    let link = queue.schedule(after: queue.now.advanced(by: .milliseconds(20)),
                              interval: .milliseconds(40), tolerance: .zero, options: nil) {}
    defer {
        link.cancel()
        queue.cancelAllOperations()
        queue.isSuspended = false
    }

    r.record("multiple operations pending while suspended",
             ProbeRunLoop.run(until: { queue.operations.count > 1 }, timeout: 0.25))
}
